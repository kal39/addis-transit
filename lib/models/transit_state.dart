import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:geolocator/geolocator.dart';

class TransitReceipt {
  final String txId;
  final String busId;
  final String line;
  final String boardingStop;
  final String destination;
  final double amount;
  final String time;
  final String qrCode;
  final String passengerName;
  final int passengerCount;

  TransitReceipt({
    required this.txId,
    required this.busId,
    required this.line,
    required this.boardingStop,
    required this.destination,
    required this.amount,
    required this.time,
    required this.qrCode,
    this.passengerName = "Guest Commuter",
    this.passengerCount = 1,
  });
}

class TransitState extends ChangeNotifier {
  bool isAmharic = false;

  void toggleLanguage() {
    isAmharic = !isAmharic;
    notifyListeners();
  }

  // Tiered Auth: Guest mode for tracking; OTP-verified Phone + 4-Digit PIN for Wallet & Payment
  bool isPassengerSignedIn = false;
  String userPhoneNumber = "Not Signed In";
  String userName = "Guest Commuter";
  String selectedSimSlot = "SIM 1 (Ethio Telecom)";
  String? _verifiedPaymentPin;
  String? demoOtpCode;
  String? lastAuthError;
  String? lastPaymentError;

  double walletBalance = 184.50;
  List<TransitReceipt> tripHistory = [];

  Future<String?> requestOtpForPhone(String phone, String simSlot) async {
    lastAuthError = null;
    demoOtpCode = null;
    final cleanPhone = phone.replaceAll(RegExp(r'[\s\-()]'), '');
    if (cleanPhone.length < 9) {
      lastAuthError = isAmharic ? "ትክክለኛ ስልክ ቁጥር ያስገቡ" : "Enter a valid Ethiopian phone number";
      notifyListeners();
      return null;
    }

    try {
      final res = await http.post(
        Uri.parse("$serverUrl/api/v1/auth/request-otp"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': cleanPhone, 'simSlot': simSlot}),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        demoOtpCode = data['demoOtp']?.toString() ?? "4829";
        selectedSimSlot = simSlot;
        notifyListeners();
        return demoOtpCode;
      }
      final err = jsonDecode(res.body);
      lastAuthError = err['error']?.toString() ?? (isAmharic ? "OTP መላክ አልተቻለም" : "Could not send OTP");
    } catch (_) {
      // Offline fallback for demo continuity
      demoOtpCode = "4829";
      selectedSimSlot = simSlot;
    }
    notifyListeners();
    return demoOtpCode;
  }

  Future<bool> verifyOtpAndRegister({
    required String name,
    required String phone,
    required String simSlot,
    required String otp,
    required String pin,
  }) async {
    lastAuthError = null;
    final cleanName = name.trim();
    final cleanPhone = phone.replaceAll(RegExp(r'[\s\-()]'), '');
    final cleanOtp = otp.trim();
    final cleanPin = pin.trim();

    if (cleanName.length < 2 || cleanPhone.length < 9) {
      lastAuthError = isAmharic ? "ሙሉ ስም እና ስልክ ቁጥር ያስገቡ" : "Enter your full name and phone number";
      notifyListeners();
      return false;
    }
    if (!RegExp(r'^\d{4}$').hasMatch(cleanPin)) {
      lastAuthError = isAmharic ? "የክፍያ PIN 4 አሃዝ መሆን አለበት" : "Payment PIN must be exactly 4 digits";
      notifyListeners();
      return false;
    }
    if (cleanOtp.length < 4) {
      lastAuthError = isAmharic ? "የማረጋገጫ OTP ኮድ ያስገቡ" : "Enter the 4-digit OTP verification code";
      notifyListeners();
      return false;
    }

    try {
      final res = await http.post(
        Uri.parse("$serverUrl/api/v1/auth/register"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': cleanName,
          'phone': cleanPhone,
          'simSlot': simSlot,
          'otp': cleanOtp,
          'pin': cleanPin,
        }),
      );
      if (res.statusCode == 200) {
        userName = cleanName;
        userPhoneNumber = phone.trim();
        selectedSimSlot = simSlot;
        _verifiedPaymentPin = cleanPin;
        isPassengerSignedIn = true;
        demoOtpCode = null;
        notifyListeners();
        return true;
      }
      final err = jsonDecode(res.body);
      lastAuthError = err['error']?.toString() ?? (isAmharic ? "የOTP ማረጋገጫ አልተሳካም" : "OTP verification failed");
      notifyListeners();
      return false;
    } catch (_) {
      if (demoOtpCode != null && cleanOtp == demoOtpCode) {
        userName = cleanName;
        userPhoneNumber = phone.trim();
        selectedSimSlot = simSlot;
        _verifiedPaymentPin = cleanPin;
        isPassengerSignedIn = true;
        demoOtpCode = null;
        notifyListeners();
        return true;
      }
      lastAuthError = isAmharic ? "ሰርቨሩን ማግኘት አልተቻለም ወይም OTP ትክክል አይደለም" : "Server unreachable & OTP did not match";
      notifyListeners();
      return false;
    }
  }

