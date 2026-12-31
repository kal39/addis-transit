import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transit_state.dart';
import '../widgets/language_selector.dart';
import '../widgets/addis_backdrop.dart';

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
      body: AddisBackdrop(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // TOP HEADER
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAB308),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.directions_bus, color: Color(0xFF0F172A), size: 20),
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
                              style: const TextStyle(color: Colors.white70, fontSize: 10.5),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Theme(
                      data: Theme.of(context).copyWith(
                        colorScheme: const ColorScheme.dark(primary: Color(0xFFEAB308)),
                      ),
                      child: LanguageSelectorChip(state: state, showFullLabel: true),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // LIVE NETWORK BADGE (GOLD ACCENT)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A).withOpacity(0.75),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFEAB308).withOpacity(0.55)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.circle, color: Color(0xFFFBBF24), size: 8),
                      const SizedBox(width: 7),
                      Text(
                        state.tr(
                          "2 PILOT BUSES LIVE • LINE 4 & 4B",
                          "2 የሙከራ አውቶቡሶች በስራ ላይ • መስመር 4 እና 4B",
                          "AWTOOBISII YAALII 2 KALLATTIIN • SARARA 4 & 4B",
                        ),
                        style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                Text(
                  state.tr("ADDIS CITY MOBILITY HUB", "የአዲስ አበባ ዘመናዊ ትራንስፖርት", "GIDDUGALA GEEJJIBA FINFINNEE"),
                  style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 1.1),
                ),
                const SizedBox(height: 4),
                Text(
                  state.tr("Selam! Where to today?", "ሰላም! ዛሬ ወዴት መጓዝ ይፈልጋሉ?", "Akkam! Har'a eessa deemtu?"),
                  style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 16),

                // SEARCH HERO BAR WITH CRIMSON BUTTON
                InkWell(
                  onTap: onNavigateToRoutes,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.88),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 12, offset: Offset(0, 4))],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search, color: Color(0xFFB91C1C), size: 22),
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
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(color: const Color(0xFFB91C1C), borderRadius: BorderRadius.circular(10)),
                          child: Text(
                            state.tr("Search", "ፈልግ", "Barbaadi"),
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // LIVE GPS RADAR CARD (ANBESSA CRIMSON & GOLD)
                InkWell(
                  onTap: onNavigateToMap,
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: const LinearGradient(
                        colors: [Color(0xCC7F1D1D), Color(0xD4991B1B), Color(0xCC9A1B1B)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      border: Border.all(color: Colors.white.withOpacity(0.22)),
                      boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 14, offset: Offset(0, 6))],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(color: const Color(0xFFEAB308), borderRadius: BorderRadius.circular(6)),
                                child: Text(
                                  state.tr("REAL-TIME GPS RADAR", "የቀጥታ ሳተላይት ራዳር", "RAADAARA GPS KALLATTII"),
                                  style: const TextStyle(color: Color(0xFF0F172A), fontSize: 9, fontWeight: FontWeight.w900),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                state.tr("Corridor: Megenagna ➔ Mexico", "መስመር 4፡ መገናኛ ➔ ሜክሲኮ", "Sarara: Maganaanyaa ➔ Meeksikoo"),
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15.5),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                state.tr(
                                  "Next Bus arriving in ${state.etaMinutes} mins",
                                  "ቀጣይ አውቶቡስ ${state.etaMinutes} ደቂቃ ይቀረዋል",
                                  "Awtoobisiin itti aanu daq. ${state.etaMinutes} keessatti ga'a",
                                ),
                                style: const TextStyle(color: Color(0xFFFEE2E2), fontSize: 11.5, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        const CircleAvatar(
                          radius: 20,
                          backgroundColor: Colors.white,
                          child: Icon(Icons.play_arrow, color: Color(0xFFB91C1C), size: 22),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                // 3-STEP ONBOARDING HEADER
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.tr("How To Ride Addis Transit", "አዲስ ትራንዚትን እንዴት መጠቀም ይቻላል?", "Addis Tiraanzit Akkamitti Fayyadamtu?"),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.white),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          state.tr("3 Quick and Easy Steps", "3 ቀላል ደረጃዎች", "Tarkaanfilee Salphaa 3"),
                          style: const TextStyle(fontSize: 11, color: Color(0xFFFDE68A), fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const Icon(Icons.alt_route, color: Color(0xFFFBBF24), size: 22),
                  ],
                ),
                const SizedBox(height: 10),

                _buildHowToStep(
                  state,
                  "1",
                  state.tr("Select Destination", "መዳረሻዎን ይምረጡ", "Iddoo Deemsaa Filadhu"),
                  state.tr("Pick your target stop anywhere across Addis Ababa.", "የሚሄዱበትን ቦታ እና የሚሳፈሩበትን ፌርማታ ይምረጡ።", "Buufata yaabbannoo fi iddoo deemtu Finfinnee keessaa filadhu."),
                  Icons.location_on,
                  const Color(0xFFFEF3C7),
                  const Color(0xFFD97706),
                ),
                _buildHowToStep(
                  state,
                  "2",
                  state.tr("Track Bus in Real Time", "አውቶቡሱን በቀጥታ ይከታተሉ", "Awtoobisii Kallattiin Hordofi"),
                  state.tr("Watch exact GPS movement, speed, and countdown ETAs.", "የአውቶቡሱን የቀጥታ የካርታ ጉዞ እና የመድረሻ ሰዓት ይመልከቱ።", "Sochii GPS, ariitii fi yeroo ga'umsaa kaartaa irraa ilaali."),
                  Icons.directions_bus,
                  const Color(0xFFFEE2E2),
                  const Color(0xFFB91C1C),
                ),
                _buildHowToStep(
                  state,
                  "3",
                  state.tr("Scan QR & Pay with PIN", "በQR እና PIN በቀላሉ ይክፈሉ", "QR Skaaniin & PIN'n Kaffali"),
                  state.tr("Scan bus door QR & pay via Telebirr digital wallet.", "በአውቶቡስ በር QR በመቃኘት ያለ ጥሬ ገንዘብ ይሳፈሩ።", "QR balbala awtoobisii skaanii godhiitii boorsaa diijitaalaan kaffali."),
                  Icons.qr_code_scanner,
                  const Color(0xFFFEF3C7),
                  const Color(0xFFB45309),
                ),

                const SizedBox(height: 14),

                // TELEBIRR FOOTER (FROSTED CARD PRESERVED)
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.86),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.account_balance_wallet, color: Color(0xFFB91C1C), size: 24),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.tr("Telebirr & CBE Birr Supported", "ቴሌብር እና ሲቢኢ ብር ይደገፋሉ", "Telebirr fi CBE Birr ni deggeramu"),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)),
                            ),
                            Text(
                              state.tr(
                                "Current Balance: ${state.walletBalance.toStringAsFixed(2)} ETB",
                                "ቀሪ ሂሳብ፡ ${state.walletBalance.toStringAsFixed(2)} ብር",
                                "Haftee Herregaa: Qarshii ${state.walletBalance.toStringAsFixed(2)}",
                              ),
                              style: const TextStyle(color: Color(0xFF475569), fontSize: 11.5, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.verified, color: Color(0xFF059669), size: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHowToStep(TransitState state, String step, String title, String subtitle, IconData icon, Color bg, Color iconColor) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 3))],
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
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: const Color(0xFFE2E8F0), borderRadius: BorderRadius.circular(5)),
                      child: Text(
                        state.tr("STEP $step", "ደረጃ $step", "TARKAANFII $step"),
                        style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.w800, color: Color(0xFF475569)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: Color(0xFF0F172A)))),
                  ],
                ),
                const SizedBox(height: 3),
                Text(subtitle, style: const TextStyle(fontSize: 11, color: Color(0xFF475569))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}