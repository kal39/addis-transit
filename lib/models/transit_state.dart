import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:socket_io_client/socket_io_client.dart' as IO;

class TransitState extends ChangeNotifier {
  // Locale State: true = Amharic, false = English
  bool isAmharic = false;

  void toggleLanguage() {
    isAmharic = !isAmharic;
    notifyListeners();
  }

  // Wallet State
  double walletBalance = 184.50;

  bool deductFare(double fare) {
    if (walletBalance >= fare) {
      walletBalance -= fare;
      notifyListeners();
      return true;
    }
    return false;
  }

  // Real-Time Bus Telemetry
  LatLng busLocation = const LatLng(9.0190, 38.7950);
  int etaMinutes = 4;
  double distanceKm = 1.8;
  double speedKmh = 24.5;
  String status = "On Time";
  String nextStop = "Stadium Station";
  String connectionStatus = "Live GPS Stream";

  IO.Socket? _socket;
  final String serverUrl = "http://localhost:5000";

  TransitState() {
    _initSocket();
    _fetchInitialTelemetry();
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
    etaMinutes = (data['etaMinutes'] as num).toInt();
    distanceKm = (data['distanceKm'] as num).toDouble();
    speedKmh = (data['speedKmh'] as num).toDouble();
    status = data['status'] ?? "On Time";
    nextStop = data['nextStop'] ?? "Stadium Station";
    notifyListeners();
  }
}