  void signOutPassenger() {
    isPassengerSignedIn = false;
    userName = "Guest Commuter";
    userPhoneNumber = "Not Signed In";
    _verifiedPaymentPin = null;
    demoOtpCode = null;
    notifyListeners();
  }

  // ==============================================================================
  // USER EXACT LOCATION & NEAREST AUTHORIZED SHELTER / TERMINAL PROXIMITY
  // ==============================================================================
  bool isGpsPermissionGranted = false;
  bool isGpsLocating = false;
  LatLng? userCurrentLocation;
  String simplePlaceName = "AAU 5 Kilo Campus";
  String simplePlaceNameAm = "አምስት ኪሎ ቴክኖሎጂ ግቢ";
  String simpleAreaName = "Arada Subcity, Addis Ababa";
  int gpsAccuracyMeters = 12;

  String nearestGpsStopName = "Megenagna Terminal (Gate 2)";
  String gpsWalkDistanceText = "At Terminal • 50m walk";
  int nearestStopMeters = 50;
  bool nearestStopHasShelter = true;
  bool nearestStopIsAuthorized = true;
  bool nearestStopServesSelectedBus = true;

  int distanceToActiveRouteMeters = 3600;
  bool isUserOnActiveRoute = false;
  String nearestServingStopName = "Stadium Station (Gate 3)";
  String nearestServingStopNameAm = "ስታዲየም ፌርማታ (በር 3)";
  int nearestServingStopMeters = 3600;
  bool nearestServingStopHasShelter = true;

  String nearestTerminalName = "Mexico Square Terminal";
  String nearestTerminalNameAm = "ሜክሲኮ አደባባይ ተርሚናል";
  int nearestTerminalMeters = 4100;

