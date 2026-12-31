import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../models/transit_state.dart';
import '../widgets/language_selector.dart';
import '../widgets/addis_backdrop.dart';

class PlaceItem {
  final String name;
  final String amharic;
  final String oromo;
  final String categoryEn;
  final String categoryAm;
  final String categoryOm;
  final LatLng coords;

  const PlaceItem({
    required this.name,
    required this.amharic,
    required this.oromo,
    required this.categoryEn,
    required this.categoryAm,
    required this.categoryOm,
    required this.coords,
  });
}

class SearchScreen extends StatelessWidget {
  final VoidCallback? onBackToHome;
  final VoidCallback? onSelectBus;

  const SearchScreen({super.key, this.onBackToHome, this.onSelectBus});

  void _openPlaceSearchSheet(BuildContext context, TransitState state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _FastPlaceSearchModal(state: state),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TransitState>();

    final bool servesLine4 = state.doesLinePassThroughStop("ANB-1042", state.nearestGpsStopName);
    final bool servesLine4B = state.doesLinePassThroughStop("ANB-1088", state.nearestGpsStopName);

    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B162C),
        elevation: 0,
        leading: onBackToHome != null
            ? IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: onBackToHome)
            : null,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(state.tr("Anbessa Route Navigator", "የአንበሳ አውቶቡስ መስመሮች", "Qajeelcha Sarara Anbassaa"), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            Text(
              state.tr("Megenagna ➔ Mexico Pilot Corridor", "መገናኛ ➔ ሜክሲኮ ፓይለት ኮሪደር", "Sarara Maganaanyaa ➔ Meeksikoo"),
              style: const TextStyle(color: Color(0xFFFBBF24), fontSize: 10.5, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        actions: [
          Padding(padding: const EdgeInsets.only(right: 10), child: Center(child: LanguageSelectorChip(state: state))),
        ],
      ),
      body: AddisBackdrop(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. GPS LOCATION & SEARCH CARD
              Container(
                margin: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.86),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 12)],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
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
                                state.tr(
                                  "REAL-TIME GPS LOCKED (±${state.gpsAccuracyMeters}M)",
                                  "ትክክለኛ GPS (±${state.gpsAccuracyMeters}ሜ)",
                                  "GPS KALLATTII (±${state.gpsAccuracyMeters}m)",
                                ),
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
                                  const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF0F223A)))
                                else
                                  const Icon(Icons.refresh, color: Color(0xFF0F223A), size: 14),
                                const SizedBox(width: 4),
                                Text(state.tr("Re-scan", "አድስ", "Haaromsi"), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0F223A))),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Text(state.realStreetName, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: Color(0xFF0F172A))),
                    const SizedBox(height: 4),
                    Text("${state.realSubcityName} • ${state.exactCoordinatesText}", style: const TextStyle(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.w500)),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      height: 42,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFFBEB),
                          side: const BorderSide(color: Color(0xFFFCA5A5), width: 1.3),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => _openPlaceSearchSheet(context, state),
                        icon: const Icon(Icons.search, color: Color(0xFFB91C1C), size: 18),
                        label: Text(
                          state.tr("Pick or Search Another Stop (15+ Places)", "ሌላ ፌርማታ ወይም ቦታ ይምረጡ", "Buufata ykn Iddoo Biraa Filadhu"),
                          style: const TextStyle(color: Color(0xFFB91C1C), fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                    ),

                    const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),

                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Color(0xFFB91C1C), size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                state.tr("PILOT CORRIDOR DESTINATION", "የኮሪደሩ መድረሻ", "IDDOO GA'UMSAA"),
                                style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.grey),
                              ),
                              Text(
                                state.localizedStopName("Mexico Square Terminal"),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: Color(0xFF0F172A)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // 2. NEAREST BOARDING STOP CARD
              Container(
                margin: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.86),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF86EFAC), width: 1.4),
                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 2))],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.directions_walk, color: Color(0xFF15803D), size: 18),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.tr("NEAREST ANBESSA BOARDING STOP", "የተገኘ ቅርብ የመሳፈሪያ ፌርማታ", "BUUFATA YAABBANNOO DHIYOO"),
                            style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF15803D), letterSpacing: 0.5),
                          ),
                          Text(state.localizedNearestGpsStop, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(state.localizedWalkDistanceText, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                  ],
                ),
              ),

              if (state.activeDelayNotice != null)
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 2, 16, 8),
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

              // 3. ROUTES PASSING YOUR STOP (WHITE & GOLD ON DARK BACKDROP)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 3),
                child: Text(
                  state.tr("Anbessa Routes Passing Your Stop", "በዚህ ፌርማታ የሚያልፉ የአንበሳ መስመሮች", "Sararoota Anbassaa Buufata Keessan Darban"),
                  style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900, color: Colors.white),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  servesLine4 && servesLine4B
                      ? state.tr(
                          "Both lines serve this terminal and diverge along different avenues toward Mexico.",
                          "ሁለቱም መስመሮች በዚህ ፌርማታ ያገለግላሉ፤ ከመነሻው በኋላ ተለያይተው ይጓዛሉ።",
                          "Sararoonni lamaanuu buufata kana ni tajaajilu; gara Meeksikootti karaa adda addaa deemu.",
                        )
                      : state.tr(
                          "Filtered strictly to lines directly calling at ${state.localizedNearestGpsStop}.",
                          "በ«${state.localizedNearestGpsStop}» በቀጥታ የሚያልፈው መስመር ተለይቷል።",
                          "Sarara kallattiin \"${state.localizedNearestGpsStop}\" darbu qofatu filatame.",
                        ),
                  style: const TextStyle(fontSize: 11, color: Color(0xFFFDE68A), fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 10),

              if (servesLine4)
                _buildAnbessaVisualCard(
                  state: state,
                  busId: "ANB-1042",
                  lineTitle: state.tr("Line 4 Anbessa Express", "መስመር 4 ኤክስፕረስ (በ22 እና ባምቢስ)", "Sarara 4 Anbassaa Ariifataa (22 & Baambis)"),
                  divergenceNote: state.tr(
                    "Runs via Lem Hotel ➔ 22 Mazoria ➔ Bambis ➔ Stadium ➔ Mexico",
                    "በሌም ሆቴል ➔ 22 ማዞሪያ ➔ ባምቢስ ➔ ስታዲየም ➔ ሜክሲኮ",
                    "Hoteela Leem ➔ 22 Maazooriyaa ➔ Baambis ➔ Istaadiyeemii ➔ Meeksikoo",
                  ),
                  etaValue: "${state.bus1Eta}",
                  speedValue: state.bus1Speed.toStringAsFixed(1),
                  isFastest: !servesLine4B || state.bus1Eta <= state.bus2Eta,
                  onTap: () {
                    state.selectBus("ANB-1042");
                    onSelectBus?.call();
                  },
                ),

              if (servesLine4B)
                _buildAnbessaVisualCard(
                  state: state,
                  busId: "ANB-1088",
                  lineTitle: state.tr("Line 4B Anbessa Local", "መስመር 4B ሎካል (በኡራኤል እና ካዛንቺስ)", "Sarara 4B Anbassaa Naannoo (Uraa'el & Kaazaanchiis)"),
                  divergenceNote: state.tr(
                    "Runs via Urael Church ➔ Kazanchis ➔ Estifanos ➔ Stadium ➔ Mexico",
                    "በቅዱስ ኡራኤል ➔ ካዛንቺስ ➔ እስጢፋኖስ ➔ ስታዲየም ➔ ሜክሲኮ",
                    "Qiddus Uraa'el ➔ Kaazaanchiis ➔ Isxifaanos ➔ Istaadiyeemii ➔ Meeksikoo",
                  ),
                  etaValue: "${state.bus2Eta}",
                  speedValue: state.bus2Speed.toStringAsFixed(1),
                  isFastest: !servesLine4 || state.bus2Eta < state.bus1Eta,
                  onTap: () {
                    state.selectBus("ANB-1088");
                    onSelectBus?.call();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnbessaVisualCard({
    required TransitState state,
    required String busId,
    required String lineTitle,
    required String divergenceNote,
    required String etaValue,
    required String speedValue,
    required bool isFastest,
    required VoidCallback onTap,
  }) {
    final speedUnit = state.tr("km/h", "ኪ.ሜ/ሰ", "km/sa");
    final etaUnit = state.tr("MINS", "ደቂቃ", "DAQ.");
    const Color crimson = Color(0xFFB91C1C);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.88),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isFastest ? const Color(0xFFEAB308) : Colors.white24, width: isFastest ? 1.8 : 1.0),
        boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Column(
          children: [
            Container(
              height: 88,
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                gradient: LinearGradient(
                  colors: [Color(0xD97F1D1D), Color(0xE0B91C1C)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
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
                              state.tr("ANBESSA CITY BUS", "አንበሳ የከተማ አውቶቡስ", "AWTOOBISII ANBASSAA"),
                              style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w900, fontSize: 9),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(lineTitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("$etaValue $etaUnit", style: const TextStyle(color: crimson, fontWeight: FontWeight.w900, fontSize: 14.5)),
                          Text(state.tr("ETA", "መድረሻ", "GA'UMSA"), style: const TextStyle(color: Colors.grey, fontSize: 9, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.alt_route, color: crimson, size: 15),
                      const SizedBox(width: 6),
                      Expanded(child: Text(divergenceNote, style: const TextStyle(color: Color(0xFF0F172A), fontSize: 11.5, fontWeight: FontWeight.w700))),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("🚍 $busId • $speedValue $speedUnit", style: const TextStyle(fontSize: 11.5, color: Color(0xFF475569))),
                      Text(state.tr("Fare: 5.00 ETB", "ታሪፍ፡ 5.00 ብር", "Kaffaltii: Qarshii 5.00"), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0F172A))),
                    ],
                  ),
                  const Divider(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        state.tr("TAP TO TRACK LIVE ON MAP", "አውቶቡሱን በካርታ ለመከታተል ይጫኑ", "KAARTAA IRRAA HORDOFUUF TUQAA"),
                        style: const TextStyle(color: crimson, fontWeight: FontWeight.w800, fontSize: 11, letterSpacing: 0.4),
                      ),
                      const Icon(Icons.arrow_forward_ios, size: 12, color: crimson),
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

  const _FastPlaceSearchModal({required this.state});

  @override
  State<_FastPlaceSearchModal> createState() => _FastPlaceSearchModalState();
}

class _FastPlaceSearchModalState extends State<_FastPlaceSearchModal> {
  final TextEditingController _searchCtrl = TextEditingController();
  late List<PlaceItem> filteredList;

  final List<PlaceItem> allPlaces = const [
    PlaceItem(name: "AAU 5 Kilo Campus (Technology)", amharic: "አምስት ኪሎ ቴክኖሎጂ ግቢ", oromo: "Kaampaasii Tekinoloojii 5 Kiiloo AAU", categoryEn: "University Campus", categoryAm: "የዩኒቨርሲቲ ግቢ", categoryOm: "Kaampaasii Yuunivarsiitii", coords: LatLng(9.0440, 38.7615)),
    PlaceItem(name: "Arat Kilo (4 Kilo Monument)", amharic: "አራት ኪሎ መታሰቢያ", oromo: "Siidaa 4 Kiiloo", categoryEn: "Historical Landmark", categoryAm: "ታሪካዊ ቦታ", categoryOm: "Iddoo Seenaa", coords: LatLng(9.0328, 38.7630)),
    PlaceItem(name: "AAU 6 Kilo (Main Campus)", amharic: "ስድስት ኪሎ ዩኒቨርሲቲ", oromo: "Kaampaasii Guddaa 6 Kiiloo AAU", categoryEn: "University Campus", categoryAm: "የዩኒቨርሲቲ ግቢ", categoryOm: "Kaampaasii Yuunivarsiitii", coords: LatLng(9.0485, 38.7625)),
    PlaceItem(name: "Shola Gebeya (Market Hub)", amharic: "ሾላ ገበያ", oromo: "Gabaa Shoolaa", categoryEn: "Market Hub", categoryAm: "የገበያ ማዕከል", categoryOm: "Giddugala Gabaa", coords: LatLng(9.0225, 38.8020)),
    PlaceItem(name: "Megenagna Terminal (Gate 2)", amharic: "መገናኛ ተርሚናል (በር 2)", oromo: "Buufata Maganaanyaa (Karra 2)", categoryEn: "Shared Terminal (Lines 4 & 4B)", categoryAm: "የሁለቱም መስመር መነሻ", categoryOm: "Buufata Waliinii (Sarara 4 & 4B)", coords: LatLng(9.0197, 38.7989)),
    PlaceItem(name: "Zefmesh Grand Mall", amharic: "ዘፍመሽ ግራንድ ሞል", oromo: "Zefmesh Giraand Mool", categoryEn: "Shopping Mall", categoryAm: "የገበያ ሞል", categoryOm: "Giddugala Bittaa", coords: LatLng(9.0202, 38.7995)),
    PlaceItem(name: "Lem Hotel Shelter", amharic: "ሌም ሆቴል ፌርማታ", oromo: "Buufata Hoteela Leem", categoryEn: "Line 4 Direct Stop", categoryAm: "የመስመር 4 ፌርማታ", categoryOm: "Buufata Sarara 4", coords: LatLng(9.01788, 38.79590)),
    PlaceItem(name: "Haya Hulet (22 Mazoria)", amharic: "22 ማዞሪያ (ጎላጉል)", oromo: "Buufata 22 Maazooriyaa", categoryEn: "Line 4 Direct Stop", categoryAm: "የመስመር 4 ፌርማታ", categoryOm: "Buufata Sarara 4", coords: LatLng(9.01483, 38.78326)),
    PlaceItem(name: "Bambis Supermarket", amharic: "ባምቢስ ሱፐርማርኬት", oromo: "Buufata Baambis", categoryEn: "Line 4 Direct Stop", categoryAm: "የመስመር 4 ፌርማታ", categoryOm: "Buufata Sarara 4", coords: LatLng(9.0130, 38.7710)),
    PlaceItem(name: "St. Urael Church", amharic: "ቅዱስ ኡራኤል ፌርማታ", oromo: "Buufata Qiddus Uraa'el", categoryEn: "Line 4B Direct Stop", categoryAm: "የመስመር 4B ፌርማታ", categoryOm: "Buufata Sarara 4B", coords: LatLng(9.0160, 38.7780)),
    PlaceItem(name: "Kazanchis Commercial Hub", amharic: "ካዛንቺስ ንግድ ማዕከል", oromo: "Giddugala Daldalaa Kaazaanchiis", categoryEn: "Line 4B Direct Stop", categoryAm: "የመስመር 4B ፌርማታ", categoryOm: "Buufata Sarara 4B", coords: LatLng(9.0142, 38.7700)),
    PlaceItem(name: "Estifanos / Meskel Sq.", amharic: "እስጢፋኖስ / መስቀል አደባባይ", oromo: "Buufata Isxifaanos / Addabaabayii Masqalaa", categoryEn: "Shared Station (Lines 4 & 4B)", categoryAm: "የሁለቱም መስመር ፌርማታ", categoryOm: "Buufata Waliinii (Sarara 4 & 4B)", coords: LatLng(9.01100, 38.76366)),
    PlaceItem(name: "Addis Ababa Stadium", amharic: "አዲስ አበባ ስታዲየም", oromo: "Buufata Istaadiyeemii (Karra 3)", categoryEn: "Shared Station (Lines 4 & 4B)", categoryAm: "የሁለቱም መስመር ፌርማታ", categoryOm: "Buufata Waliinii (Sarara 4 & 4B)", coords: LatLng(9.01149, 38.76006)),
    PlaceItem(name: "Legehar (Old Train Station)", amharic: "ለገሃር ፌርማታ", oromo: "Lagaahaar (Buufata Baaburaa Durii)", categoryEn: "Shared Stop (Lines 4 & 4B)", categoryAm: "የሁለቱም መስመር ፌርማታ", categoryOm: "Buufata Waliinii (Sarara 4 & 4B)", coords: LatLng(9.01096, 38.75331)),
    PlaceItem(name: "Mexico Square Terminal", amharic: "ሜክሲኮ አደባባይ ተርሚናል", oromo: "Buufata Addabaabayii Meeksikoo", categoryEn: "Shared Terminal (Lines 4 & 4B)", categoryAm: "የሁለቱም መስመር መድረሻ", categoryOm: "Buufata Waliinii (Sarara 4 & 4B)", coords: LatLng(9.0108, 38.7444)),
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
            p.oromo.toLowerCase().contains(q) ||
            p.categoryEn.toLowerCase().contains(q);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return Container(
      height: MediaQuery.of(context).size.height * 0.80,
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 16),
          Text(s.tr("Pick Your Boarding Stop", "የመሳፈሪያ ቦታዎን ይምረጡ", "Buufata Yaabbannoo Filadhu"), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          const SizedBox(height: 12),
          TextField(
            controller: _searchCtrl,
            autofocus: true,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFF1F5F9),
              hintText: s.tr("Type stop (e.g. 22, Urael, Kazanchis...)", "ምሳሌ፡ 22 ማዞሪያ፣ ኡራኤል፣ ካዛንቺስ...", "Fakkeenyaaf: 22, Uraa'el, Kaazaanchiis..."),
              prefixIcon: const Icon(Icons.search, color: Color(0xFFB91C1C)),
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
                final title = s.tr(place.name, place.amharic, place.oromo);
                final sub = s.tr(place.categoryEn, place.categoryAm, place.categoryOm);
                return ListTile(
                  dense: true,
                  leading: const Icon(Icons.location_on, color: Color(0xFFB91C1C)),
                  title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  subtitle: Text(sub, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  onTap: () {
                    s.setLocationFromCustomCoords(place.coords, title, sub);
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