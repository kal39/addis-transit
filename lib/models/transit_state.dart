import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage { en, am, om }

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
  AppLanguage currentLanguage = AppLanguage.en;
  bool get isAmharic => currentLanguage == AppLanguage.am;
  bool get isAfaanOromo => currentLanguage == AppLanguage.om;

  String tr(String en, String am, String om) {
    switch (currentLanguage) {
      case AppLanguage.am:
        return am;
      case AppLanguage.om:
        return om;
      case AppLanguage.en:
        return en;
    }
  }

  String get currentLangBadge {
    switch (currentLanguage) {
      case AppLanguage.en:
        return "EN";
      case AppLanguage.am:
        return "አማ";
      case AppLanguage.om:
        return "OR";
    }
  }

  Future<void> setLanguage(AppLanguage lang) async {
    currentLanguage = lang;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('addis_lang', lang.name);
    } catch (_) {}
  }

  Future<void> toggleLanguage() async {
    final next = currentLanguage == AppLanguage.en
        ? AppLanguage.am
        : (currentLanguage == AppLanguage.am ? AppLanguage.om : AppLanguage.en);
    await setLanguage(next);
  }

  String localizedStopName(String englishName) {
    final lower = englishName.toLowerCase();
    for (final s in officialStops) {
      if ((s['name']?.toString() ?? '').toLowerCase() == lower) {
        return tr(
          s['name']?.toString() ?? englishName,
          s['nameAm']?.toString() ?? englishName,
          s['nameOm']?.toString() ?? englishName,
        );
      }
    }
    return englishName;
  }

  String localizedOperator(String op) {
    if (op.contains('Addis Ababa Bus Service')) {
      return tr(op, 'የአዲስ አበባ አውቶቡስ አገልግሎት ድርጅት', 'Dhaabbata Tajaajila Awtoobisii Finfinnee');
    }
    if (op.contains('Addis Ababa Transport Bureau')) {
      return tr(op, 'የአዲስ አበባ ትራንስፖርት ቢሮ', 'Biiroo Geejjibaa Finfinnee');
    }
    if (op.contains('Sheger')) {
      return tr(op, 'አንበሳ እና ሸገር የከተማ አውቶቡስ', 'Awtoobisii Anbassaa fi Shagar');
    }
    return tr(op, 'አንበሳ የከተማ አውቶቡስ', 'Awtoobisii Magaalaa Anbassaa');
  }

  bool isPassengerSignedIn = false;
  String userPhoneNumber = "Not Signed In";
  String userName = "Guest Commuter";
  String selectedSimSlot = "SIM 1 (Ethio Telecom)";
  String? _sessionToken;
  String _deviceId = "";
  String? demoOtpCode;
  String? lastAuthError;
  String? lastPaymentError;

  double walletBalance = 184.50;
  List<TransitReceipt> tripHistory = [];

  Future<void> _ensureDeviceId() async {
    if (_deviceId.isNotEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      var id = prefs.getString('addis_device_id');
      if (id == null || id.isEmpty) {
        id = "DEV-${DateTime.now().millisecondsSinceEpoch}-${math.Random().nextInt(9999)}";
        await prefs.setString('addis_device_id', id);
      }
      _deviceId = id;
    } catch (_) {
      _deviceId = "DEV-${DateTime.now().millisecondsSinceEpoch}-${math.Random().nextInt(9999)}";
    }
  }

  Future<void> _restoreSession() async {
    await _ensureDeviceId();
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLang = prefs.getString('addis_lang');
      if (savedLang == 'am') currentLanguage = AppLanguage.am;
      if (savedLang == 'om') currentLanguage = AppLanguage.om;

      final savedToken = prefs.getString('addis_session_token');
      final savedName = prefs.getString('addis_user_name');
      final savedPhone = prefs.getString('addis_user_phone');
      final savedSim = prefs.getString('addis_user_sim');

      if (savedToken != null && savedName != null && savedPhone != null) {
        _sessionToken = savedToken;
        userName = savedName;
        userPhoneNumber = savedPhone;
        selectedSimSlot = savedSim ?? "SIM 1 (Ethio Telecom)";
        isPassengerSignedIn = true;
        notifyListeners();
        await refreshWalletAndReceipts();
      } else {
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> refreshWalletAndReceipts() async {
    if (!isPassengerSignedIn || _sessionToken == null) return;
    try {
      final cleanPhone = userPhoneNumber.replaceAll(RegExp(r'[\s\-()]'), '');
      final res = await http.get(
        Uri.parse("$serverUrl/api/v1/wallet/balance?phone=${Uri.encodeComponent(cleanPhone)}&token=${Uri.encodeComponent(_sessionToken!)}"),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['walletBalance'] is num) {
          walletBalance = (data['walletBalance'] as num).toDouble();
        }
        if (data['transactions'] is List) {
          tripHistory = (data['transactions'] as List).map((t) {
            final amtStr = (t['amount'] ?? '5.00').toString().replaceAll(RegExp(r'[^0-9.]'), '');
            return TransitReceipt(
              txId: t['txId']?.toString() ?? '',
              busId: t['busId']?.toString() ?? '',
              line: t['line']?.toString() ?? '',
              boardingStop: t['station']?.toString() ?? '',
              destination: t['destination']?.toString() ?? 'Mexico Square Terminal',
              amount: double.tryParse(amtStr) ?? 5.0,
              time: t['time']?.toString() ?? '',
              qrCode: t['qrCode']?.toString() ?? t['txId']?.toString() ?? '',
              passengerName: t['passenger']?.toString() ?? userName,
              passengerCount: (t['passengerCount'] as num?)?.toInt() ?? 1,
            );
          }).toList();
        }
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<bool> topUpWallet(double amount) async {
    if (!isPassengerSignedIn || _sessionToken == null) return false;
    try {
      final cleanPhone = userPhoneNumber.replaceAll(RegExp(r'[\s\-()]'), '');
      final res = await http.post(
        Uri.parse("$serverUrl/api/v1/wallet/topup"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': cleanPhone, 'sessionToken': _sessionToken, 'amount': amount}),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['walletBalance'] is num) {
          walletBalance = (data['walletBalance'] as num).toDouble();
          notifyListeners();
        }
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<String?> requestOtpForPhone(String phone, String simSlot) async {
    lastAuthError = null;
    demoOtpCode = null;
    if (isPassengerSignedIn) {
      lastAuthError = tr(
        "Double sign-in denied: already signed in on this device. Please sign out first.",
        "ቀድሞውኑ በዚህ ስልክ ገብተዋል። መጀመሪያ ይውጡ።",
        "Kanaan dura bilbila kanaan seentaniittu. Dura ba'aa.",
      );
      notifyListeners();
      return null;
    }

    await _ensureDeviceId();
    final cleanPhone = phone.replaceAll(RegExp(r'[\s\-()]'), '');
    if (cleanPhone.length < 9) {
      lastAuthError = tr(
        "Enter a valid Ethiopian phone number",
        "ትክክለኛ ስልክ ቁጥር ያስገቡ",
        "Lakkoofsa bilbilaa Itoophiyaa sirrii galchaa",
      );
      notifyListeners();
      return null;
    }

    try {
      final res = await http.post(
        Uri.parse("$serverUrl/api/v1/auth/request-otp"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': cleanPhone, 'simSlot': simSlot, 'deviceId': _deviceId}),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        demoOtpCode = data['demoOtp']?.toString();
        selectedSimSlot = simSlot;
        notifyListeners();
        return demoOtpCode ?? "SMS_SENT";
      }
      final err = jsonDecode(res.body);
      lastAuthError = err['error']?.toString() ?? tr("Could not send OTP", "OTP መላክ አልተቻለም", "OTP erguun hin danda'amne");
      notifyListeners();
      return null;
    } catch (_) {
      demoOtpCode = "4829";
      selectedSimSlot = simSlot;
      notifyListeners();
      return demoOtpCode;
    }
  }

  Future<bool> verifyOtpAndRegister({
    required String name,
    required String phone,
    required String simSlot,
    required String otp,
    required String pin,
  }) async {
    lastAuthError = null;
    if (isPassengerSignedIn) {
      lastAuthError = tr(
        "Double sign-in denied: please sign out first.",
        "ቀድሞውኑ ገብተዋል። መጀመሪያ ይውጡ።",
        "Kanaan dura seentaniittu. Dura ba'aa.",
      );
      notifyListeners();
      return false;
    }

    await _ensureDeviceId();
    final cleanName = name.trim();
    final cleanPhone = phone.replaceAll(RegExp(r'[\s\-()]'), '');
    final cleanOtp = otp.trim();
    final cleanPin = pin.trim();

    if (cleanName.length < 2 || cleanPhone.length < 9) {
      lastAuthError = tr(
        "Enter your full name and phone number",
        "ሙሉ ስም እና ስልክ ቁጥር ያስገቡ",
        "Maqaa guutuu fi lakkoofsa bilbilaa galchaa",
      );
      notifyListeners();
      return false;
    }
    if (!RegExp(r'^\d{4}$').hasMatch(cleanPin)) {
      lastAuthError = tr(
        "Payment PIN must be exactly 4 digits",
        "የክፍያ PIN 4 አሃዝ መሆን አለበት",
        "PIN kaffaltii dijiitii 4 qofa ta'uu qaba",
      );
      notifyListeners();
      return false;
    }
    if (cleanOtp.length < 4) {
      lastAuthError = tr(
        "Enter the 4-digit OTP verification code",
        "የማረጋገጫ OTP ኮድ ያስገቡ",
        "Koodii mirkaneessaa OTP dijiitii 4 galchaa",
      );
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
          'deviceId': _deviceId,
        }),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final token = data['sessionToken']?.toString() ?? "LOCAL-${DateTime.now().millisecondsSinceEpoch}";
        if (data['walletBalance'] is num) walletBalance = (data['walletBalance'] as num).toDouble();
        await _persistSignedInUser(cleanName, phone.trim(), simSlot, token);
        await refreshWalletAndReceipts();
        return true;
      }
      final err = jsonDecode(res.body);
      lastAuthError = err['error']?.toString() ?? tr("OTP verification failed", "የOTP ማረጋገጫ አልተሳካም", "Mirkaneessi OTP hin milkoofne");
      notifyListeners();
      return false;
    } catch (_) {
      if (demoOtpCode != null && cleanOtp == demoOtpCode) {
        final token = "OFFLINE-${DateTime.now().millisecondsSinceEpoch}";
        await _persistSignedInUser(cleanName, phone.trim(), simSlot, token);
        return true;
      }
      lastAuthError = tr(
        "Server unreachable & OTP did not match",
        "ሰርቨሩን ማግኘት አልተቻለም ወይም OTP ትክክል አይደለም",
        "Sarvarri hin argamne ykn OTP sirrii miti",
      );
      notifyListeners();
      return false;
    }
  }

  Future<void> _persistSignedInUser(String name, String phone, String simSlot, String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('addis_session_token', token);
      await prefs.setString('addis_user_name', name);
      await prefs.setString('addis_user_phone', phone);
      await prefs.setString('addis_user_sim', simSlot);
    } catch (_) {}

    _sessionToken = token;
    userName = name;
    userPhoneNumber = phone;
    selectedSimSlot = simSlot;
    isPassengerSignedIn = true;
    demoOtpCode = null;
    notifyListeners();
  }

  Future<void> signOutPassenger() async {
    final cleanPhone = userPhoneNumber.replaceAll(RegExp(r'[\s\-()]'), '');
    try {
      await http.post(
        Uri.parse("$serverUrl/api/v1/auth/logout"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'phone': cleanPhone,
          'sessionToken': _sessionToken,
          'deviceId': _deviceId,
        }),
      );
    } catch (_) {}

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('addis_session_token');
      await prefs.remove('addis_user_name');
      await prefs.remove('addis_user_phone');
      await prefs.remove('addis_user_sim');
    } catch (_) {}

    isPassengerSignedIn = false;
    userName = "Guest Commuter";
    userPhoneNumber = "Not Signed In";
    _sessionToken = null;
    demoOtpCode = null;
    lastAuthError = null;
    notifyListeners();
  }

  bool isGpsPermissionGranted = false;
  bool isGpsLocating = false;
  LatLng? userCurrentLocation;
  String simplePlaceName = "AAU 5 Kilo Campus";
  String simplePlaceNameAm = "አምስት ኪሎ ቴክኖሎጂ ግቢ";
  String simplePlaceNameOm = "Kaampaasii Tekinoloojii 5 Kiiloo AAU";
  String simpleAreaName = "Arada Subcity, Addis Ababa";
  String simpleAreaNameAm = "አራዳ ክፍለ ከተማ፣ አዲስ አበባ";
  String simpleAreaNameOm = "Kutaa Magaalaa Araadaa, Finfinnee";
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
  String nearestServingStopNameOm = "Buufata Istaadiyeemii (Karra 3)";
  int nearestServingStopMeters = 3600;
  bool nearestServingStopHasShelter = true;

  String nearestTerminalName = "Mexico Square Terminal";
  String nearestTerminalNameAm = "ሜክሲኮ አደባባይ ተርሚናል";
  String nearestTerminalNameOm = "Buufata Addabaabayii Meeksikoo";
  int nearestTerminalMeters = 4100;

  List<Map<String, dynamic>> officialStops = [
    {"id": "SH_01", "name": "Megenagna Terminal (Gate 2)", "nameAm": "መገናኛ ተርሚናል (በር 2)", "nameOm": "Buufata Maganaanyaa (Karra 2)", "lat": 9.0197, "lng": 38.7989, "stopType": "terminal", "isAuthorized": true, "hasShelter": true, "servesLine4": true, "servesLine4B": true, "orderLine4": 1, "orderLine4B": 1},
    {"id": "SH_11", "name": "Lem Hotel Shelter", "nameAm": "ሌም ሆቴል ፌርማታ", "nameOm": "Buufata Hoteela Leem", "lat": 9.01788, "lng": 38.79590, "stopType": "shelter", "isAuthorized": true, "hasShelter": true, "servesLine4": true, "servesLine4B": false, "orderLine4": 2, "orderLine4B": null},
    {"id": "SH_02", "name": "22 / Signal Shelter", "nameAm": "ሲግናል / 22 ፌርማታ ጥላ", "nameOm": "Buufata Siignaalii / 22", "lat": 9.01621, "lng": 38.78966, "stopType": "shelter", "isAuthorized": true, "hasShelter": true, "servesLine4": true, "servesLine4B": false, "orderLine4": 3, "orderLine4B": null},
    {"id": "SH_03", "name": "Hayahulet Bypass Stop", "nameAm": "22 ባይፓስ ፌርማታ", "nameOm": "Iddoo Dhaabbii Baaypaasii 22", "lat": 9.0180, "lng": 38.7860, "stopType": "bay", "isAuthorized": true, "hasShelter": false, "servesLine4": false, "servesLine4B": true, "orderLine4": null, "orderLine4B": 2},
    {"id": "SH_04", "name": "Haya Hulet Station (22)", "nameAm": "22 ማዞሪያ ፌርማታ", "nameOm": "Buufata 22 Maazooriyaa", "lat": 9.01483, "lng": 38.78326, "stopType": "shelter", "isAuthorized": true, "hasShelter": true, "servesLine4": true, "servesLine4B": false, "orderLine4": 4, "orderLine4B": null},
    {"id": "SH_05", "name": "St. Urael Church Stop", "nameAm": "ቅዱስ ኡራኤል ፌርማታ", "nameOm": "Buufata Qiddus Uraa'el", "lat": 9.0160, "lng": 38.7780, "stopType": "shelter", "isAuthorized": true, "hasShelter": true, "servesLine4": false, "servesLine4B": true, "orderLine4": null, "orderLine4B": 3},
    {"id": "SH_06", "name": "Bambis Supermarket Platform", "nameAm": "ባምቢስ የተፈቀደ ፌርማታ", "nameOm": "Buufata Baambis", "lat": 9.0130, "lng": 38.7710, "stopType": "shelter", "isAuthorized": true, "hasShelter": true, "servesLine4": true, "servesLine4B": false, "orderLine4": 5, "orderLine4B": null},
    {"id": "SH_07", "name": "Kazanchis Commercial Hub", "nameAm": "ካዛንቺስ ንግድ ማዕከል ፌርማታ", "nameOm": "Giddugala Daldalaa Kaazaanchiis", "lat": 9.0142, "lng": 38.7700, "stopType": "shelter", "isAuthorized": true, "hasShelter": true, "servesLine4": false, "servesLine4B": true, "orderLine4": null, "orderLine4B": 4},
    {"id": "SH_08", "name": "Estifanos / Meskel Sq. Shelter", "nameAm": "እስጢፋኖስ / መስቀል አደባባይ ፌርማታ", "nameOm": "Buufata Isxifaanos / Addabaabayii Masqalaa", "lat": 9.01100, "lng": 38.76366, "stopType": "shelter", "isAuthorized": true, "hasShelter": true, "servesLine4": true, "servesLine4B": true, "orderLine4": 6, "orderLine4B": 5},
    {"id": "SH_09", "name": "Stadium Station (Gate 3)", "nameAm": "ስታዲየም ፌርማታ (በር 3)", "nameOm": "Buufata Istaadiyeemii (Karra 3)", "lat": 9.01149, "lng": 38.76006, "stopType": "shelter", "isAuthorized": true, "hasShelter": true, "servesLine4": true, "servesLine4B": true, "orderLine4": 7, "orderLine4B": 6},
    {"id": "SH_12", "name": "Legehar (Old Train Station)", "nameAm": "ለገሃር ፌርማታ", "nameOm": "Lagaahaar (Buufata Baaburaa Durii)", "lat": 9.01096, "lng": 38.75331, "stopType": "bay", "isAuthorized": true, "hasShelter": false, "servesLine4": true, "servesLine4B": true, "orderLine4": 8, "orderLine4B": 7},
    {"id": "SH_13", "name": "Buna Ena Shay Stop", "nameAm": "ቡና እና ሻይ ፌርማታ", "nameOm": "Iddoo Dhaabbii Bunaa fi Shaayii", "lat": 9.01096, "lng": 38.74827, "stopType": "bay", "isAuthorized": true, "hasShelter": false, "servesLine4": true, "servesLine4B": true, "orderLine4": 9, "orderLine4B": 8},
    {"id": "SH_10", "name": "Mexico Square Terminal", "nameAm": "ሜክሲኮ አደባባይ ተርሚናል", "nameOm": "Buufata Addabaabayii Meeksikoo", "lat": 9.0108, "lng": 38.7444, "stopType": "terminal", "isAuthorized": true, "hasShelter": true, "servesLine4": true, "servesLine4B": true, "orderLine4": 10, "orderLine4B": 9},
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
  String get activePassedText => activePassedList.isEmpty ? tr("Starting at Megenagna Terminal", "ከመገናኛ ተርሚናል እየተነሳ ነው", "Buufata Maganaanyaa irraa ka'aa jira") : activePassedList.map(localizedStopName).join(" ➔ ");
  String get activeApproachingText {
    final base = localizedStopName(isBus1Selected ? bus1ApproachingText : bus2ApproachingText);
    final distM = isBus1Selected ? bus1DistanceToNextM : bus2DistanceToNextM;
    return distM != null ? "$base ($distM${tr("m", "ሜ", "m")})" : base;
  }
  List<String> get activeUpcomingList => isBus1Selected ? bus1UpcomingList : bus2UpcomingList;
  String get activeUpcomingText => activeUpcomingList.isEmpty ? tr("Arriving at Mexico Square Terminal", "ወደ ሜክሲኮ አደባባይ ተርሚናል ደርሷል", "Buufata Meeksikoo ga'aa jira") : activeUpcomingList.map(localizedStopName).join(" ➔ ");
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
    if (meters >= 1000) return "${(meters / 1000).toStringAsFixed(1)} ${tr("km", "ኪ.ሜ", "km")}";
    return "$meters${tr("m", "ሜ", "m")}";
  }

  String get boardingRecommendationTitle {
    if (isUserOnActiveRoute) {
      return tr(
        "On Route • Wait at Authorized Stop",
        "በመስመሩ ላይ ነዎት — የሚጠብቁበት ፌርማታ",
        "Karaa irra jirtu • Buufata eeyyamametti eegaa",
      );
    }
    return tr(
      "Away from Bus Route • Head to Terminal",
      "ከመስመሩ ውጭ ነዎት — የሚቀርብ ተርሚናል",
      "Karaa irraa fagaattaniittu • Gara buufataatti deemaa",
    );
  }

  String get boardingRecommendationMessage {
    final lineLabel = isBus1Selected
        ? tr("Line 4 (ANB-1042)", "መስመር 4 (ANB-1042)", "Sarara 4 (ANB-1042)")
        : tr("Line 4B (ANB-1088)", "መስመር 4B (ANB-1088)", "Sarara 4B (ANB-1088)");
    final stopName = tr(nearestServingStopName, nearestServingStopNameAm, nearestServingStopNameOm);
    final terminalName = tr(nearestTerminalName, nearestTerminalNameAm, nearestTerminalNameOm);

    if (isUserOnActiveRoute) {
      final shelterNote = nearestServingStopHasShelter
          ? tr(" (Covered Shelter)", " (ጥላ ያለው)", " (Gaaddisa qabu)")
          : "";
      final passedNote = hasCurrentBusPassedNearestStop
          ? tr(
              " • Current bus already departed here; wait here for the next unit",
              " • አሁን ያለው አውቶቡስ ይህን ፌርማታ አልፏል፤ ለቀጣዩ አውቶቡስ እዚህ ይጠብቁ",
              " • Awtoobisiin ammaa buufata kana darbeera; isa itti aanu asuma eegaa",
            )
          : "";
      return tr(
        "For $lineLabel, please wait at $stopName$shelterNote (${formatMeters(nearestServingStopMeters)})$passedNote.",
        "ለ$lineLabel እባክዎ በ${formatMeters(nearestServingStopMeters)} ርቀት ላይ በሚገኘው «$stopName»$shelterNote የተፈቀደ ፌርማታ ይጠብቁ$passedNote።",
        "Sarara $lineLabel f, buufata eeyyamame \"$stopName\"$shelterNote (${formatMeters(nearestServingStopMeters)}) irratti eegaa$passedNote.",
      );
    }

    final distRouteTxt = formatMeters(distanceToActiveRouteMeters);
    if (nearestTerminalName == nearestServingStopName) {
      return tr(
        "You are $distRouteTxt away from the $lineLabel route. Head to nearest terminal: $terminalName (${formatMeters(nearestTerminalMeters)}) to board.",
        "ከ$lineLabel መስመር $distRouteTxt ርቀት ላይ ነዎት። ለመሳፈር በ${formatMeters(nearestTerminalMeters)} ወደሚገኘው «$terminalName» ተርሚናል ይሂዱ።",
        "Karaa $lineLabel irraa $distRouteTxt fagaattaniittu. Yaabbachuuf gara buufata dhiyoo $terminalName (${formatMeters(nearestTerminalMeters)}) deemaa.",
      );
    }
    return tr(
      "You are $distRouteTxt away from $lineLabel. Stand at nearest terminal $terminalName (${formatMeters(nearestTerminalMeters)}) or nearest authorized stop $stopName (${formatMeters(nearestServingStopMeters)}).",
      "ከ$lineLabel መስመር $distRouteTxt ርቀት ላይ ነዎት። ወደ ቅርቡ ተርሚናል «$terminalName» (${formatMeters(nearestTerminalMeters)}) ወይም ወደ ቅርቡ የተፈቀደ ፌርማታ «$stopName» (${formatMeters(nearestServingStopMeters)}) ይሂዱ።",
      "Karaa $lineLabel irraa $distRouteTxt fagaattaniittu. Gara buufata guddaa dhiyoo $terminalName (${formatMeters(nearestTerminalMeters)}) ykn buufata eeyyamame $stopName (${formatMeters(nearestServingStopMeters)}) deemaa.",
    );
  }

  String get realStreetName => tr(simplePlaceName, simplePlaceNameAm, simplePlaceNameOm);
  String get realSubcityName => tr(simpleAreaName, simpleAreaNameAm, simpleAreaNameOm);
  String get localizedNearestGpsStop => localizedStopName(nearestGpsStopName);
  String get localizedWalkDistanceText {
    final mins = (nearestStopMeters / 80).ceil();
    return tr(
      "${nearestStopMeters}m walk • ~$mins mins",
      "${nearestStopMeters}ሜ የእግር ጉዞ • ~$mins ደቂቃ",
      "Deemsa miilaa ${nearestStopMeters}m • ~daq. $mins",
    );
  }
  String get exactCoordinatesText => "${userCurrentLocation?.latitude.toStringAsFixed(4) ?? '9.0440'}° N, ${userCurrentLocation?.longitude.toStringAsFixed(4) ?? '38.7615'}° E";

  String? activeDelayNotice;
  final String serverUrl = const String.fromEnvironment('API_URL', defaultValue: 'http://localhost:5000');
  io.Socket? _socket;

  TransitState() {
    _computeNearestOfficialStop(const LatLng(9.0440, 38.7615));
    _restoreSession();
    _initSocket();
    _fetchShelters();
    _fetchInitialTelemetry();
    requestAndTrackUserLocation();

    tripHistory.add(
      TransitReceipt(
        txId: "ANB-TX-9841",
        busId: "ANB-1042",
        line: "Line 4 Anbessa Express",
        boardingStop: "Megenagna Terminal (Gate 2)",
        destination: "Mexico Square Terminal",
        amount: 5.00,
        time: "08:34 AM",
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
      lastPaymentError = tr(
        "Please sign in and verify your phone first",
        "እባክዎ መጀመሪያ ይግቡ",
        "Maaloo dura seenaa lakkoofsa keessan mirkaneessaa",
      );
      return null;
    }

    final cleanPin = pin.trim();
    if (!RegExp(r'^\d{4}$').hasMatch(cleanPin)) {
      lastPaymentError = tr(
        "Enter your 4-digit Payment PIN",
        "4 አሃዝ የክፍያ PIN ያስገቡ",
        "PIN kaffaltii dijiitii 4 galchaa",
      );
      return null;
    }

    final int riders = passengerCount.clamp(1, 4);
    final double totalFare = 5.00 * riders;
    if (walletBalance < totalFare) {
      lastPaymentError = tr(
        "Insufficient wallet balance for $riders rider(s)",
        "በቂ ቀሪ ሂሳብ የለም",
        "Hafteen herregaa gahaan hin jiru",
      );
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
          'sessionToken': _sessionToken,
          'pin': cleanPin,
          'commuterLat': userCurrentLocation?.latitude,
          'commuterLng': userCurrentLocation?.longitude,
        }),
      );
      if (res.statusCode == 401 || res.statusCode == 402 || res.statusCode == 403 || res.statusCode == 429) {
        final err = jsonDecode(res.body);
        lastPaymentError = err['error']?.toString() ?? tr("Payment rejected", "ክፍያው አልተሳካም", "Kaffaltiin kufameera");
        return null;
      }
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        if (body['walletBalance'] is num) {
          walletBalance = (body['walletBalance'] as num).toDouble();
        } else {
          walletBalance -= totalFare;
        }
        final tx = body['tx'];
        if (tx is Map) {
          syncedTxId = tx['txId']?.toString() ?? generatedTxId;
          syncedTime = tx['time']?.toString() ?? fallbackTime;
          syncedStop = tx['station']?.toString() ?? boardingStop;
        }
        final serverReceipt = TransitReceipt(
          txId: syncedTxId,
          busId: scannedBusId,
          line: lineName,
          boardingStop: syncedStop,
          destination: "Mexico Square Terminal",
          amount: totalFare,
          time: syncedTime,
          qrCode: (tx is Map && tx['qrCode'] != null) ? tx['qrCode'].toString() : "ANBESSA-PASS-$scannedBusId-$syncedTxId",
          passengerName: userName,
          passengerCount: riders,
        );
        tripHistory.insert(0, serverReceipt);
        notifyListeners();
        return serverReceipt;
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
          simplePlaceNameOm = data['simpleNameOm'] ?? simplePlaceName;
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
    nearestServingStopNameOm = closestServing["nameOm"] ?? closestServing["name"];
    nearestServingStopMeters = minServingMeters.round();
    nearestServingStopHasShelter = closestServing["hasShelter"] == true;

    nearestTerminalName = closestTerminal["name"];
    nearestTerminalNameAm = closestTerminal["nameAm"] ?? closestTerminal["name"];
    nearestTerminalNameOm = closestTerminal["nameOm"] ?? closestTerminal["name"];
    nearestTerminalMeters = minTerminalMeters.round();

    distanceToActiveRouteMeters = _pointToActiveRouteMeters(userPos, activeRouteShelters);
    isUserOnActiveRoute = distanceToActiveRouteMeters <= 250 && nearestStopServesSelectedBus;

    gpsWalkDistanceText = "${minMeters.round()}m walk • ~${(minMeters / 80).ceil()} mins";
  }

  void setLocationFromCustomCoords(LatLng coords, String name, String subcity) {
    userCurrentLocation = coords;
    simplePlaceName = name;
    simplePlaceNameAm = name;
    simplePlaceNameOm = name;
    simpleAreaName = subcity;
    simpleAreaNameAm = subcity;
    simpleAreaNameOm = subcity;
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
    _socket = io.io(serverUrl, <String, dynamic>{'transports': ['websocket'], 'autoConnect': true});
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