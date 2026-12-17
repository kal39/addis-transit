import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transit_state.dart';

class SearchScreen extends StatefulWidget {
  final VoidCallback? onBackToHome;
  final VoidCallback? onSelectBus;

  const SearchScreen({super.key, this.onBackToHome, this.onSelectBus});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String selectedDestination = "Mexico Square (ሜክሲኮ)";
  String activeFilter = "All";

  final List<Map<String, String>> popularDestinations = [
    {"name": "Mexico Square (ሜክሲኮ)", "short": "Mexico", "icon": "🏁"},
    {"name": "Piassa Churchill (ፒያሳ)", "short": "Piassa", "icon": "🏛️"},
    {"name": "Bole Medhanealem (ቦሌ)", "short": "Bole", "icon": "✈️"},
    {"name": "Tor Hailoch (ጦር ኃይሎች)", "short": "Tor Hailoch", "icon": "🏥"},
    {"name": "Stadium Station (ስታዲየም)", "short": "Stadium", "icon": "🏟️"},
    {"name": "Ayat Terminal (አያት)", "short": "Ayat", "icon": "🚆"},
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TransitState>();
    final isAm = state.isAmharic;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F223A),
        elevation: 0,
        leading: widget.onBackToHome != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: widget.onBackToHome,
              )
            : null,
        title: Text(
          isAm ? "የጉዞ መስመሮች" : "Transit Routes",
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => state.toggleLanguage(),
            icon: const Icon(Icons.language, color: Colors.cyanAccent, size: 16),
            label: Text(
              isAm ? "EN" : "አማ",
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. SIMPLE UNIFIED ROUTE STRIP
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              color: const Color(0xFF0F223A),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.alt_route, color: Color(0xFF0284C7), size: 26),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(isAm ? "መነሻ፡ " : "FROM: ", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                              Expanded(
                                child: Text(
                                  state.userAddressName.split('(')[0],
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F223A)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Text(isAm ? "መዳረሻ፡ " : "TO: ", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.teal)),
                              Expanded(
                                child: Text(
                                  selectedDestination.split('(')[0],
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFF0284C7)),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.my_location, color: Colors.teal, size: 20),
                      onPressed: () => state.requestAndTrackUserLocation(),
                    ),
                  ],
                ),
              ),
            ),

            // 2. ONE-TAP DESTINATION CHIPS
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                isAm ? "ወዴት መጓዝ ይፈልጋሉ? (ይምረጡ)" : "Where are you heading? (Tap to pick)",
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F223A)),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: popularDestinations.map((dest) {
                  final isSelected = selectedDestination == dest["name"];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text("${dest['icon']} ${dest['short']}"),
                      selected: isSelected,
                      selectedColor: const Color(0xFF0F223A),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : const Color(0xFF0F223A),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      onSelected: (val) {
                        setState(() => selectedDestination = dest["name"]!);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),

            // 3. VEHICLE TYPE FILTER (All / Anbessa / Sheger / LRT)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
              child: Row(
                children: [
                  _buildPillTab("All", isAm ? "ሁሉም" : "All"),
                  _buildPillTab("Anbessa", isAm ? "አንበሳ" : "Anbessa"),
                  _buildPillTab("Sheger", isAm ? "ሸገር" : "Sheger"),
                  _buildPillTab("LRT", isAm ? "ቀላል ባቡር" : "Light Rail"),
                ],
              ),
            ),

            // 4. CLEAN RANKED BUS RESULTS
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isAm ? "ቀጣይ የሚመጡ አውቶቡሶች (በአነስተኛ ደቂቃ)" : "Incoming Buses (Sorted by Quickest)",
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const Text("● Live GPS", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.green)),
                ],
              ),
            ),

            // CARD 1: FASTEST (LINE 4 ANBESSA)
            if (activeFilter == "All" || activeFilter == "Anbessa")
              _buildCleanBusCard(
                isFastest: true,
                badge: "Line 4 Anbessa",
                badgeColor: const Color(0xFFD97706),
                badgeBg: const Color(0xFFFEF3C7),
                busId: "ANB-1042",
                eta: "${state.etaMinutes} MINS",
                fare: "5.00 ETB",
                info: "Gate 2 • ${state.speedKmh.toStringAsFixed(1)} km/h • 62% Crowd",
                destination: selectedDestination.split('(')[0],
                onTap: widget.onSelectBus,
                isAm: isAm,
              ),

            // CARD 2: LINE 12 SHEGER
            if (activeFilter == "All" || activeFilter == "Sheger")
              _buildCleanBusCard(
                isFastest: false,
                badge: "Line 12 Sheger",
                badgeColor: const Color(0xFF0284C7),
                badgeBg: const Color(0xFFE0F2FE),
                busId: "SHG-502",
                eta: "${state.etaMinutes + 5} MINS",
                fare: "7.50 ETB",
                info: "Express Lane • 28.0 km/h • Low Crowd",
                destination: selectedDestination.split('(')[0],
                onTap: widget.onSelectBus,
                isAm: isAm,
              ),

            // CARD 3: LRT EAST-WEST
            if (activeFilter == "All" || activeFilter == "LRT")
              _buildCleanBusCard(
                isFastest: false,
                badge: "LRT Light Rail",
                badgeColor: Colors.white,
                badgeBg: const Color(0xFF0F223A),
                busId: "LRT-EastWest",
                eta: "${state.etaMinutes + 9} MINS",
                fare: "10.00 ETB",
                info: "Platform 1 • 35 km/h • High Capacity",
                destination: selectedDestination.split('(')[0],
                onTap: widget.onSelectBus,
                isAm: isAm,
              ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildPillTab(String key, String label) {
    final isSelected = activeFilter == key;
    return InkWell(
      onTap: () => setState(() => activeFilter = key),
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0284C7) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isSelected ? const Color(0xFF0284C7) : Colors.grey.shade300),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _buildCleanBusCard({
    required bool isFastest,
    required String badge,
    required Color badgeColor,
    required Color badgeBg,
    required String busId,
    required String eta,
    required String fare,
    required String info,
    required String destination,
    required VoidCallback? onTap,
    required bool isAm,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isFastest ? Border.all(color: const Color(0xFF0284C7), width: 1.8) : Border.all(color: Colors.grey.shade200),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(6)),
                        child: Text(badge, style: TextStyle(color: badgeColor, fontWeight: FontWeight.bold, fontSize: 11)),
                      ),
                      if (isFastest) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(4)),
                          child: Text(isAm ? "⚡ ፈጣን" : "⚡ FASTEST", style: const TextStyle(color: Color(0xFF15803D), fontSize: 9, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    eta,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF0284C7)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("➔ $destination", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F223A))),
                      const SizedBox(height: 2),
                      Text(info, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                  Text(fare, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F223A))),
                ],
              ),
              const Divider(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isAm ? "በቀጥታ በካርታው ለመከታተል ይጫኑ" : "TAP TO TRACK ON LIVE MAP",
                    style: const TextStyle(fontSize: 10, color: Color(0xFF0284C7), fontWeight: FontWeight.bold, letterSpacing: 0.5),
                  ),
                  const Icon(Icons.arrow_forward_ios, size: 11, color: Color(0xFF0284C7)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