  List<Map<String, dynamic>> officialStops = [
    {"id": "SH_01", "name": "Megenagna Terminal (Gate 2)", "nameAm": "መገናኛ ተርሚናል (በር 2)", "lat": 9.0197, "lng": 38.7989, "stopType": "terminal", "isAuthorized": true, "hasShelter": true, "servesLine4": true, "servesLine4B": true, "orderLine4": 1, "orderLine4B": 1},
    {"id": "SH_11", "name": "Lem Hotel Shelter", "nameAm": "ሌም ሆቴል ፌርማታ", "lat": 9.01788, "lng": 38.79590, "stopType": "shelter", "isAuthorized": true, "hasShelter": true, "servesLine4": true, "servesLine4B": false, "orderLine4": 2, "orderLine4B": null},
    {"id": "SH_02", "name": "22 / Signal Shelter", "nameAm": "ሲግናል / 22 ፌርማታ ጥላ", "lat": 9.01621, "lng": 38.78966, "stopType": "shelter", "isAuthorized": true, "hasShelter": true, "servesLine4": true, "servesLine4B": false, "orderLine4": 3, "orderLine4B": null},
    {"id": "SH_03", "name": "Hayahulet Bypass Stop", "nameAm": "22 ባይፓስ ፌርማታ", "lat": 9.0180, "lng": 38.7860, "stopType": "bay", "isAuthorized": true, "hasShelter": false, "servesLine4": false, "servesLine4B": true, "orderLine4": null, "orderLine4B": 2},
    {"id": "SH_04", "name": "Haya Hulet Station (22)", "nameAm": "22 ማዞሪያ ፌርማታ", "lat": 9.01483, "lng": 38.78326, "stopType": "shelter", "isAuthorized": true, "hasShelter": true, "servesLine4": true, "servesLine4B": false, "orderLine4": 4, "orderLine4B": null},
    {"id": "SH_05", "name": "St. Urael Church Stop", "nameAm": "ቅዱስ ኡራኤል ፌርማታ", "lat": 9.0160, "lng": 38.7780, "stopType": "shelter", "isAuthorized": true, "hasShelter": true, "servesLine4": false, "servesLine4B": true, "orderLine4": null, "orderLine4B": 3},
    {"id": "SH_06", "name": "Bambis Supermarket Platform", "nameAm": "ባምቢስ የተፈቀደ ፌርማታ", "lat": 9.0130, "lng": 38.7710, "stopType": "shelter", "isAuthorized": true, "hasShelter": true, "servesLine4": true, "servesLine4B": false, "orderLine4": 5, "orderLine4B": null},
    {"id": "SH_07", "name": "Kazanchis Commercial Hub", "nameAm": "ካዛንቺስ ንግድ ማዕከል ፌርማታ", "lat": 9.0142, "lng": 38.7700, "stopType": "shelter", "isAuthorized": true, "hasShelter": true, "servesLine4": false, "servesLine4B": true, "orderLine4": null, "orderLine4B": 4},
    {"id": "SH_08", "name": "Estifanos / Meskel Sq. Shelter", "nameAm": "እስጢፋኖስ / መስቀል አደባባይ ፌርማታ", "lat": 9.01100, "lng": 38.76366, "stopType": "shelter", "isAuthorized": true, "hasShelter": true, "servesLine4": true, "servesLine4B": true, "orderLine4": 6, "orderLine4B": 5},
    {"id": "SH_09", "name": "Stadium Station (Gate 3)", "nameAm": "ስታዲየም ፌርማታ (በር 3)", "lat": 9.01149, "lng": 38.76006, "stopType": "shelter", "isAuthorized": true, "hasShelter": true, "servesLine4": true, "servesLine4B": true, "orderLine4": 7, "orderLine4B": 6},
    {"id": "SH_12", "name": "Legehar (Old Train Station)", "nameAm": "ለገሃር ፌርማታ", "lat": 9.01096, "lng": 38.75331, "stopType": "bay", "isAuthorized": true, "hasShelter": false, "servesLine4": true, "servesLine4B": true, "orderLine4": 8, "orderLine4B": 7},
    {"id": "SH_13", "name": "Buna Ena Shay Stop", "nameAm": "ቡና እና ሻይ ፌርማታ", "lat": 9.01096, "lng": 38.74827, "stopType": "bay", "isAuthorized": true, "hasShelter": false, "servesLine4": true, "servesLine4B": true, "orderLine4": 9, "orderLine4B": 8},
    {"id": "SH_10", "name": "Mexico Square Terminal", "nameAm": "ሜክሲኮ አደባባይ ተርሚናል", "lat": 9.0108, "lng": 38.7444, "stopType": "terminal", "isAuthorized": true, "hasShelter": true, "servesLine4": true, "servesLine4B": true, "orderLine4": 10, "orderLine4B": 9},
  ];

  String selectedBusId = "ANB-1042";
  void selectBus(String busId) {
    selectedBusId = busId;
    _computeNearestOfficialStop(userCurrentLocation ?? const LatLng(9.0440, 38.7615));
    notifyListeners();
  }
  bool get isBus1Selected => selectedBusId == "ANB-1042";

