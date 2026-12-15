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
  String selectedOrigin = "Megenagna Terminal (መገናኛ)";
  String selectedDestination = "Mexico Square (ሜክሲኮ)";
  String activeFilter = "All"; // "All", "Anbessa", "Sheger", "LRT"
  bool hasSearched = true;

  final List<String> commonHubs = [
    "Mexico Square (ሜክሲኮ)",
    "Piassa Churchill (ፒያሳ)",
    "Bole Medhanealem (ቦሌ)",
    "Tor Hailoch (ጦር ኃይሎች)",
    "Stadium (ስታዲየም)",
    "Ayat Terminal (አያት)",
    "Shiromeda (ሽሮ ሜዳ)",
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TransitState>();
    final isAm = state.isAmharic;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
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
          isAm ? "የጉዞ መስመር መፈለጊያ" : "Find Bus Routes",
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17),
        ),
        actions: [
          // WORKING GLOBAL LANGUAGE TOGGLE BUTTON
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
            // 1. CLEAR ROUTE INPUT CARD
            Container(
              padding: const EdgeInsets.all(16),
              color: const Color(0xFF0F223A),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Origin Field
                    Row(
                      children: [
                        const Icon(Icons.my_location, color: Colors.teal, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(isAm ? "የመነሻ ቦታ" : "STARTING POINT", style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.grey)),
                              Text(selectedOrigin, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F223A))),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Divider(height: 1),
                    ),
                    // Destination Field (Dropdown Picker)
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.redAccent, size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(isAm ? "የመድረሻ ቦታ ይምረጡ" : "DESTINATION", style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.grey)),
                              DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: selectedDestination,
                                  isExpanded: true,
                                  icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF0284C7)),
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F223A)),
                                  items: commonHubs.map((hub) {
                                    return DropdownMenuItem(value: hub, child: Text(hub));
                                  }).toList(),
                                  onChanged: (val) {
                                    if (val != null) setState(() => selectedDestination = val);
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Quick Destination Tap Pills
                    Text(isAm ? "ፈጣን መዳረሻዎች፡" : "Popular Destinations:", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildQuickPill("Mexico", "Mexico Square (ሜክሲኮ)"),
                          _buildQuickPill("Piassa", "Piassa Churchill (ፒያሳ)"),
                          _buildQuickPill("Bole", "Bole Medhanealem (ቦሌ)"),
                          _buildQuickPill("Tor Hailoch", "Tor Hailoch (ጦር ኃይሎች)"),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // CLEAR ACTION BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0284C7),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 2,
                        ),
                        onPressed: () {
                          setState(() => hasSearched = true);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(isAm ? "ወደ $selectedDestination የሚሄዱ አውቶቡሶች ተገኝተዋል" : "Found direct buses to $selectedDestination"),
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        },
                        icon: const Icon(Icons.directions_bus, color: Colors.white, size: 20),
                        label: Text(
                          isAm ? "አውቶቡሶችን ፈልግ • FIND BUSES" : "FIND DIRECT BUSES",
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 2. FILTER TABS (All / Anbessa / Sheger / LRT)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterTab("All", isAm ? "ሁሉም" : "All Buses"),
                    _buildFilterTab("Anbessa", isAm ? "አንበሳ" : "Anbessa"),
                    _buildFilterTab("Sheger", isAm ? "ሸገር" : "Sheger"),
                    _buildFilterTab("LRT", isAm ? "ቀላል ባቡር" : "Light Rail"),
                  ],
                ),
              ),
            ),

            // 3. SEARCH RESULTS HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isAm ? "የቀጥታ አውቶቡሶች (በመድረሻ ሰዓት ቅደም ተከተል)" : "Available Buses (Lowest ETA First)",
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F223A)),
                      ),
                      Text(
                        "${selectedOrigin.split(' ')[0]} ➔ ${selectedDestination.split(' ')[0]}",
                        style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: const Color(0xFFD1FAE5), borderRadius: BorderRadius.circular(6)),
                    child: Text(isAm ? "የቀጥታ GPS" : "Live GPS", style: TextStyle(color: Colors.green.shade800, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),

            // 4. CLEAR RESULT CARDS
            if (activeFilter == "All" || activeFilter == "Anbessa")
              _buildBusCard(
                isFastest: true,
                badgeText: "Line 4 Anbessa",
                badgeBg: const Color(0xFFFEF3C7),
                badgeColor: const Color(0xFF92400E),
                busId: "ANB-1042",
                eta: "${state.etaMinutes} MINS",
                speed: "${state.speedKmh.toStringAsFixed(1)} km/h",
                fare: "5.00 ETB",
                crowd: isAm ? "መካከለኛ ሰው (62%)" : "Medium Crowd (62%)",
                subtext: isAm ? "በቀጥታ በካርታው ለመከታተል ይጫኑ" : "Tap to track live on map",
                isAm: isAm,
              ),

            if (activeFilter == "All" || activeFilter == "Sheger")
              _buildBusCard(
                isFastest: false,
                badgeText: "Line 12 Sheger Express",
                badgeBg: const Color(0xFFBAE6FD),
                badgeColor: const Color(0xFF0369A1),
                busId: "SHG-502",
                eta: "${state.etaMinutes + 5} MINS",
                speed: "28.0 km/h",
                fare: "7.50 ETB",
                crowd: isAm ? "ዝቅተኛ ሰው (34%)" : "Low Crowd (34%)",
                subtext: isAm ? "በቀጥታ በካርታው ለመከታተል ይጫኑ" : "Tap to track live on map",
                isAm: isAm,
              ),

            if (activeFilter == "All" || activeFilter == "LRT")
              _buildBusCard(
                isFastest: false,
                badgeText: "LRT Light Rail",
                badgeBg: const Color(0xFF0F223A),
                badgeColor: Colors.white,
                busId: "LRT-EastWest",
                eta: "${state.etaMinutes + 8} MINS",
                speed: "35.0 km/h",
                fare: "10.00 ETB",
                crowd: isAm ? "ከፍተኛ አቅም" : "High Capacity Platform 1",
                subtext: isAm ? "በቀጥታ በካርታው ለመከታተል ይጫኑ" : "Tap to track live on map",
                isAm: isAm,
              ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickPill(String label, String fullHub) {
    final isSelected = selectedDestination == fullHub;
    return InkWell(
      onTap: () => setState(() => selectedDestination = fullHub),
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0284C7) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _buildFilterTab(String key, String label) {
    final isSelected = activeFilter == key;
    return InkWell(
      onTap: () => setState(() => activeFilter = key),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0F223A) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? const Color(0xFF0F223A) : Colors.grey.shade300),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _buildBusCard({
    required bool isFastest,
    required String badgeText,
    required Color badgeBg,
    required Color badgeColor,
    required String busId,
    required String eta,
    required String speed,
    required String fare,
    required String crowd,
    required String subtext,
    required bool isAm,
  }) {
    return InkWell(
      onTap: widget.onSelectBus,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: isFastest ? Border.all(color: const Color(0xFF0284C7), width: 1.5) : Border.all(color: Colors.grey.shade200),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))],
        ),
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
                      decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(6)),
                      child: Text(badgeText, style: TextStyle(color: badgeColor, fontWeight: FontWeight.bold, fontSize: 11)),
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
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0284C7)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(busId, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F223A))),
                    const SizedBox(height: 2),
                    Text("$crowd • $speed", style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
                Text(fare, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F223A))),
              ],
            ),
            const Divider(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(subtext, style: const TextStyle(fontSize: 11, color: Color(0xFF0284C7), fontWeight: FontWeight.w600)),
                const Icon(Icons.arrow_forward_ios, size: 12, color: Color(0xFF0284C7)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}