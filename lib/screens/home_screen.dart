import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transit_state.dart';
import '../widgets/language_selector.dart';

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

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                              Text(
                                state.tr("Addis Transit", "አዲስ ትራንዚት", "Addis Tiraanzit"),
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              Text(
                                state.tr("Smart Public Transport Hub", "የከተማ አውቶቡስ መከታተያ", "Giddugala Geejjiba Uummataa"),
                                style: const TextStyle(color: Colors.white60, fontSize: 10),
                              ),
                            ],
                          ),
                        ],
                      ),
                      LanguageSelectorChip(state: state, showFullLabel: true),
                    ],
                  ),
                  const SizedBox(height: 24),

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
                          state.tr(
                            "2 PILOT BUSES LIVE • LINE 4 & 4B",
                            "2 የሙከራ አውቶቡሶች በስራ ላይ • መስመር 4 እና 4B",
                            "AWTOOBISII YAALII 2 KALLATTIIN • SARARA 4 & 4B",
                          ),
                          style: const TextStyle(color: Color(0xFF34D399), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  Text(
                    state.tr("ADDIS CITY MOBILITY HUB", "የአዲስ አበባ ዘመናዊ ትራንስፖርት", "GIDDUGALA GEEJJIBA FINFINNEE"),
                    style: const TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    state.tr("Selam! Where to today?", "ሰላም! ዛሬ ወዴት መጓዝ ይፈልጋሉ?", "Akkam! Har'a eessa deemtu?"),
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 18),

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
                              state.tr(
                                "Find a bus, stop, or destination...",
                                "መዳረሻ ይምረጡ (ሜክሲኮ፣ ፒያሳ፣ ቦሌ...)",
                                "Awtoobisii, buufata ykn iddoo barbaadi...",
                              ),
                              style: const TextStyle(color: Colors.black54, fontSize: 13, fontWeight: FontWeight.w500),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(color: const Color(0xFF0F223A), borderRadius: BorderRadius.circular(8)),
                            child: Text(
                              state.tr("Search", "ፈልግ", "Barbaadi"),
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
              child: InkWell(
                onTap: onNavigateToMap,
                child: Container(
                  height: 114,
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
                              child: Text(
                                state.tr("REAL-TIME GPS RADAR", "የቀጥታ ሳተላይት ራዳር", "RAADAARA GPS KALLATTII"),
                                style: const TextStyle(color: Color(0xFF0F223A), fontSize: 8, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              state.tr("Corridor: Megenagna ➔ Mexico", "መስመር 4፡ መገናኛ ➔ ሜክሲኮ", "Sarara: Maganaanyaa ➔ Meeksikoo"),
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            Text(
                              state.tr(
                                "Next Bus arriving in ${state.etaMinutes} mins",
                                "ቀጣይ አውቶቡስ ${state.etaMinutes} ደቂቃ ይቀረዋል",
                                "Awtoobisiin itti aanu daq. ${state.etaMinutes} keessatti ga'a",
                              ),
                              style: const TextStyle(color: Colors.white70, fontSize: 11),
                            ),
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

            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.tr("How To Ride Addis Transit", "አዲስ ትራንዚትን እንዴት መጠቀም ይቻላል?", "Addis Tiraanzit Akkamitti Fayyadamtu?"),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F223A)),
                      ),
                      Text(
                        state.tr("3 Quick and Easy Steps", "3 ቀላል ደረጃዎች", "Tarkaanfilee Salphaa 3"),
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ),
                  Icon(Icons.alt_route, color: Colors.blueGrey.shade400, size: 22),
                ],
              ),
            ),
            _buildHowToStep(
              state,
              "1",
              state.tr("Select Destination", "መዳረሻዎን ይምረጡ", "Iddoo Deemsaa Filadhu"),
              state.tr("Pick your target stop anywhere across Addis Ababa.", "የሚሄዱበትን ቦታ እና የሚሳፈሩበትን ፌርማታ ይምረጡ።", "Buufata yaabbannoo fi iddoo deemtu Finfinnee keessaa filadhu."),
              Icons.location_on,
              const Color(0xFFE0F2FE),
              const Color(0xFF0284C7),
            ),
            _buildHowToStep(
              state,
              "2",
              state.tr("Track Bus in Real Time", "አውቶቡሱን በቀጥታ ይከታተሉ", "Awtoobisii Kallattiin Hordofi"),
              state.tr("Watch exact GPS movement, speed, and countdown ETAs.", "የአውቶቡሱን የቀጥታ የካርታ ጉዞ እና የመድረሻ ሰዓት ይመልከቱ።", "Sochii GPS, ariitii fi yeroo ga'umsaa kaartaa irraa ilaali."),
              Icons.directions_bus,
              const Color(0xFFFEF3C7),
              const Color(0xFFD97706),
            ),
            _buildHowToStep(
              state,
              "3",
              state.tr("Scan QR & Pay with PIN", "በQR እና PIN በቀላሉ ይክፈሉ", "QR Skaaniin & PIN'n Kaffali"),
              state.tr("Scan bus door QR & pay via Telebirr digital wallet.", "በአውቶቡስ በር QR በመቃኘት ያለ ጥሬ ገንዘብ ይሳፈሩ።", "QR balbala awtoobisii skaanii godhiitii boorsaa diijitaalaan kaffali."),
              Icons.qr_code_scanner,
              const Color(0xFFCCFBF1),
              const Color(0xFF0D9488),
            ),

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
                        Text(
                          state.tr("Telebirr & CBE Birr Supported", "ቴሌብር እና ሲቢኢ ብር ይደገፋሉ", "Telebirr fi CBE Birr ni deggeramu"),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F223A)),
                        ),
                        Text(
                          state.tr(
                            "Current Balance: ${state.walletBalance.toStringAsFixed(2)} ETB",
                            "ቀሪ ሂሳብ፡ ${state.walletBalance.toStringAsFixed(2)} ብር",
                            "Haftee Herregaa: Qarshii ${state.walletBalance.toStringAsFixed(2)}",
                          ),
                          style: const TextStyle(color: Colors.grey, fontSize: 11),
                        ),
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

  Widget _buildHowToStep(TransitState state, String step, String title, String subtitle, IconData icon, Color bg, Color iconColor) {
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
                      child: Text(
                        state.tr("STEP $step", "ደረጃ $step", "TARKAANFII $step"),
                        style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.grey),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F223A)))),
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