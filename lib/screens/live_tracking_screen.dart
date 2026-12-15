import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../models/transit_state.dart';

class LiveTrackingScreen extends StatefulWidget {
  const LiveTrackingScreen({super.key});

  @override
  State<LiveTrackingScreen> createState() => _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends State<LiveTrackingScreen> {
  final MapController _mapController = MapController();
  bool _showTrafficLayer = false;

  // Real corridor coordinates along Addis Ababa (Megenagna -> Mexico)
  final List<LatLng> _corridorPoints = const [
    LatLng(9.0197, 38.7989), // Megenagna Terminal
    LatLng(9.0175, 38.7905),
    LatLng(9.0155, 38.7820), // Haya Hulet
    LatLng(9.0130, 38.7710), // Bambis / Urael
    LatLng(9.0105, 38.7578), // Stadium
    LatLng(9.0108, 38.7444), // Mexico Square Terminal
  ];

  @override
  Widget build(BuildContext context) {
    // Access global live telemetry & locale from TransitState
    final state = context.watch<TransitState>();
    final isAm = state.isAmharic;

    return Scaffold(
      body: Stack(
        children: [
          // 1. OPENSTREETMAP REAL-TIME VECTOR TILES
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: state.busLocation,
              initialZoom: 14.0,
              maxZoom: 18.0,
              minZoom: 11.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'et.edu.aau.addistransit',
              ),

              // Bus Corridor Path (Changes color on traffic layer toggle)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: _corridorPoints,
                    strokeWidth: 5.5,
                    color: _showTrafficLayer ? Colors.orangeAccent : const Color(0xFF0284C7),
                  ),
                ],
              ),

              // Stations and Dynamic Moving Bus Marker
              MarkerLayer(
                markers: [
                  _buildStopMarker(const LatLng(9.0197, 38.7989), isAm ? "1. መገናኛ" : "1. Megenagna", isOrigin: true),
                  _buildStopMarker(const LatLng(9.0155, 38.7820), isAm ? "2. 22 ማዞሪያ" : "2. Haya Hulet"),
                  _buildStopMarker(const LatLng(9.0105, 38.7578), isAm ? "3. ስታዲየም" : "3. Stadium"),
                  _buildStopMarker(const LatLng(9.0108, 38.7444), isAm ? "🏁 ሜክሲኮ ተርሚናል" : "🏁 Mexico Sq.", isTerminal: true),

                  // LIVE TELEMETRY BUS MARKER
                  Marker(
                    point: state.busLocation,
                    width: 140,
                    height: 50,
                    child: _buildBusPin(),
                  ),
                ],
              ),
            ],
          ),

          // 2. TOP HEADER (WITH WORKING LANGUAGE TOGGLE)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 44, 16, 14),
              color: const Color(0xFF0F223A),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isAm ? "መስመር 4፡ የቀጥታ ሳተላይት ራዳር" : "Line 4 Live Radar",
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(
                        isAm ? "መገናኛ ➔ ሜክሲኮ የትራንስፖርት ኮሪደር" : "Addis Smart Corridor • Real-Time Stream",
                        style: const TextStyle(color: Colors.white60, fontSize: 10),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      // FUNCTIONAL LANGUAGE TOGGLE BUTTON
                      InkWell(
                        onTap: () => state.toggleLanguage(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.cyanAccent.withOpacity(0.5)),
                          ),
                          child: Text(
                            isAm ? "EN" : "አማ",
                            style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Real Telemetry Status Pill
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF072C2C),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.circle, color: Color(0xFF10B981), size: 6),
                            const SizedBox(width: 4),
                            Text(
                              state.connectionStatus,
                              style: const TextStyle(color: Color(0xFF34D399), fontSize: 9, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // 3. WORKING MAP CONTROL BUTTONS
          Positioned(
            right: 16,
            top: 120,
            child: Column(
              children: [
                // Toggle Congestion View
                _buildMapControlBtn(
                  Icons.traffic,
                  _showTrafficLayer ? Colors.orange : const Color(0xFF0F223A),
                  () {
                    setState(() => _showTrafficLayer = !_showTrafficLayer);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(_showTrafficLayer
                            ? (isAm ? "የትራፊክ መጨናነቅ ሽፋን በርቷል" : "Traffic congestion overlay enabled")
                            : (isAm ? "መደበኛ የኮሪደር እይታ" : "Standard corridor view")),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                // Re-center Camera on Bus
                _buildMapControlBtn(Icons.my_location, const Color(0xFF0F223A), () {
                  _mapController.move(state.busLocation, 15.0);
                }),
                const SizedBox(height: 8),
                // Zoom In
                _buildMapControlBtn(Icons.add, const Color(0xFF0F223A), () {
                  _mapController.move(_mapController.camera.center, _mapController.camera.zoom + 1);
                }),
                const SizedBox(height: 4),
                // Zoom Out
                _buildMapControlBtn(Icons.remove, const Color(0xFF0F223A), () {
                  _mapController.move(_mapController.camera.center, _mapController.camera.zoom - 1);
                }),
              ],
            ),
          ),

          // 4. FLOATING TELEMETRY SHEET
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(28), topRight: Radius.circular(28)),
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 20, offset: Offset(0, -6))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 38, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: const Color(0xFFFED7AA), borderRadius: BorderRadius.circular(14)),
                        child: const Icon(Icons.directions_bus, color: Color(0xFF9A3412), size: 26),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isAm ? "አንበሳ አውቶቡስ #1042" : "Anbessa City Bus #1042",
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F223A)),
                            ),
                            Text(
                              isAm ? "የቲኬት ዋጋ፡ 5.00 ብር • ቴሌብር" : "Standard Fare: 5.00 ETB • Telebirr Ready",
                              style: const TextStyle(color: Colors.grey, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: const Color(0xFFCCFBF1), borderRadius: BorderRadius.circular(12)),
                        child: Text(
                          state.status,
                          style: const TextStyle(color: Color(0xFF0F766E), fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // DYNAMIC REAL METRICS
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildMetricCol("${state.etaMinutes} MINS", isAm ? "የመድረሻ ጊዜ" : "ARRIVING IN", const Color(0xFF0284C7)),
                        Container(width: 1, height: 32, color: Colors.grey.shade300),
                        _buildMetricCol("${state.distanceKm} KM", isAm ? "ርቀት" : "DISTANCE", const Color(0xFF0F223A)),
                        Container(width: 1, height: 32, color: Colors.grey.shade300),
                        _buildMetricCol("${state.speedKmh.toStringAsFixed(1)} km/h", isAm ? "ፍጥነት" : "SPEED", const Color(0xFF0F223A)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      const Icon(Icons.near_me, color: Color(0xFF0284C7), size: 16),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          "${isAm ? 'ቀጣይ ፌርማታ' : 'Approaching'}: ${state.nextStop}",
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0F223A)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // FUNCTIONAL ACTION BUTTONS
                  Row(
                    children: [
                      // Button 1: Opens interactive Next Stops Timeline
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0F223A),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: () => _showStopsTimeline(context, isAm),
                            icon: const Icon(Icons.route, color: Color(0xFF38BDF8), size: 18),
                            label: Text(
                              isAm ? "የፌርማታዎች ዝርዝር" : "Track Next Stops",
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Button 2: Deducts real fare from wallet
                      SizedBox(
                        height: 46,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0284C7),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () => _executePayment(context, state, isAm),
                          icon: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 18),
                          label: Text(
                            isAm ? "ክፈል (5 ብር)" : "Pay (5 ETB)",
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Next Stops Timeline Modal
  void _showStopsTimeline(BuildContext context, bool isAm) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isAm ? "የመስመር 4 ፌርማታዎች ዝርዝር" : "Line 4 Corridor Stations",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F223A)),
            ),
            const Divider(),
            _buildTimelineItem("Megenagna Terminal", isAm ? "ተጠናቋል" : "Departed", true),
            _buildTimelineItem("Haya Hulet Station", isAm ? "ተጠናቋል" : "Departed", true),
            _buildTimelineItem("Bambis / Urael Station", isAm ? "አሁን እዚህ ደርሷል" : "Approaching Now", false, isCurrent: true),
            _buildTimelineItem("Stadium Station Gate 3", isAm ? "ቀጣይ ፌርማታ" : "Next Stop", false),
            _buildTimelineItem("Mexico Square Terminal", isAm ? "መዳረሻ" : "Final Destination", false),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem(String stopName, String sub, bool passed, {bool isCurrent = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            passed ? Icons.check_circle : (isCurrent ? Icons.directions_bus : Icons.radio_button_unchecked),
            size: 18,
            color: passed ? Colors.green : (isCurrent ? Colors.orange : Colors.grey),
          ),
          const SizedBox(width: 10),
          Text(
            stopName,
            style: TextStyle(
              fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
              color: isCurrent ? Colors.blue.shade900 : Colors.black87,
            ),
          ),
          const Spacer(),
          Text(sub, style: TextStyle(fontSize: 10, color: isCurrent ? Colors.orange : Colors.grey)),
        ],
      ),
    );
  }

  // Real Wallet Deduction Dialog
  void _executePayment(BuildContext context, TransitState state, bool isAm) {
    final success = state.deductFare(5.00);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(success ? (isAm ? "ክፍያው ተሳክቷል!" : "Payment Successful!") : (isAm ? "በቂ ሂሳብ የለም!" : "Insufficient Balance!")),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(success ? Icons.check_circle_outline : Icons.error_outline, size: 50, color: success ? Colors.teal : Colors.red),
            const SizedBox(height: 10),
            Text(
              success
                  ? "${isAm ? '5.00 ብር ከዋሌትዎ ተቀንሷል። ቀሪ ሂሳብ' : '5.00 ETB deducted. Remaining Balance'}: ${state.walletBalance.toStringAsFixed(2)} ETB"
                  : (isAm ? "እባክዎ በቴሌብር ሂሳብዎን ይሙሉ" : "Please top up your wallet via Telebirr."),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(isAm ? "እሺ" : "OK")),
        ],
      ),
    );
  }

  Widget _buildMapControlBtn(IconData icon, Color color, VoidCallback onTap) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6)]),
      child: IconButton(icon: Icon(icon, color: color, size: 18), onPressed: onTap),
    );
  }

  Marker _buildStopMarker(LatLng point, String label, {bool isOrigin = false, bool isTerminal = false}) {
    return Marker(
      point: point,
      width: 90,
      height: 35,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
            decoration: BoxDecoration(
              color: isTerminal ? const Color(0xFF0F223A) : Colors.white,
              borderRadius: BorderRadius.circular(4),
              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.bold,
                color: isTerminal ? Colors.white : const Color(0xFF0F223A),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: isTerminal ? Colors.redAccent : const Color(0xFF0284C7),
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBusPin() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: const BoxDecoration(
            color: Color(0xFFD97706),
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Colors.black38, blurRadius: 6)],
          ),
          child: const Icon(Icons.directions_bus, color: Colors.white, size: 14),
        ),
        const SizedBox(width: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xFF0F223A),
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Text("ANB-1042", style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _buildMetricCol(String value, String label, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: color)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.grey)),
      ],
    );
  }
}