  LatLng bus1Location = const LatLng(9.0125, 38.7660);
  int bus1Eta = 4;
  double bus1Speed = 24.5;
  String bus1Status = "On Time";
  List<String> bus1PassedList = ["Megenagna Terminal (Gate 2)", "Lem Hotel Shelter", "22 / Signal Shelter", "Haya Hulet Station (22)"];
  String bus1ApproachingText = "Bambis Supermarket Platform";
  int? bus1DistanceToNextM;
  List<String> bus1UpcomingList = ["Estifanos / Meskel Sq. Shelter", "Stadium Station (Gate 3)", "Legehar (Old Train Station)", "Buna Ena Shay Stop", "Mexico Square Terminal"];
  Map<String, dynamic>? bus1ShelterNotice;

  LatLng bus2Location = const LatLng(9.0150, 38.7750);
  int bus2Eta = 9;
  double bus2Speed = 19.0;
  String bus2Status = "On Time";
  List<String> bus2PassedList = ["Megenagna Terminal (Gate 2)", "Hayahulet Bypass Stop"];
  String bus2ApproachingText = "St. Urael Church Stop";
  int? bus2DistanceToNextM;
  List<String> bus2UpcomingList = ["Kazanchis Commercial Hub", "Estifanos / Meskel Sq. Shelter", "Stadium Station (Gate 3)", "Legehar (Old Train Station)", "Buna Ena Shay Stop", "Mexico Square Terminal"];
  Map<String, dynamic>? bus2ShelterNotice;

  int get etaMinutes => isBus1Selected ? bus1Eta : bus2Eta;
  double get speedKmh => isBus1Selected ? bus1Speed : bus2Speed;
  List<String> get activePassedList => isBus1Selected ? bus1PassedList : bus2PassedList;
  String get activePassedText => activePassedList.isEmpty ? (isAmharic ? "ከመገናኛ ተርሚናል እየተነሳ ነው" : "Starting at Megenagna Terminal") : activePassedList.join(" ➔ ");
  String get activeApproachingText {
    final base = isBus1Selected ? bus1ApproachingText : bus2ApproachingText;
    final distM = isBus1Selected ? bus1DistanceToNextM : bus2DistanceToNextM;
    return distM != null ? "$base (${distM}m)" : base;
  }
  List<String> get activeUpcomingList => isBus1Selected ? bus1UpcomingList : bus2UpcomingList;
  String get activeUpcomingText => activeUpcomingList.isEmpty ? (isAmharic ? "ወደ ሜክሲኮ አደባባይ ተርሚናል ደርሷል" : "Arriving at Mexico Square Terminal") : activeUpcomingList.join(" ➔ ");
  Map<String, dynamic>? get activeShelterNotice => isBus1Selected ? bus1ShelterNotice : bus2ShelterNotice;

  List<Map<String, dynamic>> get activeRouteShelters {
    final key = isBus1Selected ? "servesLine4" : "servesLine4B";
    final orderKey = isBus1Selected ? "orderLine4" : "orderLine4B";
    final list = officialStops.where((s) => s[key] == true).toList();
    list.sort((a, b) => ((a[orderKey] ?? 99) as int).compareTo((b[orderKey] ?? 99) as int));
    return list;
  }

  bool get hasCurrentBusPassedNearestStop {
    return activePassedList.any((n) => n.toLowerCase() == nearestServingStopName.toLowerCase());
  }

  String formatMeters(int meters) {
    if (meters >= 1000) return "${(meters / 1000).toStringAsFixed(1)} km";
    return "${meters}m";
  }

  String get boardingRecommendationTitle {
    if (isUserOnActiveRoute) {
      return isAmharic ? "በመስመሩ ላይ ነዎት — የሚጠብቁበት ፌርማታ" : "On Route • Wait at Authorized Stop";
    }
    return isAmharic ? "ከመስመሩ ውጭ ነዎት — የሚቀርብ ተርሚናል" : "Away from Bus Route • Head to Terminal";
  }

