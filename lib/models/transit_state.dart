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
            'busId': 'ANB-1042',
            'commuterLocation': userAddressName.split('(')[0],
          }),
        );
      } catch (_) {}
      return true;
    }
    return false;
  }

  LatLng? userCurrentLocation;
  String userAddressName = "Megenagna Terminal (መገናኛ)";
  bool isGpsLocating = false;

  LatLng busLocation = const LatLng(9.0190, 38.7950);
  int etaMinutes = 4;
  double distanceKm = 1.8;
  double speedKmh = 24.5;
  String status = "On Time";
  String nextStop = "Stadium Station";
  String connectionStatus = "Live GPS Stream";

  // ACTIVE CORRIDOR DELAY BROADCAST STATE
  String? activeDelayNotice;
  int delayMinutesAdded = 0;

  void clearDelayNotice() {
    activeDelayNotice = null;
    delayMinutesAdded = 0;
    notifyListeners();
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
        userAddressName = "Megenagna Terminal (መገናኛ)";
        isGpsLocating = false;
        notifyListeners();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          userAddressName = "Megenagna Terminal (መገናኛ)";
          isGpsLocating = false;
          notifyListeners();
          return;
        }
      }

      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      userCurrentLocation = LatLng(position.latitude, position.longitude);
      userAddressName = "My Location (${position.latitude.toStringAsFixed(3)}, ${position.longitude.toStringAsFixed(3)})";
      isGpsLocating = false;
      notifyListeners();
    } catch (e) {
      userAddressName = "Megenagna Terminal (መገናኛ)";
      isGpsLocating = false;
      notifyListeners();
    }
  }

  void _fetchInitialTelemetry() async {
    try {
      final res = await http.get(Uri.parse("$serverUrl/api/v1/buses/live"));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        if (data.isNotEmpty) {
          _updateFromData(data[0]);
        }
      }
    } catch (_) {
      connectionStatus = "Simulated Radar Active";
      notifyListeners();
    }
  }

  void _initSocket() {
    _socket = IO.io(serverUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': true,
    });

    _socket?.on('telemetry_update', (data) {
      _updateFromData(data);
    });

    // LISTEN FOR LIVE CORRIDOR DELAYS FROM DISPATCHER!
    _socket?.on('route_delay_broadcast', (data) {
      final line = data['line'];
      final mins = data['delayMinutes'];
      final cause = data['cause'];
      delayMinutesAdded = mins;
      activeDelayNotice = "⚠️ $line DELAY: +$mins MINS\n$cause";
      status = "Traffic Delayed (+${mins}m)";
      notifyListeners();
    });

    _socket?.on('route_delay_cleared', (_) {
      clearDelayNotice();
      status = "On Time";
      notifyListeners();
    });

    _socket?.onConnect((_) {
      connectionStatus = "WebSocket Active (0ms)";
      notifyListeners();
    });

    _socket?.onDisconnect((_) {
      connectionStatus = "Reconnecting...";
      notifyListeners();
    });
  }

  void _updateFromData(dynamic data) {
    busLocation = LatLng(
      (data['currentLocation']['lat'] as num).toDouble(),
      (data['currentLocation']['lng'] as num).toDouble(),
    );
    // Include any active delay minutes into the arrival countdown
    etaMinutes = (data['etaMinutes'] as num).toInt() + delayMinutesAdded;
    distanceKm = (data['distanceKm'] as num).toDouble();
    speedKmh = (data['speedKmh'] as num).toDouble();
    status = activeDelayNotice != null ? "Traffic Delayed (+${delayMinutesAdded}m)" : (data['status'] ?? "On Time");
    nextStop = data['nextStop'] ?? "Stadium Station";
    notifyListeners();
  }
}
