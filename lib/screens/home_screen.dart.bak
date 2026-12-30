import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transit_state.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onNavigateToRoutes;
  final VoidCallback onNavigateToMap;

  const HomeScreen({
    super.key,
    required this.onNavigateToRoutes,
    required this.onNavigateToMap,
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TransitState>();
    final isAm = state.isAmharic;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TOP NAVY HERO
            Container(
              padding: const EdgeInsets.fromLTRB(20, 50, 20, 26),
              decoration: const BoxDecoration(
                color: Color(0xFF0F223A),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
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
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                            child: const Icon(Icons.directions_bus, color: Color(0xFF0F223A), size: 20),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Addis Transit", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                              Text(isAm ? "የከተማ አውቶቡስ መከታተያ" : "Smart Public Transport Hub", style: const TextStyle(color: Colors.white60, fontSize: 10)),
                            ],
                          ),
                        ],
                      ),
                      // WORKING LANGUAGE TOGGLE
                      InkWell(
                        onTap: () => state.toggleLanguage(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.cyanAccent.withOpacity(0.5)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.language, color: Colors.cyanAccent, size: 14),
                              const SizedBox(width: 4),
                              Text(isAm ? "አማርኛ (EN)" : "English (አማ)", style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // LIVE NETWORK BADGE
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF072C2C),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.tealAccent.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.circle, color: Color(0xFF10B981), size: 8),
                        const SizedBox(width: 6),
                        Text(
                          isAm ? "142 አውቶቡሶች በስራ ላይ • 18 መስመሮች" : "142 BUSES LIVE • 18 CORRIDORS ACTIVE",
                          style: const TextStyle(color: Color(0xFF34D399), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  Text(isAm ? "የአዲስ አበባ ዘመናዊ ትራንስፖርት" : "ADDIS CITY MOBILITY HUB", style: const TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1)),
                  const SizedBox(height: 4),
                  Text(isAm ? "ሰላም! ዛሬ ወዴት መጓዝ ይፈልጋሉ?" : "Selam! Where to today?", style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 18),

                  // SEARCH HERO BAR
                  InkWell(
                    onTap: onNavigateToRoutes,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search, color: Color(0xFF0284C7), size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              isAm ? "መዳረሻ ይፈልጉ (ሜክሲኮ፣ ፒያሳ፣ ቦሌ...)" : "Find a bus, stop, or destination...",
                              style: const TextStyle(color: Colors.black54, fontSize: 13, fontWeight: FontWeight.w500),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(color: const Color(0xFF0F223A), borderRadius: BorderRadius.circular(8)),
                            child: Text(isAm ? "ፈልግ" : "Search", style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // LIVE RADAR CARD
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
              child: InkWell(
                onTap: onNavigateToMap,
                child: Container(
                  height: 110,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0F223A), Color(0xFF0284C7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(color: const Color(0xFF38BDF8), borderRadius: BorderRadius.circular(6)),
                              child: Text(isAm ? "የቀጥታ ሳተላይት ራዳር" : "REAL-TIME GPS RADAR", style: const TextStyle(color: Color(0xFF0F223A), fontSize: 8, fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(height: 6),
                            Text(isAm ? "መስመር 4፡ መገናኛ ➔ ሜክሲኮ" : "Corridor: Megenagna ➔ Mexico", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                            Text(isAm ? "ቀጣይ አውቶቡስ ${state.etaMinutes} ደቂቃ ይቀረዋል" : "Next Bus arriving in ${state.etaMinutes} mins", style: const TextStyle(color: Colors.white70, fontSize: 11)),
                          ],
                        ),
                        const CircleAvatar(
                          radius: 18,
                          backgroundColor: Colors.white,
                          child: Icon(Icons.play_arrow, color: Color(0xFF0F223A), size: 20),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // 3-STEP USER ONBOARDING
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(isAm ? "አዲስ ትራንዚትን እንዴት መጠቀም ይቻላል?" : "How To Ride Addis Transit", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F223A))),
                      Text(isAm ? "3 ቀላል ደረጃዎች" : "3 Quick and Easy Steps", style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                  Icon(Icons.alt_route, color: Colors.blueGrey.shade400, size: 22),
                ],
              ),
            ),
            _buildHowToStep("1", isAm ? "መዳረሻዎን ይምረጡ" : "Select Destination", isAm ? "የሚሄዱበትን ቦታ እና የሚሳፈሩበትን ፌርማታ ይምረጡ።" : "Pick your target stop anywhere across Addis Ababa.", Icons.location_on, const Color(0xFFE0F2FE), const Color(0xFF0284C7)),
            _buildHowToStep("2", isAm ? "አውቶቡሱን በቀጥታ ይከታተሉ" : "Track Bus in Real Time", isAm ? "የአውቶቡሱን የቀጥታ የካርታ ጉዞ እና የመድረሻ ሰዓት ይመልከቱ።" : "Watch exact GPS movement, speed, and countdown ETAs.", Icons.directions_bus, const Color(0xFFFEF3C7), const Color(0xFFD97706)),
            _buildHowToStep("3", isAm ? "በቴሌብር በቀላሉ ይክፈሉ" : "Tap & Ride Effortlessly", isAm ? "በስልክዎ የትኬት ባርኮድ በመቃኘት ያለ ጥሬ ገንዘብ ይሳፈሩ።" : "Pay contactless via Telebirr or CBE Birr digital pass.", Icons.contactless, const Color(0xFFCCFBF1), const Color(0xFF0D9488)),

            // TELEBIRR FOOTER
            Container(
              margin: const EdgeInsets.all(18),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  const Icon(Icons.account_balance_wallet, color: Color(0xFF0F223A), size: 24),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(isAm ? "ቴሌብር እና ሲቢኢ ብር ይደገፋሉ" : "Telebirr & CBE Birr Supported", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F223A))),
                        Text(isAm ? "ቀሪ ሂሳብ፡ ${state.walletBalance.toStringAsFixed(2)} ብር" : "Current Balance: ${state.walletBalance.toStringAsFixed(2)} ETB", style: const TextStyle(color: Colors.grey, fontSize: 11)),
                      ],
                    ),
                  ),
                  const Icon(Icons.verified, color: Colors.teal, size: 20),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildHowToStep(String step, String title, String subtitle, IconData icon, Color bg, Color iconColor) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(4)),
                      child: Text("STEP $step", style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.grey)),
                    ),
                    const SizedBox(width: 6),
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F223A))),
                  ],
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(fontSize: 10, color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}