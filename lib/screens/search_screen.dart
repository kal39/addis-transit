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

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F223A),
        elevation: 0,
        leading: onBackToHome != null
            ? IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: onBackToHome)
            : null,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(isAm ? "የአንበሳ መስመር መፈለጊያ" : "Anbessa Route Navigator", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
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
            // DELAY BANNER
            if (state.activeDelayNotice != null)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFD97706), width: 1.5)),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Color(0xFFB45309), size: 24),
                    const SizedBox(width: 10),
                    Expanded(child: Text(state.activeDelayNotice!, style: const TextStyle(color: Color(0xFF92400E), fontSize: 11, fontWeight: FontWeight.bold))),
                  ],
                ),
              ),

            // 1. CLEAR LOCATION PROOF CARD
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
              color: const Color(0xFF0F223A),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)]),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(state.isGpsPermissionGranted ? Icons.gps_fixed : Icons.location_searching, color: state.isGpsPermissionGranted ? Colors.teal : Colors.orange, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              state.isGpsPermissionGranted
                                  ? (isAm ? "ትክክለኛ ሳተላይት መገኛ (GPS)" : "REAL-TIME GPS LOCKED")
                                  : (isAm ? "የተመረጠ መነሻ ቦታ" : "SELECTED STARTING POINT"),
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: state.isGpsPermissionGranted ? Colors.teal : Colors.orange),
                            ),
                          ],
                        ),
                        InkWell(
                          onTap: () => state.requestAndTrackUserLocation(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(color: Colors.teal.shade50, borderRadius: BorderRadius.circular(6)),
                            child: Row(
                              children: [
                                const Icon(Icons.refresh, color: Colors.teal, size: 12),
                                const SizedBox(width: 4),
                                Text(isAm ? "አድስ" : "Re-locate", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.teal)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    Text(
                      state.realStreetName,
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Color(0xFF0F223A)),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "${state.realSubcityName} • ${state.exactCoordinatesText}",
                      style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w500),
                    ),

                    const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(height: 1)),

                    // ACTION BUTTON: OPENS INSTANT SEARCH MODAL
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0284C7),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          elevation: 1,
                        ),
                        onPressed: () => _openPlaceSearchSheet(context, state, isAm),
                        icon: const Icon(Icons.search, color: Colors.white, size: 18),
                        label: Text(
                          isAm ? "የቦታ ወይም የህንፃ ስም ፈልግ (Search Place)" : "Search Any Landmark / Building",
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                    ),

                    const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(height: 1)),

                    // DESTINATION
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.redAccent, size: 20),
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
                            Text(isAm ? "የተገኘ ቅርብ የመሳፈሪያ ፌርማታ" : "NEAREST RECOMMENDED BOARDING STOP", style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF15803D), letterSpacing: 0.5)),
                            Text(state.nearestGpsStopName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF0F223A))),
                          ],
                        ),
                      ),
                      Text(state.gpsWalkDistanceText, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
                    ],
                  ),
                  const Divider(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.verified_user, color: Color(0xFF0284C7), size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(isAm ? "የአስተማማኝነት ምክረ-ሀሳብ" : "ROUTE RELIABILITY ADVISORY", style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF0284C7))),
                            const SizedBox(height: 2),
                            Text(state.reliabilityRecommendationTitle, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F223A))),
                            const SizedBox(height: 2),
                            Text(state.reliabilityRecommendationReason, style: const TextStyle(fontSize: 10, color: Colors.black54)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // 3. ANBESSA ROUTE OPTIONS
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Text(isAm ? "የአንበሳ አውቶቡስ አማራጮች" : "Anbessa Line Options (Live Comparison)", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F223A))),
            ),

            _buildRouteCard(
              lineName: "Line 4 Anbessa Express",
              routePath: "Megenagna ➔ 22 ➔ Bambis ➔ Stadium ➔ Mexico",
              busId: "ANB-1042",
              eta: "${state.bus1Eta} MINS",
              speed: "${state.bus1Speed.toStringAsFixed(1)} km/h",
              status: state.bus1Status,
              isBestReliability: state.isLine4Reliable,
              color: const Color(0xFF0284C7),
              onTap: () {
                state.selectBus("ANB-1042");
                onSelectBus?.call();
              },
              isAm: isAm,
            ),

            _buildRouteCard(
              lineName: "Line 4B Anbessa Local",
              routePath: "Megenagna ➔ Urael ➔ Kazanchis ➔ Estifanos ➔ Mexico",
              busId: "ANB-1088",
              eta: "${state.bus2Eta} MINS",
              speed: "${state.bus2Speed.toStringAsFixed(1)} km/h",
              status: state.bus2Status,
              isBestReliability: !state.isLine4Reliable,
              color: const Color(0xFFD97706),
              onTap: () {
                state.selectBus("ANB-1088");
                onSelectBus?.call();
              },
              isAm: isAm,
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildRouteCard({
    required String lineName,
    required String routePath,
    required String busId,
    required String eta,
    required String speed,
    required String status,
    required bool isBestReliability,
    required Color color,
    required VoidCallback onTap,
    required bool isAm,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: isBestReliability ? Border.all(color: const Color(0xFF0284C7), width: 2) : Border.all(color: Colors.grey.shade200),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(6)),
                        child: Text(lineName, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
                      ),
                      if (isBestReliability) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(4)),
                          child: Text(isAm ? "🛡️ አስተማማኝ" : "🛡️ MOST RELIABLE", style: const TextStyle(color: Color(0xFF15803D), fontSize: 9, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ],
                  ),
                  Text(eta, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: color)),
                ],
              ),
              const SizedBox(height: 8),
              Text(routePath, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F223A))),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("🚍 $busId • $speed • $status", style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  const Text("5.00 ETB", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F223A))),
                ],
              ),
              const Divider(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(isAm ? "በቀጥታ በካርታው ለመከታተል ይጫኑ" : "TAP TO TRACK LIVE ON MAP", style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                  Icon(Icons.arrow_forward_ios, size: 11, color: color),
                ],
              ),
            ],
          ),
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

  // Real Addis Ababa Landmark Database with 4 Kilo, 5 Kilo, and 6 Kilo!
  final List<PlaceItem> allPlaces = const [
    PlaceItem(name: "AAU 5 Kilo Campus (Technology)", amharic: "አምስት ኪሎ ቴክኖሎጂ ግቢ", category: "University Campus", coords: LatLng(9.0440, 38.7615)),
    PlaceItem(name: "Arat Kilo (4 Kilo Monument)", amharic: "አራት ኪሎ መታሰቢያ", category: "Historical Landmark", coords: LatLng(9.0328, 38.7630)),
    PlaceItem(name: "AAU 6 Kilo (Main Campus)", amharic: "ስድስት ኪሎ ዩኒቨርሲቲ", category: "University Campus", coords: LatLng(9.0485, 38.7625)),
    PlaceItem(name: "Golagul Tower (22)", amharic: "ጎላጉል ታወር (22)", category: "Commercial Building", coords: LatLng(9.0155, 38.7830)),
    PlaceItem(name: "Zefmesh Grand Mall", amharic: "ዘፍመሽ ግራንድ ሞል", category: "Shopping Mall", coords: LatLng(9.0202, 38.7995)),
    PlaceItem(name: "Century Mall (Gurd Shola)", amharic: "ሴንቸሪ ሞል", category: "Shopping Mall", coords: LatLng(9.0180, 38.8010)),
    PlaceItem(name: "Lem Hotel Area", amharic: "ሌም ሆቴል አካባቢ", category: "Commercial Hub", coords: LatLng(9.0172, 38.7920)),
    PlaceItem(name: "Axum Hotel", amharic: "አክሱም ሆቴል", category: "Hotel", coords: LatLng(9.0150, 38.7810)),
    PlaceItem(name: "Capital Hotel & Spa", amharic: "ካፒታል ሆቴል", category: "Hotel", coords: LatLng(9.0140, 38.7790)),
    PlaceItem(name: "St. Urael Church", amharic: "ቅዱስ ኡራኤል ቤተክርስቲያን", category: "Church / Landmark", coords: LatLng(9.0162, 38.7775)),
    PlaceItem(name: "Bambis Supermarket", amharic: "ባምቢስ ሱፐርማርኬት", category: "Store / Platform", coords: LatLng(9.0130, 38.7710)),
    PlaceItem(name: "Kazanchis Commercial Center", amharic: "ካዛንቺስ ንግድ ማዕከል", category: "Business Center", coords: LatLng(9.0142, 38.7700)),
    PlaceItem(name: "UNECA (Africa Hall)", amharic: "የተመድ አፍሪካ ኢኮኖሚክ ኮሚሽን", category: "International Office", coords: LatLng(9.0145, 38.7670)),
    PlaceItem(name: "Radisson Blu Hotel", amharic: "ራዲሰን ብሉ ሆቴል", category: "Hotel", coords: LatLng(9.0152, 38.7695)),
    PlaceItem(name: "Intercontinental Hotel", amharic: "ኢንተርኮንቲነንታል ሆቴል", category: "Hotel", coords: LatLng(9.0138, 38.7720)),
    PlaceItem(name: "Addis Ababa Stadium", amharic: "አዲስ አበባ ስታዲየም", category: "Sports Arena", coords: LatLng(9.0105, 38.7578)),
    PlaceItem(name: "Meskel Square Plaza", amharic: "መስቀል አደባባይ", category: "Public Plaza", coords: LatLng(9.0100, 38.7600)),
    PlaceItem(name: "Legehar Train Station", amharic: "ለገሀር ጣቢያ", category: "Historic Station", coords: LatLng(9.0110, 38.7525)),
    PlaceItem(name: "AAU School of Commerce", amharic: "ንግድ ስራ ኮሌጅ (ኮሜርስ)", category: "University Campus", coords: LatLng(9.0108, 38.7460)),
    PlaceItem(name: "Bole Medhanealem Church", amharic: "ቦሌ መድኃኔዓለም", category: "Landmark Hub", coords: LatLng(8.9950, 38.7870)),
    PlaceItem(name: "Black Lion Hospital (Tikur Anbessa)", amharic: "ጥቁር አንበሳ ሆስፒታል", category: "Hospital", coords: LatLng(9.0200, 38.7450)),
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
        return p.name.toLowerCase().contains(q) ||
               p.amharic.contains(q) ||
               p.category.toLowerCase().contains(q);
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
          Text(
            widget.isAm ? "የቦታ ወይም የህንፃ ስም ይምረጡ" : "Select Any Place in Addis Ababa",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F223A)),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _searchCtrl,
            autofocus: true,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F223A)),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFF1F5F9),
              hintText: widget.isAm ? "ቦታ ይተይቡ (ምሳሌ፡ 5 ኪሎ፣ 4 ኪሎ፣ ጎላጉል...)" : "Type to filter (e.g. 5 kilo, 4 kilo, golagul...)",
              prefixIcon: const Icon(Icons.search, color: Color(0xFF0284C7)),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchCtrl.clear();
                        _filterPlaces("");
                      },
                    )
                  : null,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
            onChanged: _filterPlaces,
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Text(
              widget.isAm ? "የሚገኙ ቦታዎች (${filteredList.length})" : "Matching Landmarks (${filteredList.length})",
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: filteredList.isEmpty
                ? Center(
                    child: Text(
                      widget.isAm ? "ምንም ቦታ አልተገኘም። ሌላ ቃል ይሞክሩ።" : "No places found. Try another landmark.",
                      style: const TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.separated(
                    itemCount: filteredList.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (ctx, i) {
                      final place = filteredList[i];
                      return ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: const Color(0xFFE0F2FE), borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.apartment, color: Color(0xFF0284C7), size: 20),
                        ),
                        title: Text(
                          widget.isAm ? place.amharic : place.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F223A)),
                        ),
                        subtitle: Text(
                          "${place.category} • ${widget.isAm ? place.name : place.amharic}",
                          style: const TextStyle(fontSize: 10, color: Colors.grey),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey),
                        onTap: () {
                          // Clean call to update state with landmark coordinates
                          widget.state.setLocationFromCustomCoords(
                            place.coords,
                            widget.isAm ? place.amharic : place.name,
                            place.category,
                          );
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