  String get boardingRecommendationMessage {
    final lineLabel = isBus1Selected ? "Line 4 (ANB-1042)" : "Line 4B (ANB-1088)";
    final stopName = isAmharic ? nearestServingStopNameAm : nearestServingStopName;
    final terminalName = isAmharic ? nearestTerminalNameAm : nearestTerminalName;

    if (isUserOnActiveRoute) {
      final shelterNote = nearestServingStopHasShelter
          ? (isAmharic ? " (ጥላ ያለው)" : " (Covered Shelter)")
          : "";
      final passedNote = hasCurrentBusPassedNearestStop
          ? (isAmharic
              ? " • አሁን ያለው አውቶቡስ ይህን ፌርማታ አልፏል፤ ለቀጣዩ አውቶቡስ እዚህ ይጠብቁ"
              : " • Current bus already departed here; wait here for the next unit")
          : "";
      return isAmharic
          ? "ለ$lineLabel እባክዎ በ${formatMeters(nearestServingStopMeters)} ርቀት ላይ በሚገኘው «$stopName»$shelterNote የተፈቀደ ፌርማታ ይጠብቁ$passedNote።"
          : "For $lineLabel, please wait at $stopName$shelterNote (${formatMeters(nearestServingStopMeters)})$passedNote.";
    }

    final distRouteTxt = formatMeters(distanceToActiveRouteMeters);
    if (nearestTerminalName == nearestServingStopName) {
      return isAmharic
          ? "ከ$lineLabel መስመር $distRouteTxt ርቀት ላይ ነዎት። ለመሳፈር በ${formatMeters(nearestTerminalMeters)} ወደሚገኘው «$terminalName» ተርሚናል ይሂዱ።"
          : "You are $distRouteTxt away from the $lineLabel route. Head to nearest terminal: $terminalName (${formatMeters(nearestTerminalMeters)}) to board.";
    }
    return isAmharic
        ? "ከ$lineLabel መስመር $distRouteTxt ርቀት ላይ ነዎት። ወደ ቅርቡ ተርሚናል «$terminalName» (${formatMeters(nearestTerminalMeters)}) ወይም ወደ ቅርቡ የተፈቀደ ፌርማታ «$stopName» (${formatMeters(nearestServingStopMeters)}) ይሂዱ።"
        : "You are $distRouteTxt away from $lineLabel. Stand at nearest terminal $terminalName (${formatMeters(nearestTerminalMeters)}) or nearest authorized stop $stopName (${formatMeters(nearestServingStopMeters)}).";
  }

  String get realStreetName => isAmharic ? simplePlaceNameAm : simplePlaceName;
  String get realSubcityName => simpleAreaName;
  String get exactCoordinatesText => "${userCurrentLocation?.latitude.toStringAsFixed(4) ?? '9.0440'}° N, ${userCurrentLocation?.longitude.toStringAsFixed(4) ?? '38.7615'}° E";

  String? activeDelayNotice;
  final String serverUrl = "http://localhost:5000";
  IO.Socket? _socket;

  TransitState() {
    _computeNearestOfficialStop(const LatLng(9.0440, 38.7615));
    _initSocket();
    _fetchShelters();
    _fetchInitialTelemetry();
    requestAndTrackUserLocation();

    tripHistory.add(
      TransitReceipt(
        txId: "ANB-TX-9841",
        busId: "ANB-1042",
        line: "Line 4 Anbessa Express",
        boardingStop: "Megenagna Terminal",
        destination: "Mexico Square Terminal",
        amount: 5.00,
        time: "Today, 08:34 AM",
        qrCode: "ANBESSA-PASS-1042",
        passengerName: "Sample Pass",
        passengerCount: 1,
      ),
    );
  }

