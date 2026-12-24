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

  final List<LatLng> _line4Points = const [
    LatLng(9.0197, 38.7989), // Megenagna Terminal
    LatLng(9.0175, 38.7905),
    LatLng(9.0155, 38.7820), // Haya Hulet
    LatLng(9.0130, 38.7710), // Bambis / Urael
    LatLng(9.0105, 38.7578), // Stadium
    LatLng(9.0108, 38.7444), // Mexico Square Terminal
  ];

  final List<LatLng> _line4BPoints = const [
    LatLng(9.0197, 38.7989), // Megenagna Terminal
    LatLng(9.0180, 38.7860),
    LatLng(9.0160, 38.7780), // Urael
    LatLng(9.0142, 38.7700), // Kazanchis
    LatLng(9.0115, 38.7610), // Estifanos
    LatLng(9.0108, 38.7444), // Mexico Square Terminal
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TransitState>();
    final isAm = state.isAmharic;
    final isBus1Selected = state.selectedBusId == 'ANB-1042';

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: isBus1Selected ? state.bus1Location : state.bus2Location,
              initialZoom: 13.8,
              maxZoom: 18.0,
              minZoom: 11.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'et.edu.aau.addistransit',
              ),

              // Renders Line 4 (Blue) and Line 4B (Gold) without const error
              PolylineLayer(
                polylines: [
                  Polyline(points: _line4Points, strokeWidth: 5.5, color: const Color(0xFF0284C7)),
                  Polyline(points: _line4BPoints, strokeWidth: 4.5, color: const Color(0xFFD97706), pattern: StrokePattern.dashed(segments: const [8, 6])),
                ],
              ),

              MarkerLayer(
                markers: [
                  _buildStopMarker(const LatLng(9.0197, 38.7989), "Megenagna", isOrigin: true),
                  _buildStopMarker(const LatLng(9.0155, 38.7820), "Haya Hulet"),
                  _buildStopMarker(const LatLng(9.0160, 38.7780), "Urael"),
                  _buildStopMarker(const LatLng(9.0105, 38.7578), "Stadium"),
                  _buildStopMarker(const LatLng(9.0108, 38.7444), "Mexico Sq.", isTerminal: true),

                  Marker(
                    point: state.bus1Location,
                    width: 130,
                    height: 50,
                    child: _buildBusPin("ANB-1042 (Line 4)", const Color(0xFF0284C7)),
                  ),

                  Marker(
                    point: state.bus2Location,
                    width: 130,
                    height: 50,
                    child: _buildBusPin("ANB-1088 (Line 4B)", const Color(0xFFD97706)),
                  ),

                  if (state.userCurrentLocation != null)
                    Marker(
                      point: state.userCurrentLocation!,
                      width: 60,
                      height: 50,
                      child: Column(
                        children: [
                          Container(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1), decoration: BoxDecoration(color: Colors.blueAccent, borderRadius: BorderRadius.circular(4)), child: Text(isAm ? "እርስዎ" : "You", style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold))),
                          const SizedBox(height: 2),
                          Container(width: 14, height: 14, decoration: BoxDecoration(color: Colors.blueAccent, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2), boxShadow: const [BoxShadow(color: Colors.blue, blurRadius: 8)])),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),

          // TOP HEADER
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
                      Text(isAm ? "አንበሳ ኮሪደር ካርታ" : "Anbessa Corridor Radar", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(isAm ? "መገናኛ ➔ ሜክሲኮ (መስመር 4 እና 4B)" : "Megenagna ➔ Mexico (Line 4 & 4B)", style: const TextStyle(color: Colors.white60, fontSize: 10)),
                    ],
                  ),
                  InkWell(
                    onTap: () => state.toggleLanguage(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                      child: Text(isAm ? "EN" : "አማ", style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 12)),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // MAP CONTROLS
          Positioned(
            right: 16,
            top: 110,
            child: Column(
              children: [
                _buildMapBtn(Icons.directions_bus, const Color(0xFF0284C7), () {
                  state.selectBus("ANB-1042");
                  _mapController.move(state.bus1Location, 15.0);
                }),
                const SizedBox(height: 8),
                _buildMapBtn(Icons.directions_bus_outlined, const Color(0xFFD97706), () {
                  state.selectBus("ANB-1088");
                  _mapController.move(state.bus2Location, 15.0);
                }),
                const SizedBox(height: 8),
                _buildMapBtn(Icons.my_location, Colors.blueAccent, () {
                  if (state.userCurrentLocation != null) {
                    _mapController.move(state.userCurrentLocation!, 15.0);
                  } else {
                    state.requestAndTrackUserLocation();
                  }
                }),
                const SizedBox(height: 8),
                _buildMapBtn(Icons.add, const Color(0xFF0F223A), () => _mapController.move(_mapController.camera.center, _mapController.camera.zoom + 1)),
                const SizedBox(height: 4),
                _buildMapBtn(Icons.remove, const Color(0xFF0F223A), () => _mapController.move(_mapController.camera.center, _mapController.camera.zoom - 1)),
              ],
            ),
          ),

          // FLOATING TELEMETRY SHEET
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
                              isBus1Selected ? "Anbessa Line 4 (ANB-1042)" : "Anbessa Line 4B (ANB-1088)",
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F223A)),
                            ),
                            Text(isBus1Selected ? "Express via Haya Hulet" : "Local via Kazanchis", style: const TextStyle(color: Colors.grey, fontSize: 11)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: const Color(0xFFCCFBF1), borderRadius: BorderRadius.circular(12)),
                        child: Text(
                          isBus1Selected ? state.bus1Status : state.bus2Status,
                          style: const TextStyle(color: Color(0xFF0F766E), fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                    decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildMetricCol(
                          "${isBus1Selected ? state.bus1Eta : state.bus2Eta} MINS",
                          isAm ? "የመድረሻ ጊዜ" : "ARRIVING IN",
                          isBus1Selected ? const Color(0xFF0284C7) : const Color(0xFFD97706),
                        ),
                        Container(width: 1, height: 32, color: Colors.grey.shade300),
                        _buildMetricCol(isBus1Selected ? "1.8 KM" : "2.4 KM", isAm ? "ርቀት" : "DISTANCE", const Color(0xFF0F223A)),
                        Container(width: 1, height: 32, color: Colors.grey.shade300),
                        _buildMetricCol("${(isBus1Selected ? state.bus1Speed : state.bus2Speed).toStringAsFixed(1)} km/h", isAm ? "ፍጥነት" : "SPEED", const Color(0xFF0F223A)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0284C7),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () => _executePayment(context, state, isAm),
                      icon: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 20),
                      label: Text(
                        isAm ? "በቴሌብር ይክፈሉ (5.00 ብር)" : "Pay with Telebirr (5.00 ETB)",
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _executePayment(BuildContext context, TransitState state, bool isAm) async {
    final success = await state.deductFare(5.00);
    if (!mounted) return;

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
                  ? "${isAm ? '5.00 ብር ተቀንሷል። ቀሪ ሂሳብ' : '5.00 ETB deducted. Remaining Balance'}: ${state.walletBalance.toStringAsFixed(2)} ETB"
                  : (isAm ? "እባክዎ ሂሳብዎን ይሙሉ" : "Please top up your Telebirr wallet."),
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

  Widget _buildMapBtn(IconData icon, Color color, VoidCallback onTap) {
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
            decoration: BoxDecoration(color: isTerminal ? const Color(0xFF0F223A) : Colors.white, borderRadius: BorderRadius.circular(4), boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)]),
            child: Text(label, style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: isTerminal ? Colors.white : const Color(0xFF0F223A))),
          ),
          const SizedBox(height: 2),
          Container(width: 8, height: 8, decoration: BoxDecoration(color: isTerminal ? Colors.redAccent : const Color(0xFF0284C7), shape: BoxShape.circle)),
        ],
      ),
    );
  }

  Widget _buildBusPin(String title, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.white, width: 1.5), boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 6)]),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.directions_bus, color: Colors.white, size: 12),
          const SizedBox(width: 4),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold)),
        ],
      ),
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
