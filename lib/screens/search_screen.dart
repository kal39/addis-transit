import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../models/transit_state.dart';

class PlaceItem {
  final String name;
  final String amharic;
  final String category;
  final LatLng coords;

  const PlaceItem({
    required this.name,
    required this.amharic,
    required this.category,
    required this.coords,
  });
}

class SearchScreen extends StatelessWidget {
  final VoidCallback? onBackToHome;
  final VoidCallback? onSelectBus;

  const SearchScreen({super.key, this.onBackToHome, this.onSelectBus});

  void _openPlaceSearchSheet(BuildContext context, TransitState state, bool isAm) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _FastPlaceSearchModal(state: state, isAm: isAm),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TransitState>();
    final isAm = state.isAmharic;

    // Check which line passes through the user's boarding stop
    final bool servesLine4 = state.doesLinePassThroughStop("ANB-1042", state.nearestGpsStopName);
    final bool servesLine4B = state.doesLinePassThroughStop("ANB-1088", state.nearestGpsStopName);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F223A),
        elevation: 0,
        leading: onBackToHome != null
            ? IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: onBackToHome)
            : null,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(isAm ? "የአንበሳ አውቶቡስ መስመሮች" : "Anbessa Route Navigator", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            Text(isAm ? "መገናኛ ➔ ሜክሲኮ ፓይለት ኮሪደር" : "Megenagna ➔ Mexico Pilot Corridor", style: const TextStyle(color: Colors.white60, fontSize: 10)),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () => state.toggleLanguage(),
            icon: const Icon(Icons.language, color: Colors.cyanAccent, size: 16),
            label: Text(isAm ? "EN" : "አማ", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. PROMINENT REAL GPS LOCATION CARD
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
              color: const Color(0xFF0F223A),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFF86EFAC)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.gps_fixed, color: Color(0xFF15803D), size: 14),
                              const SizedBox(width: 6),
                              Text(
                                isAm ? "ትክክለኛ GPS (እርግጠኝነት፡ ±${state.gpsAccuracyMeters}m)" : "REAL-TIME GPS LOCKED (±${state.gpsAccuracyMeters}m)",
                                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF15803D)),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () => state.requestAndTrackUserLocation(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(color: const Color(0xFFE0F2FE), borderRadius: BorderRadius.circular(8)),
                            child: Row(
                              children: [
                                if (state.isGpsLocating)
                                  const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF0284C7)))
                                else
                                  const Icon(Icons.refresh, color: Color(0xFF0284C7), size: 14),
                                const SizedBox(width: 4),
                                Text(isAm ? "አድስ" : "Re-scan", style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0284C7))),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Text(
                      state.realStreetName,
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: Color(0xFF0F223A)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${state.realSubcityName} • ${state.exactCoordinatesText}",
                      style: const TextStyle(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.w500),
                    ),

                    const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(height: 1)),

                    // PICK OR SEARCH ANOTHER PLACE (30+ Addis Landmarks)
                    SizedBox(
                      width: double.infinity,
                      height: 42,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFF0284C7), width: 1.5),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => _openPlaceSearchSheet(context, state, isAm),
                        icon: const Icon(Icons.search, color: Color(0xFF0284C7), size: 18),
                        label: Text(
                          isAm ? "ሌላ ፌርማታ ወይም ቦታ ይምረጡ (30+)" : "Pick or Search Another Stop (30+ Places)",
                          style: const TextStyle(color: Color(0xFF0284C7), fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                    ),

                    const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(height: 1)),

                    // FIXED CORRIDOR DESTINATION
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.redAccent, size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(isAm ? "የኮሪደሩ መድረሻ" : "PILOT CORRIDOR DESTINATION", style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.grey)),
                              const Text("Mexico Square Terminal (ሜክሲኮ ተርሚናል)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F223A))),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // 2. SMART PROXIMITY ADVISORY CARD
            Container(
              margin: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFF86EFAC), width: 1.8),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(8)),
                        child: const Icon(Icons.directions_walk, color: Color(0xFF15803D), size: 18),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(isAm ? "የተገኘ ቅርብ የመሳፈሪያ ፌርማታ" : "NEAREST ANBESSA BOARDING STOP", style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF15803D), letterSpacing: 0.5)),
                            Text(state.nearestGpsStopName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF0F223A))),
                          ],
                        ),
                      ),
                      Text(state.gpsWalkDistanceText, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
                    ],
                  ),
                ],
              ),
            ),

            // Delay Banner
            if (state.activeDelayNotice != null)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 6, 16, 4),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFD97706), width: 1.5)),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Color(0xFFB45309), size: 22),
                    const SizedBox(width: 8),
                    Expanded(child: Text(state.activeDelayNotice!, style: const TextStyle(color: Color(0xFF92400E), fontSize: 11, fontWeight: FontWeight.bold))),
                  ],
                ),
              ),

            // 3. ANBESSA CORRIDOR OPTIONS (TRANSIT DIVERGENCE APPLIED)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: Text(
                isAm ? "በዚህ ፌርማታ የሚያልፉ የአንበሳ መስመሮች" : "Anbessa Routes Passing Your Stop",
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F223A)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                servesLine4 && servesLine4B
                    ? (isAm ? "ሁለቱም መስመሮች በዚህ ፌርማታ ያገለግላሉ፤ ከመነሻው በኋላ ተለያይተው ይጓዛሉ።" : "Both lines serve this terminal and diverge along different avenues toward Mexico.")
                    : (isAm ? "በዚህ ፌርማታ በቀጥታ የሚያልፈው መስመር ተለይቷል።" : "Filtered strictly to lines directly calling at ${state.nearestGpsStopName.split('(')[0]}."),
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 10),

            // OPTION 1: LINE 4 (Shown if passing this stop)
            if (servesLine4)
              _buildAnbessaVisualCard(
                context: context,
                busId: "ANB-1042",
                lineTitle: "Line 4 Anbessa Express",
                amharicTitle: "መስመር 4 ኤክስፕረስ (በ 22 እና ባምቢስ)",
                divergenceNote: "Runs via 22 Mazoria ➔ Bambis ➔ Stadium ➔ Mexico",
                etaText: "${state.bus1Eta} MINS",
                speedText: "${state.bus1Speed.toStringAsFixed(1)} km/h",
                accentColor: const Color(0xFF0284C7),
                isFastest: !servesLine4B || state.bus1Eta <= state.bus2Eta,
                isAm: isAm,
                onTap: () {
                  state.selectBus("ANB-1042");
                  onSelectBus?.call();
                },
              ),

            // OPTION 2: LINE 4B (Shown if passing this stop)
            if (servesLine4B)
              _buildAnbessaVisualCard(
                context: context,
                busId: "ANB-1088",
                lineTitle: "Line 4B Anbessa Local",
                amharicTitle: "መስመር 4B ሎካል (በ ኡራኤል እና ካዛንቺስ)",
                divergenceNote: "Runs via Urael Church ➔ Kazanchis ➔ Estifanos ➔ Mexico",
                etaText: "${state.bus2Eta} MINS",
                speedText: "${state.bus2Speed.toStringAsFixed(1)} km/h",
                accentColor: const Color(0xFFD97706),
                isFastest: !servesLine4 || state.bus2Eta < state.bus1Eta,
                isAm: isAm,
                onTap: () {
                  state.selectBus("ANB-1088");
                  onSelectBus?.call();
                },
              ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildAnbessaVisualCard({
    required BuildContext context,
    required String busId,
    required String lineTitle,
    required String amharicTitle,
    required String divergenceNote,
    required String etaText,
    required String speedText,
    required Color accentColor,
    required bool isFastest,
    required bool isAm,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: isFastest ? Border.all(color: accentColor, width: 2) : Border.all(color: Colors.grey.shade300),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Column(
          children: [
            Container(
              height: 90,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                gradient: LinearGradient(
                  colors: [const Color(0xFF0F223A), accentColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -10,
                    bottom: -10,
                    child: Icon(Icons.directions_bus, size: 110, color: Colors.white.withOpacity(0.12)),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(color: const Color(0xFFD4A017), borderRadius: BorderRadius.circular(6)),
                              child: const Text("ANBESSA CITY BUS", style: TextStyle(color: Color(0xFF0F223A), fontWeight: FontWeight.bold, fontSize: 9)),
                            ),
                            const SizedBox(height: 6),
                            Text(isAm ? amharicTitle : lineTitle, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                          child: Column(
                            children: [
                              Text(etaText, style: TextStyle(color: accentColor, fontWeight: FontWeight.w900, fontSize: 16)),
                              const Text("ETA", style: TextStyle(color: Colors.grey, fontSize: 9, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.alt_route, color: Colors.teal, size: 14),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(divergenceNote, style: const TextStyle(color: Color(0xFF0F223A), fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("🚍 $busId • $speedText", style: const TextStyle(fontSize: 11, color: Colors.grey)),
                      const Text("Fare: 5.00 ETB", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0F223A))),
                    ],
                  ),
                  const Divider(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isAm ? "አውቶቡሱን በካርታ ለመከታተል ይጫኑ" : "TAP TO TRACK LIVE ON MAP",
                        style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.5),
                      ),
                      Icon(Icons.arrow_forward_ios, size: 12, color: accentColor),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FastPlaceSearchModal extends StatefulWidget {
  final TransitState state;
  final bool isAm;

  const _FastPlaceSearchModal({required this.state, required this.isAm});

  @override
  State<_FastPlaceSearchModal> createState() => _FastPlaceSearchModalState();
}

class _FastPlaceSearchModalState extends State<_FastPlaceSearchModal> {
  final TextEditingController _searchCtrl = TextEditingController();
  late List<PlaceItem> filteredList;

  final List<PlaceItem> allPlaces = const [
    PlaceItem(name: "AAU 5 Kilo Campus (Technology)", amharic: "አምስት ኪሎ ቴክኖሎጂ ግቢ", category: "University Campus", coords: LatLng(9.0440, 38.7615)),
    PlaceItem(name: "Arat Kilo (4 Kilo Monument)", amharic: "አራት ኪሎ መታሰቢያ", category: "Historical Landmark", coords: LatLng(9.0328, 38.7630)),
    PlaceItem(name: "AAU 6 Kilo (Main Campus)", amharic: "ስድስት ኪሎ ዩኒቨርሲቲ", category: "University Campus", coords: LatLng(9.0485, 38.7625)),
    PlaceItem(name: "Shola Gebeya (Market Hub)", amharic: "ሾላ ገበያ", category: "Market Hub", coords: LatLng(9.0225, 38.8020)),
    PlaceItem(name: "Megenagna Terminal (Gate 2)", amharic: "መገናኛ ተርሚናል", category: "Shared Terminal (Lines 4 & 4B)", coords: LatLng(9.0197, 38.7989)),
    PlaceItem(name: "Zefmesh Grand Mall", amharic: "ዘፍመሽ ግራንድ ሞል", category: "Shopping Mall", coords: LatLng(9.0202, 38.7995)),
    PlaceItem(name: "Haya Hulet (22 Mazoria)", amharic: "22 ማዞሪያ (ጎላጉል)", category: "Line 4 Direct Stop", coords: LatLng(9.0155, 38.7820)),
    PlaceItem(name: "Golagul Tower (22)", amharic: "ጎላጉል ታወር", category: "Commercial Building", coords: LatLng(9.0155, 38.7830)),
    PlaceItem(name: "Lem Hotel Area", amharic: "ሌም ሆቴል", category: "Line 4 Direct Stop", coords: LatLng(9.0172, 38.7920)),
    PlaceItem(name: "Bambis Supermarket", amharic: "ባምቢስ ሱፐርማርኬት", category: "Line 4 Direct Stop", coords: LatLng(9.0130, 38.7710)),
    PlaceItem(name: "St. Urael Church", amharic: "ቅዱስ ኡራኤል", category: "Line 4B Direct Stop", coords: LatLng(9.0162, 38.7775)),
    PlaceItem(name: "Kazanchis Commercial Hub", amharic: "ካዛንቺስ ንግድ ማዕከል", category: "Line 4B Direct Stop", coords: LatLng(9.0142, 38.7700)),
    PlaceItem(name: "UNECA (Africa Hall)", amharic: "የተመድ አፍሪካ ኢኮኖሚክ ኮሚሽን", category: "Line 4B Direct Stop", coords: LatLng(9.0145, 38.7670)),
    PlaceItem(name: "Addis Ababa Stadium", amharic: "አዲስ አበባ ስታዲየም", category: "Shared Station (Lines 4 & 4B)", coords: LatLng(9.0105, 38.7578)),
    PlaceItem(name: "Mexico Square Terminal", amharic: "ሜክሲኮ ተርሚናል", category: "Shared Terminal (Lines 4 & 4B)", coords: LatLng(9.0108, 38.7444)),
  ];

  @override
  void initState() {
    super.initState();
    filteredList = allPlaces;
  }

  void _filterPlaces(String query) {
    final q = query.toLowerCase().trim();
    if (q.isEmpty) {
      setState(() => filteredList = allPlaces);
      return;
    }

    setState(() {
      filteredList = allPlaces.where((p) {
        return p.name.toLowerCase().contains(q) || p.amharic.contains(q) || p.category.toLowerCase().contains(q);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.80,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 16),
          Text(widget.isAm ? "የመሳፈሪያ ቦታዎን ይምረጡ" : "Pick Your Boarding Stop", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F223A))),
          const SizedBox(height: 12),
          TextField(
            controller: _searchCtrl,
            autofocus: true,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFF1F5F9),
              hintText: widget.isAm ? "ምሳሌ፡ 22 ማዞሪያ፣ ኡራኤል፣ ካዛንቺስ..." : "Type stop (e.g. 22, Urael, Kazanchis...)",
              prefixIcon: const Icon(Icons.search, color: Color(0xFF0284C7)),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
            onChanged: _filterPlaces,
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.separated(
              itemCount: filteredList.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (ctx, i) {
                final place = filteredList[i];
                return ListTile(
                  dense: true,
                  leading: const Icon(Icons.location_on, color: Color(0xFF0284C7)),
                  title: Text(widget.isAm ? place.amharic : place.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  subtitle: Text(place.category, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  onTap: () {
                    widget.state.setLocationFromCustomCoords(place.coords, widget.isAm ? place.amharic : place.name, place.category);
                    Navigator.pop(ctx);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