  Future<void> _fetchShelters() async {
    try {
      final res = await http.get(Uri.parse("$serverUrl/api/v1/shelters"));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        if (data.isNotEmpty) {
          officialStops = data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
          _computeNearestOfficialStop(userCurrentLocation ?? const LatLng(9.0440, 38.7615));
          notifyListeners();
        }
      }
    } catch (_) {}
  }

  bool doesLinePassThroughStop(String busId, String stopName) {
    final s = stopName.toLowerCase();
    final matched = officialStops.where((st) => (st['name'] as String).toLowerCase() == s).toList();
    if (matched.isNotEmpty) {
      return busId == "ANB-1042" ? matched.first['servesLine4'] == true : matched.first['servesLine4B'] == true;
    }
    if (busId == "ANB-1042") {
      if (s.contains("urael") || s.contains("kazanchis") || s.contains("bypass")) return false;
      return true;
    }
    if (busId == "ANB-1088") {
      if (s.contains("22") || s.contains("signal") || s.contains("lem hotel") || s.contains("bambis")) return false;
      return true;
    }
    return true;
  }

  Future<TransitReceipt?> scanAndPayOnboard(
    String scannedBusId,
    String boardingStop, {
    int passengerCount = 1,
    required String pin,
  }) async {
    lastPaymentError = null;
    if (!isPassengerSignedIn) {
      lastPaymentError = isAmharic ? "እባክዎ መጀመሪያ ይግቡ" : "Please sign in and verify your phone first";
      return null;
    }

    final cleanPin = pin.trim();
    if (!RegExp(r'^\d{4}$').hasMatch(cleanPin)) {
      lastPaymentError = isAmharic ? "4 አሃዝ የክፍያ PIN ያስገቡ" : "Enter your 4-digit Payment PIN";
      return null;
    }
    if (_verifiedPaymentPin != null && cleanPin != _verifiedPaymentPin) {
      lastPaymentError = isAmharic ? "የገባው PIN ትክክል አይደለም" : "Incorrect 4-digit Payment PIN";
      return null;
    }

    final int riders = passengerCount.clamp(1, 4);
    final double totalFare = 5.00 * riders;
    if (walletBalance < totalFare) {
      lastPaymentError = isAmharic ? "በቂ ቀሪ ሂሳብ የለም" : "Insufficient wallet balance for $riders rider(s)";
      return null;
    }

    final String lineName = scannedBusId == "ANB-1042" ? "Line 4 Anbessa Express" : "Line 4B Anbessa Local";
    final String generatedTxId = "ANB-TX-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}";
    final String fallbackTime = "${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}";

    String syncedTxId = generatedTxId;
    String syncedTime = fallbackTime;
    String syncedStop = boardingStop;

    try {
      final res = await http.post(
        Uri.parse("$serverUrl/api/v1/fare/pay"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'txId': generatedTxId,
          'amount': totalFare,
          'busId': scannedBusId,
          'line': lineName,
          'boardingStop': boardingStop,
          'destination': 'Mexico Square Terminal',
          'passengerName': userName,
          'passengerPhone': userPhoneNumber,
          'passengerCount': riders,
          'simSlot': selectedSimSlot,
          'pin': cleanPin,
        }),
      );
      if (res.statusCode == 401) {
        final err = jsonDecode(res.body);
        lastPaymentError = isAmharic ? "የክፍያ PIN ትክክል አይደለም" : (err['error']?.toString() ?? "Invalid Payment PIN");
        return null;
      }
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        final tx = body['tx'];
        if (tx is Map) {
          syncedTxId = tx['txId']?.toString() ?? generatedTxId;
          syncedTime = tx['time']?.toString() ?? fallbackTime;
          syncedStop = tx['station']?.toString() ?? boardingStop;
        }
      }
    } catch (_) {}

    walletBalance -= totalFare;
    final receipt = TransitReceipt(
      txId: syncedTxId,
      busId: scannedBusId,
      line: lineName,
      boardingStop: syncedStop,
      destination: "Mexico Square Terminal",
      amount: totalFare,
      time: syncedTime,
      qrCode: "ANBESSA-PASS-$scannedBusId-$syncedTxId",
      passengerName: userName,
      passengerCount: riders,
    );

    tripHistory.insert(0, receipt);
    notifyListeners();
    return receipt;
  }

  Future<void> requestAndTrackUserLocation() async {
    isGpsLocating = true;
    notifyListeners();

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        isGpsPermissionGranted = false;
        isGpsLocating = false;
        notifyListeners();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
          isGpsPermissionGranted = false;
          isGpsLocating = false;
          notifyListeners();
          return;
        }
      }

      Position pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.best);
      userCurrentLocation = LatLng(pos.latitude, pos.longitude);
      isGpsPermissionGranted = true;
      gpsAccuracyMeters = pos.accuracy.round();

      try {
        final res = await http.get(Uri.parse("$serverUrl/api/v1/places/reverse?lat=${pos.latitude}&lng=${pos.longitude}"));
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body);
          simplePlaceName = data['simpleName'] ?? "AAU 5 Kilo Campus";
          simplePlaceNameAm = data['simpleNameAm'] ?? "አምስት ኪሎ ቴክኖሎጂ ግቢ";
          simpleAreaName = data['area'] ?? "Arada, Addis Ababa";
        }
      } catch (_) {}

      _computeNearestOfficialStop(userCurrentLocation!);
      isGpsLocating = false;
      notifyListeners();
    } catch (e) {
      isGpsPermissionGranted = false;
      isGpsLocating = false;
      notifyListeners();
    }
  }

  int _pointToActiveRouteMeters(LatLng userPos, List<Map<String, dynamic>> routeStops) {
    if (routeStops.length < 2) return 9999;
    final cosLat = math.cos(userPos.latitude * math.pi / 180.0);
    const metersPerDegLat = 111320.0;
    double minM = double.infinity;

    for (int i = 0; i < routeStops.length - 1; i++) {
      final ay = (routeStops[i]['lat'] as num).toDouble();
      final ax0 = (routeStops[i]['lng'] as num).toDouble();
      final by = (routeStops[i + 1]['lat'] as num).toDouble();
      final bx0 = (routeStops[i + 1]['lng'] as num).toDouble();

      final ax = ax0 * cosLat, bx = bx0 * cosLat, px = userPos.longitude * cosLat;
      final py = userPos.latitude;
      final dx = bx - ax, dy = by - ay;
      final lenSq = (dx * dx + dy * dy) == 0 ? 1e-12 : (dx * dx + dy * dy);
      final t = (((px - ax) * dx + (py - ay) * dy) / lenSq).clamp(0.0, 1.0);
      final projX = ax + t * dx;
      final projY = ay + t * dy;
      final distM = math.sqrt((px - projX) * (px - projX) + (py - projY) * (py - projY)) * metersPerDegLat;
      if (distM < minM) minM = distM;
    }
    return minM.round();
  }

  void _computeNearestOfficialStop(LatLng userPos) {
    const Distance dist = Distance();
    double minMeters = double.infinity;
    Map<String, dynamic> closest = officialStops[0];

    double minServingMeters = double.infinity;
    Map<String, dynamic> closestServing = officialStops[0];

    double minTerminalMeters = double.infinity;
    Map<String, dynamic> closestTerminal = officialStops[0];

    final selectedKey = isBus1Selected ? "servesLine4" : "servesLine4B";

    for (var stop in officialStops) {
      final double meters = dist.as(LengthUnit.Meter, userPos, LatLng((stop["lat"] as num).toDouble(), (stop["lng"] as num).toDouble()));
      if (meters < minMeters) {
        minMeters = meters;
        closest = stop;
      }
      if (stop[selectedKey] == true && meters < minServingMeters) {
        minServingMeters = meters;
        closestServing = stop;
      }
      if (stop[selectedKey] == true && stop["stopType"] == "terminal" && meters < minTerminalMeters) {
        minTerminalMeters = meters;
        closestTerminal = stop;
      }
    }

    nearestGpsStopName = closest["name"];
    nearestStopMeters = minMeters.round();
    nearestStopHasShelter = closest["hasShelter"] == true;
    nearestStopIsAuthorized = closest["isAuthorized"] != false;
    nearestStopServesSelectedBus = closest[selectedKey] == true;

    nearestServingStopName = closestServing["name"];
    nearestServingStopNameAm = closestServing["nameAm"] ?? closestServing["name"];
    nearestServingStopMeters = minServingMeters.round();
    nearestServingStopHasShelter = closestServing["hasShelter"] == true;

    nearestTerminalName = closestTerminal["name"];
    nearestTerminalNameAm = closestTerminal["nameAm"] ?? closestTerminal["name"];
    nearestTerminalMeters = minTerminalMeters.round();

    distanceToActiveRouteMeters = _pointToActiveRouteMeters(userPos, activeRouteShelters);
    isUserOnActiveRoute = distanceToActiveRouteMeters <= 250 && nearestStopServesSelectedBus;

    gpsWalkDistanceText = "${minMeters.round()}m walk • ~${(minMeters / 80).ceil()} mins";
  }

  void setLocationFromCustomCoords(LatLng coords, String name, String subcity) {
    userCurrentLocation = coords;
    simplePlaceName = name;
    simplePlaceNameAm = name;
    simpleAreaName = subcity;
    _computeNearestOfficialStop(coords);
    notifyListeners();
  }

  void _fetchInitialTelemetry() async {
    try {
      final res = await http.get(Uri.parse("$serverUrl/api/v1/buses/live"));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        for (var b in data) { _updateBus(b); }
      }
    } catch (_) {}
  }

  void _initSocket() {
    _socket = IO.io(serverUrl, <String, dynamic>{'transports': ['websocket'], 'autoConnect': true});
    _socket?.on('telemetry_update', (data) => _updateBus(data));
    _socket?.on('route_delay_broadcast', (data) {
      activeDelayNotice = "⚠️ ${data['line']}: +${data['delayMinutes']}m (${data['cause']})";
      notifyListeners();
    });
    _socket?.on('route_delay_cleared', (_) {
      activeDelayNotice = null;
      notifyListeners();
    });
  }

  void _updateBus(dynamic b) {
    final passedList = (b['passedStopNames'] as List?)?.map((e) => e.toString()).toList();
    final upcomingList = (b['upcomingStopNames'] as List?)?.map((e) => e.toString()).toList();
    final approachingName = b['approachingStop']?['name']?.toString() ?? b['nextStop']?.toString();
    final distNext = (b['distanceToNextM'] as num?)?.toInt();
    final notice = b['shelterNotice'] is Map ? Map<String, dynamic>.from(b['shelterNotice']) : null;

    if (b['busId'] == 'ANB-1042') {
      bus1Location = LatLng((b['lat'] as num).toDouble(), (b['lng'] as num).toDouble());
      bus1Eta = (b['etaMinutes'] as num).toInt();
      bus1Speed = (b['speedKmh'] as num).toDouble();
      bus1Status = b['status'] ?? "On Time";
      if (passedList != null) bus1PassedList = passedList;
      if (approachingName != null) bus1ApproachingText = approachingName;
      bus1DistanceToNextM = distNext;
      if (upcomingList != null) bus1UpcomingList = upcomingList;
      bus1ShelterNotice = notice;
    } else if (b['busId'] == 'ANB-1088') {
      bus2Location = LatLng((b['lat'] as num).toDouble(), (b['lng'] as num).toDouble());
      bus2Eta = (b['etaMinutes'] as num).toInt();
      bus2Speed = (b['speedKmh'] as num).toDouble();
      bus2Status = b['status'] ?? "On Time";
      if (passedList != null) bus2PassedList = passedList;
      if (approachingName != null) bus2ApproachingText = approachingName;
      bus2DistanceToNextM = distNext;
      if (upcomingList != null) bus2UpcomingList = upcomingList;
      bus2ShelterNotice = notice;
    }
    notifyListeners();
  }
}