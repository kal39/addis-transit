import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:geolocator/geolocator.dart';

class TransitState extends ChangeNotifier {
  bool isAmharic = false;

  void toggleLanguage() {
    isAmharic = !isAmharic;
    notifyListeners();
  }

  double walletBalance = 184.50;

  Future<bool> deductFare(double fare) async {
    if (walletBalance >= fare) {
      walletBalance -= fare;
      notifyListeners();

      try {
        await http.post(
          Uri.parse("$serverUrl/api/v1/fare/pay"),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'amount': fare,
            'busId': selectedBusId,
            'commuterLocation': nearestGpsStopName,
          }),
        );
      } catch (_) {}
      return true;
    }
    return false;
  }

  // Official Anbessa Bus Stops along the pilot corridor
  final List<Map<String, dynamic>> officialStops = [
    {"name": "Megenagna Terminal (Gate 2)", "lat": 9.0197, "lng": 38.7989, "line": "Line 4 Express"},
    {"name": "Haya Hulet Station (22)", "lat": 9.0155, "lng": 38.7820, "line": "Line 4 Express"},
    {"name": "St. Urael Church Stop", "lat": 9.0160, "lng": 38.7780, "line": "Line 4B Local"},
    {"name": "Bambis Supermarket Platform", "lat": 9.0130, "lng": 38.7710, "line": "Line 4 Express"},
    {"name": "Kazanchis Commercial Hub", "lat": 9.0142, "lng": 38.7700, "line": "Line 4B Local"},
    {"name": "Stadium Station (Gate 3)", "lat": 9.0105, "lng": 38.7578, "line": "Line 4 Express"},
  ];

  // REAL ADDIS ABABA LANDMARKS (INCLUDING 4 KILO & 5 KILO)
  final List<Map<String, dynamic>> addisLandmarks = [
    {"name": "AAU 5 Kilo Campus (Technology)", "amharic": "አምስት ኪሎ ቴክኖሎጂ ግቢ", "subcity": "5 Kilo, Arada", "lat": 9.0440, "lng": 38.7615},
    {"name": "Arat Kilo (4 Kilo Monument)", "amharic": "አራት ኪሎ መታሰቢያ", "subcity": "4 Kilo, Arada", "lat": 9.0328, "lng": 38.7630},
    {"name": "AAU 6 Kilo (Main Campus)", "amharic": "ስድስት ኪሎ ዩኒቨርሲቲ", "subcity": "6 Kilo, Yeka", "lat": 9.0485, "lng": 38.7625},
    {"name": "Megenagna Terminal", "amharic": "መገናኛ ተርሚናል", "subcity": "Megenagna, Bole", "lat": 9.0197, "lng": 38.7989},
    {"name": "Haya Hulet (22 Mazoria)", "amharic": "22 ማዞሪያ (ጎላጉል)", "subcity": "22 Area, Yeka", "lat": 9.0155, "lng": 38.7820},
    {"name": "St. Urael Church", "amharic": "ቅዱስ ኡራኤል", "subcity": "Urael, Kirkos", "lat": 9.0162, "lng": 38.7775},
    {"name": "Bambis Supermarket", "amharic": "ባምቢስ ሱፐርማርኬት", "subcity": "Bambis, Kirkos", "lat": 9.0130, "lng": 38.7710},
    {"name": "Kazanchis Commercial Hub", "amharic": "ካዛንቺስ ንግድ ማዕከል", "subcity": "Kazanchis", "lat": 9.0142, "lng": 38.7700},
    {"name": "Addis Ababa Stadium", "amharic": "ስታዲየም ጌት 3", "subcity": "Stadium, Kirkos", "lat": 9.0105, "lng": 38.7578},
    {"name": "Mexico Square Terminal", "amharic": "ሜክሲኮ ተርሚናል", "subcity": "Mexico, Kirkos", "lat": 9.0108, "lng": 38.7444},
    {"name": "Piassa Churchill Avenue", "amharic": "ፒያሳ ቸርችል ጎዳና", "subcity": "Piassa, Arada", "lat": 9.0300, "lng": 38.7500},
  ];

  // REAL USER LOCATION VARIABLES
  bool isGpsPermissionGranted = false;
  bool isGpsLocating = false;
  LatLng? userCurrentLocation;
  String realStreetName = "AAU 5 Kilo / 4 Kilo Area";
  String realSubcityName = "5 Kilo, Arada Subcity, Addis Ababa";
  String exactCoordinatesText = "9.0440° N, 38.7615° E";

  String nearestGpsStopName = "Kazanchis Commercial Hub";
  String gpsWalkDistanceText = "Connecting corridor feeder";
  String recommendedLine = "Line 4B Local";

  void setLocationFromCustomCoords(LatLng coords, String name, String subcity) {
    userCurrentLocation = coords;
    realStreetName = name;
    realSubcityName = subcity;
    exactCoordinatesText = "${coords.latitude.toStringAsFixed(4)}° N, ${coords.longitude.toStringAsFixed(4)}° E";
    _computeNearestOfficialStop(coords);
    notifyListeners();
  }

  String selectedBusId = "ANB-1042";
  void selectBus(String busId) {
    selectedBusId = busId;
    notifyListeners();
  }

  // Live Telemetry
  LatLng bus1Location = const LatLng(9.0125, 38.7660); // Line 4
  int bus1Eta = 4;
  double bus1Speed = 24.5;
  String bus1Status = "On Time";

  LatLng bus2Location = const LatLng(9.0150, 38.7750); // Line 4B
  int bus2Eta = 9;
  double bus2Speed = 19.0;
  String bus2Status = "On Time";

  int get etaMinutes => bus1Eta;
  double get speedKmh => bus1Speed;
  String get userAddressName => nearestGpsStopName;

  String? activeDelayNotice;
  bool get isLine4Reliable => activeDelayNotice == null && bus1Speed > 15.0;

  String get reliabilityRecommendationTitle {
    if (isAmharic) {
      return isLine4Reliable ? "መስመር 4 ኤክስፕረስ ይመረጣል (ፈጣን እና አስተማማኝ)" : "መስመር 4B ሎካል ይመረጣል (የትራፊክ መጨናነቅን ለማስቀረት)";
    } else {
      return isLine4Reliable ? "Line 4 Express Recommended (Fastest & High Reliability)" : "Line 4B Local Recommended (Bypasses Traffic Delay)";
    }
  }

  String get reliabilityRecommendationReason {
    if (isAmharic) {
      return isLine4Reliable
          ? "መስመር 4 በመደበኛ ፍጥነት (${bus1Speed.toStringAsFixed(1)} km/h) ያለምንም መዘግየት እየተጓዘ ነው።"
          : "በመስመር 4 ዋና መንገድ ላይ መጨናነቅ አለ። መስመር 4B በካዛንቺስ በኩል ፈጣን ነው።";
    } else {
      return isLine4Reliable
          ? "Line 4 is operating smoothly at ${bus1Speed.toStringAsFixed(1)} km/h with zero active delay alerts."
          : "Line 4 is experiencing congestion. Line 4B via Kazanchis bypass offers better reliability.";
    }
  }

  IO.Socket? _socket;
  final String serverUrl = "http://localhost:5000";

  TransitState() {
    _initSocket();
    _fetchInitialTelemetry();
    requestAndTrackUserLocation();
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

      Position pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      userCurrentLocation = LatLng(pos.latitude, pos.longitude);
      isGpsPermissionGranted = true;
      exactCoordinatesText = "${pos.latitude.toStringAsFixed(4)}° N, ${pos.longitude.toStringAsFixed(4)}° E";

      // 1. Precise local match against 4 Kilo, 5 Kilo, 6 Kilo, etc.
      double minDiff = 999999;
      Map<String, dynamic> closestLm = addisLandmarks[0];

      for (var l in addisLandmarks) {
        double dLat = pos.latitude - l['lat'];
        double dLng = pos.longitude - l['lng'];
        double diff = (dLat * dLat) + (dLng * dLng);
        if (diff < minDiff) {
          minDiff = diff;
          closestLm = l;
        }
      }

      realStreetName = isAmharic ? closestLm['amharic'] : closestLm['name'];
      realSubcityName = closestLm['subcity'];

      // 2. Also try reverse geocoding API from backend
      try {
        final revRes = await http.get(Uri.parse("$serverUrl/api/v1/places/reverse?lat=${pos.latitude}&lng=${pos.longitude}"));
        if (revRes.statusCode == 200) {
          final revData = jsonDecode(revRes.body);
          if (revData['name'] != null && revData['name'].toString().isNotEmpty) {
            realStreetName = isAmharic ? closestLm['amharic'] : revData['name'];
            realSubcityName = revData['subcity'] ?? closestLm['subcity'];
          }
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

  void _computeNearestOfficialStop(LatLng userPos) {
    const Distance distanceCalculator = Distance();
    double shortestMeters = double.infinity;
    Map<String, dynamic> closest = officialStops[0];

    for (var stop in officialStops) {
      final double meters = distanceCalculator.as(LengthUnit.Meter, userPos, LatLng(stop["lat"], stop["lng"]));
      if (meters < shortestMeters) {
        shortestMeters = meters;
        closest = stop;
      }
    }

    nearestGpsStopName = closest["name"];
    recommendedLine = closest["line"];

    if (shortestMeters < 1000) {
      final walkMins = (shortestMeters / 80).ceil();
      gpsWalkDistanceText = "${shortestMeters.round()}m walk • ~$walkMins mins";
    } else {
      final km = (shortestMeters / 1000).toStringAsFixed(1);
      gpsWalkDistanceText = "$km km from corridor";
    }
  }

  void _fetchInitialTelemetry() async {
    try {
      final res = await http.get(Uri.parse("$serverUrl/api/v1/buses/live"));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        for (var b in data) {
          _updateBus(b);
        }
      }
    } catch (_) {}
  }

  void _initSocket() {
    _socket = IO.io(serverUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': true,
    });

    _socket?.on('telemetry_update', (data) => _updateBus(data));
    _socket?.on('route_delay_broadcast', (data) {
      activeDelayNotice = "⚠️ ${data['line']}: +${data['delayMinutes']} MINS (${data['cause']})";
      notifyListeners();
    });
    _socket?.on('route_delay_cleared', (_) {
      activeDelayNotice = null;
      notifyListeners();
    });
  }

  void _updateBus(dynamic b) {
    if (b['busId'] == 'ANB-1042') {
      bus1Location = LatLng((b['lat'] as num).toDouble(), (b['lng'] as num).toDouble());
      bus1Eta = (b['etaMinutes'] as num).toInt();
      bus1Speed = (b['speedKmh'] as num).toDouble();
      bus1Status = b['status'] ?? "On Time";
    } else if (b['busId'] == 'ANB-1088') {
      bus2Location = LatLng((b['lat'] as num).toDouble(), (b['lng'] as num).toDouble());
      bus2Eta = (b['etaMinutes'] as num).toInt();
      bus2Speed = (b['speedKmh'] as num).toDouble();
      bus2Status = b['status'] ?? "On Time";
    }
    notifyListeners();
  }
}
