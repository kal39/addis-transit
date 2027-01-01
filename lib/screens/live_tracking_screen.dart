import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../models/transit_state.dart';
import '../widgets/addis_brand_header.dart';
import '../widgets/addis_backdrop.dart';
import 'qr_boarding_scanner.dart';

class LiveTrackingScreen extends StatefulWidget {
  const LiveTrackingScreen({super.key});

  @override
  State<LiveTrackingScreen> createState() => _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends State<LiveTrackingScreen> {
  final MapController _mapController = MapController();
  bool _hasInitialFramed = false;

  void _fitBothInView(LatLng userPos, LatLng busPos) {
    try {
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: LatLngBounds.fromPoints([userPos, busPos]),
          padding: const EdgeInsets.all(42),
        ),
      );
    } catch (_) {
      _mapController.move(busPos, 13.8);
    }
  }

  List<LatLng> _routePoints(TransitState state, bool forLine4) {
    final key = forLine4 ? 'servesLine4' : 'servesLine4B';
    final orderKey = forLine4 ? 'orderLine4' : 'orderLine4B';
    final list = state.officialStops.where((s) => s[key] == true).toList();
    list.sort((a, b) => ((a[orderKey] ?? 99) as int).compareTo((b[orderKey] ?? 99) as int));
    return list
        .map((s) => LatLng((s['lat'] as num).toDouble(), (s['lng'] as num).toDouble()))
        .toList();
  }

  Widget _buildTransitAdvisoryHero(TransitState state) {
    final bool onRoute = state.isUserOnActiveRoute;
    final Color accentColor = onRoute ? const Color(0xFF059669) : const Color(0xFFD97706);
    final Color bgTint = onRoute ? const Color(0xEBECFDF5) : const Color(0xEBFFFBEB);
    final Color borderColor = onRoute ? const Color(0xFF6EE7B7) : const Color(0xFFFCD34D);
    final Color bodyColor = onRoute ? const Color(0xFF065F46) : const Color(0xFF78350F);
    final IconData icon = onRoute ? Icons.hail : Icons.alt_route;

    final notice = state.activeShelterNotice;
    final bool hasApproachingNotice = notice != null && notice['shouldMention'] == true;
    final String approachingMsg = hasApproachingNotice
        ? state.tr(
            notice['text']?.toString() ?? '',
            notice['textAm']?.toString() ?? notice['text']?.toString() ?? '',
            notice['textOm']?.toString() ?? notice['text']?.toString() ?? '',
          )
        : '';

    final String statusChipText = onRoute
        ? state.tr(
            "ON ROUTE • ${state.formatMeters(state.nearestServingStopMeters)}",
            "በመስመሩ ላይ • ${state.formatMeters(state.nearestServingStopMeters)}",
            "KARAA IRRA • ${state.formatMeters(state.nearestServingStopMeters)}",
          )
        : state.tr(
            "OFF ROUTE • ${state.formatMeters(state.distanceToActiveRouteMeters)}",
            "ርቀት • ${state.formatMeters(state.distanceToActiveRouteMeters)}",
            "FAGEENYA • ${state.formatMeters(state.distanceToActiveRouteMeters)}",
          );

    return Container(
      decoration: BoxDecoration(
        color: bgTint,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1.3),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 6, color: accentColor),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: accentColor.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Icon(icon, color: accentColor, size: 17),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                state.boardingRecommendationTitle,
                                style: TextStyle(fontSize: 12, color: accentColor, fontWeight: FontWeight.w900),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                              decoration: BoxDecoration(color: accentColor, borderRadius: BorderRadius.circular(20)),
                              child: Text(
                                statusChipText,
                                style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w900),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          state.boardingRecommendationMessage,
                          style: TextStyle(fontSize: 12.2, height: 1.4, color: bodyColor, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (hasApproachingNotice && approachingMsg.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xFF991B1B), Color(0xFFB91C1C)]),
              ),
              child: Row(
                children: [
                  Icon(
                    (notice['hasShelter'] == true) ? Icons.roofing : Icons.directions_bus_filled,
                    color: const Color(0xFFFDE68A),
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      approachingMsg,
                      style: const TextStyle(fontSize: 11.5, color: Colors.white, fontWeight: FontWeight.w800),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAB308),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(state.tr("LIVE", "ቀጥታ", "KALLATTII"), style: const TextStyle(color: Color(0xFF0F223A), fontSize: 9, fontWeight: FontWeight.w900)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSummaryBoard(TransitState state, bool isBus1) {
    final Color lineColor = isBus1 ? const Color(0xFF0284C7) : const Color(0xFFD97706);
    final String approachingBase = state.localizedStopName(isBus1 ? state.bus1ApproachingText : state.bus2ApproachingText);
    final int? distM = isBus1 ? state.bus1DistanceToNextM : state.bus2DistanceToNextM;
    final int etaMin = isBus1 ? state.bus1Eta : state.bus2Eta;

    final int passedCount = state.activePassedList.length;
    final String lastPassed = passedCount > 0
        ? state.localizedStopName(state.activePassedList.last)
        : state.tr("Megenagna Terminal", "መገናኛ ተርሚናል", "Buufata Maganaanyaa");
    final String departedSummary = passedCount > 0
        ? state.tr(
            "$passedCount cleared • Last: $lastPassed",
            "$passedCount አልፏል • የመጨረሻ፡ $lastPassed",
            "$passedCount darbe • Dhumaa: $lastPassed",
          )
        : state.tr(
            "Departing from Megenagna Terminal",
            "ከመገናኛ ተርሚናል እየተነሳ ነው",
            "Maganaanyaa irraa ka'aa jira",
          );

    final int upcomingCount = state.activeUpcomingList.length;
    final String destinationStop = state.localizedStopName(
      upcomingCount > 0 ? state.activeUpcomingList.last : "Mexico Square Terminal",
    );
    final String upcomingSummary = upcomingCount > 0
        ? state.tr(
            "$upcomingCount ${upcomingCount == 1 ? 'stop' : 'stops'} left ➔ $destinationStop",
            "$upcomingCount ፌርማታ ቀርቷል ➔ $destinationStop",
            "Buufata $upcomingCount hafe ➔ $destinationStop",
          )
        : state.tr("Final terminal next", "ወደ መጨረሻው ተርሚናል ደርሷል", "Buufanni xumuraa itti aana");

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xEB0F223A), Color(0xEB173153)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF1E3A5F), width: 1.2),
        boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 12, offset: Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF10B981).withOpacity(0.35)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF064E3B).withOpacity(0.8),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF34D399).withOpacity(0.45)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle, size: 12, color: Color(0xFF34D399)),
                      const SizedBox(width: 5),
                      Text(
                        state.tr("DEPARTED ($passedCount)", "ያለፋቸው ($passedCount)", "DARBE ($passedCount)"),
                        style: const TextStyle(color: Color(0xFF6EE7B7), fontSize: 10, fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    departedSummary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Color(0xFFD1FAE5), fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 9),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.11),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFBBF24).withOpacity(0.65), width: 1.3),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF78350F).withOpacity(0.85),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFBBF24).withOpacity(0.65)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFBBF24),
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: const Color(0xFFFBBF24).withOpacity(0.8), blurRadius: 6)],
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        state.tr("APPROACHING", "እየቀረበ", "DHIYAATAA JIRU"),
                        style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 10, fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    approachingBase,
                    style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w900),
                  ),
                ),
                if (distM != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.cyanAccent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.cyanAccent.withOpacity(0.4)),
                    ),
                    child: Text(
                      "$distM${state.tr('m', 'ሜ', 'm')}",
                      style: const TextStyle(color: Colors.cyanAccent, fontSize: 11, fontWeight: FontWeight.w900),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: lineColor, borderRadius: BorderRadius.circular(9)),
                  child: Text(
                    "$etaMin ${state.tr('MIN', 'ደቂቃ', 'DAQ.')}",
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 9),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.35)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0C4A6E).withOpacity(0.85),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.45)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.schedule, size: 12, color: Color(0xFF7DD3FC)),
                      const SizedBox(width: 5),
                      Text(
                        state.tr("UPCOMING ($upcomingCount)", "ቀጣይ ($upcomingCount)", "KAN DHUFU ($upcomingCount)"),
                        style: const TextStyle(color: Color(0xFFBAE6FD), fontSize: 10, fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    upcomingSummary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Color(0xFFE0F2FE), fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedTimeline(TransitState state, bool isBus1) {
    final stops = state.activeRouteShelters;
    final passedNames = state.activePassedList.map((e) => e.toLowerCase()).toSet();
    final approachingBase = (isBus1 ? state.bus1ApproachingText : state.bus2ApproachingText).toLowerCase();
    final nearestName = state.nearestServingStopName.toLowerCase();
    final Color lineAccent = isBus1 ? const Color(0xFF0284C7) : const Color(0xFFD97706);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.6)),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.alt_route, size: 17, color: lineAccent),
                  const SizedBox(width: 6),
                  Text(
                    state.tr(
                      "Authorized Shelters & Terminals (${stops.length})",
                      "የተፈቀዱ ፌርማታዎች እና ተርሚናሎች (${stops.length})",
                      "Buufataalee Eeyyamaman (${stops.length})",
                    ),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFF0F223A)),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: lineAccent.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isBus1
                      ? state.tr("Line 4 Express", "መስመር 4 ኤክስፕረስ", "Sarara 4 Ariifataa")
                      : state.tr("Line 4B Local", "መስመር 4B ሎካል", "Sarara 4B Naannoo"),
                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: lineAccent),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...List.generate(stops.length, (idx) {
            final stop = stops[idx];
            final String name = stop['name'].toString();
            final String displayName = state.tr(
              name,
              stop['nameAm']?.toString() ?? name,
              stop['nameOm']?.toString() ?? name,
            );
            final String lowerName = name.toLowerCase();

            final bool isDeparted = passedNames.contains(lowerName);
            final bool isApproaching = lowerName == approachingBase;
            final bool isRecommended = lowerName == nearestName;
            final bool isTerminal = stop['stopType'] == 'terminal';
            final bool hasShelter = stop['hasShelter'] == true;
            final String operatorName = state.localizedOperator((stop['operator'] ?? 'Anbessa City Bus').toString());

            Color dotColor = const Color(0xFF6366F1);
            String statusLabel = state.tr("UPCOMING", "ቀጣይ", "KAN DHUFU");
            Color badgeBg = const Color(0xFFEEF2FF);
            Color badgeText = const Color(0xFF4338CA);
            Color cardBg = const Color(0xFFF8FAFC);
            Color cardBorder = const Color(0xFFE2E8F0);
            Color titleColor = const Color(0xFF0F223A);

            if (isDeparted) {
              dotColor = const Color(0xFF10B981);
              statusLabel = state.tr("✓ DEPARTED", "✓ አልፏል", "✓ DARBE");
              badgeBg = const Color(0xFFDCFCE7);
              badgeText = const Color(0xFF166534);
              cardBg = const Color(0xFFF0FDF4);
              cardBorder = const Color(0xFFBBF7D0);
              titleColor = const Color(0xFF065F46);
            } else if (isApproaching) {
              dotColor = const Color(0xFFF59E0B);
              final distM = isBus1 ? state.bus1DistanceToNextM : state.bus2DistanceToNextM;
              statusLabel = distM != null
                  ? state.tr("● APPROACHING • $distM${state.tr('m', 'ሜ', 'm')}", "● እየቀረበ ($distMሜ)", "● DHIYAATAA • ${distM}m")
                  : state.tr("● APPROACHING", "● እየቀረበ", "● DHIYAATAA");
              badgeBg = const Color(0xFFFEF3C7);
              badgeText = const Color(0xFFB45309);
              cardBg = const Color(0xFFFFFBEB);
              cardBorder = const Color(0xFFFCD34D);
            }

            final String facilityType = isTerminal
                ? state.tr("Major Terminal", "ዋና ተርሚናል", "Buufata Guddaa")
                : (hasShelter
                    ? state.tr("Covered Shelter", "ጥላ ያለው ፌርማታ", "Buufata Gaaddisa Qabu")
                    : state.tr("Authorized Bay", "የተፈቀደ መቆሚያ", "Iddoo Dhaabbii Eeyyamame"));

            final Color facilityColor = isTerminal
                ? const Color(0xFF7C3AED)
                : (hasShelter ? const Color(0xFF0284C7) : const Color(0xFFB45309));

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      const SizedBox(height: 6),
                      Container(
                        width: 13,
                        height: 13,
                        decoration: BoxDecoration(
                          color: dotColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: isApproaching
                              ? [BoxShadow(color: dotColor.withOpacity(0.55), blurRadius: 6)]
                              : null,
                        ),
                      ),
                      if (idx < stops.length - 1)
                        Container(
                          width: 2.5,
                          height: 40,
                          color: isDeparted ? const Color(0xFF34D399) : const Color(0xFFCBD5E1),
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isRecommended ? const Color(0xFF059669) : cardBorder,
                          width: isRecommended || isApproaching ? 1.4 : 1.0,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  "${idx + 1}. $displayName",
                                  style: TextStyle(
                                    fontSize: 12.8,
                                    fontWeight: isApproaching || isTerminal ? FontWeight.w900 : FontWeight.w700,
                                    color: titleColor,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                                decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(6)),
                                child: Text(statusLabel, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: badgeText)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: facilityColor.withOpacity(0.11),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(
                                  facilityType,
                                  style: TextStyle(fontSize: 10, color: facilityColor, fontWeight: FontWeight.w800),
                                ),
                              ),
                              Text(
                                "• $operatorName",
                                style: const TextStyle(fontSize: 10.5, color: Color(0xFF475569), fontWeight: FontWeight.w600),
                              ),
                              if (isRecommended)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF059669).withOpacity(0.14),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Text(
                                    state.tr("★ Nearest to you", "★ ለእርስዎ ቅርብ", "★ Isinitti dhiyoo"),
                                    style: const TextStyle(fontSize: 10, color: Color(0xFF047857), fontWeight: FontWeight.w900),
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
          }),
        ],
      ),
    );
  }

  Widget _buildMapSection(TransitState state, bool isBus1, LatLng userPos, LatLng activeBusPos) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.28), width: 1.5),
        boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 14, offset: Offset(0, 6))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: activeBusPos,
              initialZoom: 13.8,
              maxZoom: 18.0,
              minZoom: 11.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'et.edu.aau.addistransit',
              ),
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: _routePoints(state, true),
                    strokeWidth: isBus1 ? 6.0 : 3.0,
                    color: isBus1 ? const Color(0xFF0284C7) : Colors.blue.withOpacity(0.35),
                  ),
                  Polyline(
                    points: _routePoints(state, false),
                    strokeWidth: !isBus1 ? 6.0 : 3.0,
                    color: !isBus1 ? const Color(0xFFD97706) : Colors.orange.withOpacity(0.35),
                    pattern: !isBus1 ? const StrokePattern.solid() : StrokePattern.dashed(segments: const [8, 6]),
                  ),
                ],
              ),
              MarkerLayer(
                markers: [
                  ...state.officialStops.map((stop) {
                    final double lat = (stop['lat'] as num).toDouble();
                    final double lng = (stop['lng'] as num).toDouble();
                    final String label = state.tr(
                      stop['name'].toString(),
                      stop['nameAm']?.toString() ?? stop['name'].toString(),
                      stop['nameOm']?.toString() ?? stop['name'].toString(),
                    );
                    final bool onActive = isBus1 ? (stop['servesLine4'] == true) : (stop['servesLine4B'] == true);
                    final bool isOrigin = stop['id'] == 'SH_01';
                    final bool isTerminal = stop['stopType'] == 'terminal' && !isOrigin;
                    final bool hasShelter = stop['hasShelter'] == true;

                    return _buildStopMarker(
                      LatLng(lat, lng),
                      label,
                      isOrigin: isOrigin,
                      isTerminal: isTerminal,
                      hasShelter: hasShelter,
                      isOnActiveRoute: onActive,
                    );
                  }),
                  Marker(
                    point: state.bus1Location,
                    width: 148,
                    height: 36,
                    child: Center(
                      child: _buildBusPin(
                        state.tr("ANB-1042 (Line 4)", "ANB-1042 (መስመር 4)", "ANB-1042 (Sarara 4)"),
                        const Color(0xFF0284C7),
                      ),
                    ),
                  ),
                  Marker(
                    point: state.bus2Location,
                    width: 148,
                    height: 36,
                    child: Center(
                      child: _buildBusPin(
                        state.tr("ANB-1088 (Line 4B)", "ANB-1088 (መስመር 4B)", "ANB-1088 (Sarara 4B)"),
                        const Color(0xFFD97706),
                      ),
                    ),
                  ),
                  Marker(
                    point: userPos,
                    width: 136,
                    height: 54,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2563EB),
                            borderRadius: BorderRadius.circular(6),
                            boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 4)],
                          ),
                          child: Text(
                            state.tr("📍 YOU ARE HERE", "📍 እርስዎ እዚህ ነዎት", "📍 ISIN AS JIRTU"),
                            style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: const Color(0xFF2563EB),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2.5),
                            boxShadow: const [BoxShadow(color: Color(0xFF2563EB), blurRadius: 10, spreadRadius: 2)],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),

          Positioned(
            right: 14,
            top: 12,
            child: Column(
              children: [
                _buildMapFocusBtn(
                  label: state.tr("BOTH", "ሁለቱ", "LAMAAN"),
                  icon: Icons.zoom_out_map,
                  bgColor: const Color(0xFF10B981),
                  onTap: () => _fitBothInView(userPos, activeBusPos),
                ),
                const SizedBox(height: 6),
                _buildMapFocusBtn(
                  label: state.tr("BUS", "አውቶቡስ", "BAASII"),
                  icon: Icons.directions_bus,
                  bgColor: const Color(0xFF0B162C),
                  onTap: () => _mapController.move(activeBusPos, 15.2),
                ),
                const SizedBox(height: 6),
                _buildMapFocusBtn(
                  label: state.tr("ME", "እኔ", "ANA"),
                  icon: Icons.my_location,
                  bgColor: const Color(0xFF2563EB),
                  onTap: () => _mapController.move(userPos, 15.2),
                ),
                const SizedBox(height: 8),
                _buildSmallMapBtn(Icons.add, () => _mapController.move(_mapController.camera.center, _mapController.camera.zoom + 1)),
                const SizedBox(height: 4),
                _buildSmallMapBtn(Icons.remove, () => _mapController.move(_mapController.camera.center, _mapController.camera.zoom - 1)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScrollableDetails(TransitState state, bool isBus1, double busToUserKm, bool isAm) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(2, 6, 2, 28),
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xD97F1D1D), Color(0xE0B91C1C)]),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFEAB308).withOpacity(0.55)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isBus1
                          ? state.tr("Line 4 Express (ANB-1042)", "መስመር 4 ኤክስፕረስ (ANB-1042)", "Sarara 4 Ariifataa (ANB-1042)")
                          : state.tr("Line 4B Local (ANB-1088)", "መስመር 4B ሎካል (ANB-1088)", "Sarara 4B Naannoo (ANB-1088)"),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      state.tr("Megenagna ➔ Mexico • Live Radar", "መገናኛ ➔ ሜክሲኮ • የቀጥታ ራዳር", "Maganaanyaa ➔ Meeksikoo • Raadaara Kallattii"),
                      style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 11),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEAB308),
                  foregroundColor: const Color(0xFF0F172A),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => state.selectBus(isBus1 ? "ANB-1088" : "ANB-1042"),
                icon: const Icon(Icons.swap_horiz, size: 16),
                label: Text(
                  state.tr("Switch Line", "መስመር ቀይር", "Jijjiiri"),
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.92),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.6)),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8)],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.person_pin_circle, color: Color(0xFF2563EB), size: 19),
                  const SizedBox(width: 8),
                  Text(
                    state.tr("YOUR POSITION: ", "የእርስዎ ቦታ፡ ", "IDDOO KEESSAN: "),
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey),
                  ),
                  Expanded(
                    child: Text(
                      state.realStreetName,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF0F223A)),
                    ),
                  ),
                ],
              ),
              const Padding(padding: EdgeInsets.symmetric(vertical: 6), child: Divider(height: 1)),
              Row(
                children: [
                  Icon(Icons.directions_bus, color: isBus1 ? const Color(0xFF0284C7) : const Color(0xFFD97706), size: 19),
                  const SizedBox(width: 8),
                  Text(
                    state.tr("BUS POSITION: ", "አውቶቡሱ ያለበት፡ ", "IDDOO BAASII: "),
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey),
                  ),
                  Expanded(
                    child: Text(
                      "${state.tr('Approaching', 'ወደ', 'Gara')} ${state.activeApproachingText}",
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF0F223A)),
                    ),
                  ),
                  Text(
                    "${busToUserKm.toStringAsFixed(1)} ${state.tr('km', 'ኪ.ሜ', 'km')}",
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFFB91C1C)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        _buildTransitAdvisoryHero(state),
        const SizedBox(height: 14),

        _buildSummaryBoard(state, isBus1),
        const SizedBox(height: 14),

        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.92),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFFDE68A)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMetricCol(
                "${isBus1 ? state.bus1Eta : state.bus2Eta} ${state.tr('MINS', 'ደቂቃ', 'DAQ.')}",
                state.tr("ARRIVING IN", "የመድረሻ ጊዜ", "YEROO GA'UMSAA"),
                isBus1 ? const Color(0xFF0284C7) : const Color(0xFFD97706),
              ),
              Container(width: 1, height: 28, color: const Color(0xFFCBD5E1)),
              _buildMetricCol(
                "${busToUserKm.toStringAsFixed(1)} ${state.tr('KM', 'ኪ.ሜ', 'KM')}",
                state.tr("DISTANCE", "ርቀት", "FAGEENYA"),
                const Color(0xFF0F766E),
              ),
              Container(width: 1, height: 28, color: const Color(0xFFCBD5E1)),
              _buildMetricCol(
                "${(isBus1 ? state.bus1Speed : state.bus2Speed).toStringAsFixed(1)} ${state.tr('km/h', 'ኪ.ሜ/ሰ', 'km/sa')}",
                state.tr("SPEED", "ፍጥነት", "ARIITII"),
                const Color(0xFFB91C1C),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        _buildDetailedTimeline(state, isBus1),
        const SizedBox(height: 18),

        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB91C1C),
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () => openMandatoryQrBoardingFlow(context, state, isAm),
            icon: const Icon(Icons.qr_code_scanner, color: Color(0xFFFDE68A), size: 22),
            label: Text(
              state.tr(
                "Scan Bus Door QR on Arrival (5.00 ETB)",
                "አውቶቡስ ሲደርስ QR ኮድ ይቃኙ (5.00 ብር)",
                "Yeroo Awtoobisiin Ga'u QR Skaanii Godhaa (Qar. 5.00)",
              ),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13.5),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TransitState>();
    final isAm = state.isAmharic;
    final isBus1 = state.isBus1Selected;

    final LatLng userPos = state.userCurrentLocation ?? const LatLng(9.0440, 38.7615);
    final LatLng activeBusPos = isBus1 ? state.bus1Location : state.bus2Location;

    const Distance distCalc = Distance();
    final double busToUserKm = distCalc.as(LengthUnit.Meter, activeBusPos, userPos) / 1000.0;

    if (!_hasInitialFramed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _fitBothInView(userPos, activeBusPos);
        _hasInitialFramed = true;
      });
    }

    return Scaffold(
      body: Column(
        children: [
          AddisBrandHeader(
            state: state,
            subtitle: isBus1
                ? state.tr("Line 4 Express (ANB-1042) • Megenagna ➔ Mexico", "መስመር 4 ኤክስፕረስ (ANB-1042) • መገናኛ ➔ ሜክሲኮ", "Sarara 4 Ariifataa (ANB-1042)")
                : state.tr("Line 4B Local (ANB-1088) • Megenagna ➔ Mexico", "መስመር 4B ሎካል (ANB-1088) • መገናኛ ➔ ሜክሲኮ", "Sarara 4B Naannoo (ANB-1088)"),
            extraActions: [
              IconButton(
                icon: const Icon(Icons.swap_horiz, color: Color(0xFFFBBF24)),
                tooltip: state.tr("Switch Route", "መስመር ቀይር", "Sarara Jijjiiri"),
                onPressed: () => state.selectBus(isBus1 ? "ANB-1088" : "ANB-1042"),
              ),
            ],
          ),

          // VERTICALLY STACKED & EQUALLY CENTERED (SAME WIDTH & MATCHING SIDE MARGINS)
          Expanded(
            child: AddisBackdrop(
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  // FIXED UPPER HALF: MAP CONTAINER (EQUAL SIDE MARGINS)
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.38,
                    width: double.infinity,
                    child: _buildMapSection(state, isBus1, userPos, activeBusPos),
                  ),
                  const SizedBox(height: 10),
                  // SCROLLABLE LOWER HALF: DETAILS (MATCHING SIDE MARGINS & CENTERED)
                  Expanded(
                    child: _buildScrollableDetails(state, isBus1, busToUserKm, isAm),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapFocusBtn({required String label, required IconData icon, required Color bgColor, required VoidCallback onTap}) {
    return Container(
      width: 48,
      height: 44,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 6)],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 16),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 7.5, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildSmallMapBtn(IconData icon, VoidCallback onTap) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
      ),
      child: IconButton(icon: Icon(icon, color: const Color(0xFF0F223A), size: 16), padding: EdgeInsets.zero, onPressed: onTap),
    );
  }

  Marker _buildStopMarker(
    LatLng point,
    String label, {
    bool isOrigin = false,
    bool isTerminal = false,
    bool hasShelter = true,
    bool isOnActiveRoute = true,
  }) {
    final Color dotColor = isTerminal
        ? Colors.redAccent
        : (isOrigin
            ? const Color(0xFF10B981)
            : (hasShelter ? const Color(0xFF0284C7) : Colors.amber.shade700));

    final bool showLabel = isOnActiveRoute || isOrigin || isTerminal;

    return Marker(
      point: point,
      width: showLabel ? 104 : 16,
      height: showLabel ? 34 : 16,
      child: Opacity(
        opacity: isOnActiveRoute ? 1.0 : 0.45,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showLabel)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: (isTerminal || isOrigin) ? const Color(0xFF0F223A) : Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (hasShelter && !isTerminal && !isOrigin)
                      const Padding(
                        padding: EdgeInsets.only(right: 2),
                        child: Icon(Icons.roofing, size: 9, color: Color(0xFF0284C7)),
                      ),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                          color: (isTerminal || isOrigin) ? Colors.white : const Color(0xFF0F223A),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (showLabel) const SizedBox(height: 2),
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBusPin(String title, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 6)],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.directions_bus, color: Colors.white, size: 12),
          const SizedBox(width: 4),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildMetricCol(String value, String label, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: color)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: Color(0xFF475569))),
      ],
    );
  }
}