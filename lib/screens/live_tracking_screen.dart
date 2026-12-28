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
  bool _hasInitialFramed = false;

  void _fitBothInView(LatLng userPos, LatLng busPos) {
    try {
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: LatLngBounds.fromPoints([userPos, busPos]),
          padding: const EdgeInsets.fromLTRB(40, 120, 40, 320),
        ),
      );
    } catch (_) {
      _mapController.move(busPos, 13.5);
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

  Widget _buildTransitAdvisoryHero(TransitState state, bool isAm) {
    final bool onRoute = state.isUserOnActiveRoute;
    final Color accentColor = onRoute ? const Color(0xFF059669) : const Color(0xFFD97706);
    final Color bgTint = onRoute ? const Color(0xFFECFDF5) : const Color(0xFFFFFBEB);
    final Color borderColor = onRoute ? const Color(0xFF6EE7B7) : const Color(0xFFFCD34D);
    final Color bodyColor = onRoute ? const Color(0xFF065F46) : const Color(0xFF78350F);
    final IconData icon = onRoute ? Icons.hail : Icons.alt_route;

    final notice = state.activeShelterNotice;
    final bool hasApproachingNotice = notice != null && notice['shouldMention'] == true;
    final String approachingMsg = hasApproachingNotice
        ? (isAm ? (notice['textAm']?.toString() ?? notice['text']?.toString() ?? '') : (notice['text']?.toString() ?? ''))
        : '';

    final String statusChipText = onRoute
        ? (isAm ? "በመስመሩ ላይ • ${state.formatMeters(state.nearestServingStopMeters)}" : "ON ROUTE • ${state.formatMeters(state.nearestServingStopMeters)}")
        : (isAm ? "ርቀት • ${state.formatMeters(state.distanceToActiveRouteMeters)}" : "OFF ROUTE • ${state.formatMeters(state.distanceToActiveRouteMeters)}");

    return Container(
      decoration: BoxDecoration(
        color: bgTint,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1.3),
        boxShadow: [
          BoxShadow(color: accentColor.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 4)),
        ],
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
                              decoration: BoxDecoration(
                                color: accentColor,
                                borderRadius: BorderRadius.circular(20),
                              ),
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
                gradient: LinearGradient(colors: [Color(0xFF0284C7), Color(0xFF0D9488)]),
              ),
              child: Row(
                children: [
                  Icon(
                    (notice['hasShelter'] == true) ? Icons.roofing : Icons.directions_bus_filled,
                    color: Colors.white,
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
                      color: Colors.white.withOpacity(0.22),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text("LIVE", style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSummaryBoard(TransitState state, bool isAm, bool isBus1) {
    final Color lineColor = isBus1 ? const Color(0xFF0284C7) : const Color(0xFFD97706);
    final String approachingBase = isBus1 ? state.bus1ApproachingText : state.bus2ApproachingText;
    final int? distM = isBus1 ? state.bus1DistanceToNextM : state.bus2DistanceToNextM;
    final int etaMin = isBus1 ? state.bus1Eta : state.bus2Eta;

    final int passedCount = state.activePassedList.length;
    final String lastPassed = passedCount > 0
        ? state.activePassedList.last
        : (isAm ? "መገናኛ ተርሚናል" : "Megenagna Terminal");
    final String departedSummary = passedCount > 0
        ? (isAm ? "$passedCount አልፏል • የመጨረሻ፡ $lastPassed" : "$passedCount cleared • Last: $lastPassed")
        : (isAm ? "ከመገናኛ ተርሚናል እየተነሳ ነው" : "Departing from Megenagna Terminal");

    final int upcomingCount = state.activeUpcomingList.length;
    final String destinationStop = upcomingCount > 0 ? state.activeUpcomingList.last : "Mexico Square Terminal";
    final String upcomingSummary = upcomingCount > 0
        ? (isAm
            ? "$upcomingCount ፌርማታ ቀርቷል ➔ $destinationStop"
            : "$upcomingCount ${upcomingCount == 1 ? 'stop' : 'stops'} left ➔ $destinationStop")
        : (isAm ? "ወደ መጨረሻው ተርሚናል ደርሷል" : "Final terminal next");

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F223A), Color(0xFF173153)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF1E3A5F), width: 1.2),
        boxShadow: const [BoxShadow(color: Color(0x260F172A), blurRadius: 12, offset: Offset(0, 4))],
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
                        isAm ? "ያለፋቸው ($passedCount)" : "DEPARTED ($passedCount)",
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
                        isAm ? "እየቀረበ" : "APPROACHING",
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
                      "${distM}m",
                      style: const TextStyle(color: Colors.cyanAccent, fontSize: 11, fontWeight: FontWeight.w900),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: lineColor,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    "$etaMin MIN",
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
                        isAm ? "ቀጣይ ($upcomingCount)" : "UPCOMING ($upcomingCount)",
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

  Widget _buildDetailedTimeline(TransitState state, bool isAm, bool isBus1) {
    final stops = state.activeRouteShelters;
    final passedNames = state.activePassedList.map((e) => e.toLowerCase()).toSet();
    final approachingBase = (isBus1 ? state.bus1ApproachingText : state.bus2ApproachingText).toLowerCase();
    final nearestName = state.nearestServingStopName.toLowerCase();
    final Color lineAccent = isBus1 ? const Color(0xFF0284C7) : const Color(0xFFD97706);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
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
                    isAm
                        ? "የተፈቀዱ ፌርማታዎች እና ተርሚናሎች (${stops.length})"
                        : "Authorized Shelters & Terminals (${stops.length})",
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
                  isBus1 ? "Line 4 Express" : "Line 4B Local",
                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: lineAccent),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...List.generate(stops.length, (idx) {
            final stop = stops[idx];
            final String name = stop['name'].toString();
            final String displayName = (isAm && stop['nameAm'] != null) ? stop['nameAm'].toString() : name;
            final String lowerName = name.toLowerCase();

            final bool isDeparted = passedNames.contains(lowerName);
            final bool isApproaching = lowerName == approachingBase;
            final bool isRecommended = lowerName == nearestName;
            final bool isTerminal = stop['stopType'] == 'terminal';
            final bool hasShelter = stop['hasShelter'] == true;
            final String operatorName = (stop['operator'] ?? 'Anbessa City Bus').toString();

            Color dotColor = const Color(0xFF6366F1);
            String statusLabel = isAm ? "ቀጣይ" : "UPCOMING";
            Color badgeBg = const Color(0xFFEEF2FF);
            Color badgeText = const Color(0xFF4338CA);
            Color cardBg = const Color(0xFFF8FAFC);
            Color cardBorder = const Color(0xFFE2E8F0);
            Color titleColor = const Color(0xFF0F223A);

            if (isDeparted) {
              dotColor = const Color(0xFF10B981);
              statusLabel = isAm ? "✓ አልፏል" : "✓ DEPARTED";
              badgeBg = const Color(0xFFDCFCE7);
              badgeText = const Color(0xFF166534);
              cardBg = const Color(0xFFF0FDF4);
              cardBorder = const Color(0xFFBBF7D0);
              titleColor = const Color(0xFF065F46);
            } else if (isApproaching) {
              dotColor = const Color(0xFFF59E0B);
              final distM = isBus1 ? state.bus1DistanceToNextM : state.bus2DistanceToNextM;
              statusLabel = distM != null
                  ? (isAm ? "● እየቀረበ ($distMሜ)" : "● APPROACHING • ${distM}m")
                  : (isAm ? "● እየቀረበ" : "● APPROACHING");
              badgeBg = const Color(0xFFFEF3C7);
              badgeText = const Color(0xFFB45309);
              cardBg = const Color(0xFFFFFBEB);
              cardBorder = const Color(0xFFFCD34D);
            }

            final String facilityType = isTerminal
                ? (isAm ? "ዋና ተርሚናል" : "Major Terminal")
                : (hasShelter ? (isAm ? "ጥላ ያለው ፌርማታ" : "Covered Shelter") : (isAm ? "የተፈቀደ መቆሚያ" : "Authorized Bay"));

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
                                    isAm ? "★ ለእርስዎ ቅርብ" : "★ Nearest to you",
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
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: activeBusPos,
              initialZoom: 13.5,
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
                    final String label = (isAm && stop['nameAm'] != null)
                        ? stop['nameAm'].toString()
                        : stop['name'].toString();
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
                    width: 140,
                    height: 36,
                    child: Center(child: _buildBusPin("ANB-1042 (Line 4)", const Color(0xFF0284C7))),
                  ),

                  Marker(
                    point: state.bus2Location,
                    width: 140,
                    height: 36,
                    child: Center(child: _buildBusPin("ANB-1088 (Line 4B)", const Color(0xFFD97706))),
                  ),

                  Marker(
                    point: userPos,
                    width: 130,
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
                            isAm ? "📍 እርስዎ (YOU)" : "📍 YOU ARE HERE",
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
                      Text(
                        isBus1 ? "Line 4 Express (ANB-1042)" : "Line 4B Local (ANB-1088)",
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(
                        isAm ? "መገናኛ ➔ ሜክሲኮ • የቀጥታ ራዳር" : "Megenagna ➔ Mexico • Live Radar",
                        style: const TextStyle(color: Colors.white60, fontSize: 11),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.swap_horiz, color: Colors.cyanAccent),
                        tooltip: "Switch Route",
                        onPressed: () => state.selectBus(isBus1 ? "ANB-1088" : "ANB-1042"),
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
                ],
              ),
            ),
          ),

          Positioned(
            right: 16,
            top: 110,
            child: Column(
              children: [
                _buildMapFocusBtn(
                  label: "BOTH",
                  icon: Icons.zoom_out_map,
                  bgColor: const Color(0xFF10B981),
                  onTap: () => _fitBothInView(userPos, activeBusPos),
                ),
                const SizedBox(height: 8),
                _buildMapFocusBtn(
                  label: "BUS",
                  icon: Icons.directions_bus,
                  bgColor: const Color(0xFF0F223A),
                  onTap: () => _mapController.move(activeBusPos, 15.2),
                ),
                const SizedBox(height: 8),
                _buildMapFocusBtn(
                  label: "ME",
                  icon: Icons.my_location,
                  bgColor: const Color(0xFF2563EB),
                  onTap: () => _mapController.move(userPos, 15.2),
                ),
                const SizedBox(height: 12),
                _buildSmallMapBtn(Icons.add, () => _mapController.move(_mapController.camera.center, _mapController.camera.zoom + 1)),
                const SizedBox(height: 4),
                _buildSmallMapBtn(Icons.remove, () => _mapController.move(_mapController.camera.center, _mapController.camera.zoom - 1)),
              ],
            ),
          ),

          DraggableScrollableSheet(
            initialChildSize: 0.43,
            minChildSize: 0.25,
            maxChildSize: 0.86,
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(28), topRight: Radius.circular(28)),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 20, offset: Offset(0, -6))],
                ),
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 4.5,
                        decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(3)),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Center(
                      child: Text(
                        isAm ? "ዝርዝር መረጃ ለማየት ወደ ላይ ይሳቡ" : "Drag or scroll for detailed stop timeline & boarding QR",
                        style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B), fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 12),

                    _buildTransitAdvisoryHero(state, isAm),

                    const SizedBox(height: 14),

                    _buildSummaryBoard(state, isAm, isBus1),

                    const SizedBox(height: 14),

                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFF1F5F9), Color(0xFFE0F2FE)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFBAE6FD)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildMetricCol("${isBus1 ? state.bus1Eta : state.bus2Eta} MINS", isAm ? "የመድረሻ ጊዜ" : "ARRIVING IN", isBus1 ? const Color(0xFF0284C7) : const Color(0xFFD97706)),
                          Container(width: 1, height: 28, color: const Color(0xFFCBD5E1)),
                          _buildMetricCol("${busToUserKm.toStringAsFixed(1)} KM", isAm ? "ርቀት" : "DISTANCE", const Color(0xFF0F766E)),
                          Container(width: 1, height: 28, color: const Color(0xFFCBD5E1)),
                          _buildMetricCol("${(isBus1 ? state.bus1Speed : state.bus2Speed).toStringAsFixed(1)} km/h", isAm ? "ፍጥነት" : "SPEED", const Color(0xFF4338CA)),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    _buildDetailedTimeline(state, isAm, isBus1),

                    const SizedBox(height: 18),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F223A),
                          elevation: 3,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: () => _openQrScannerViewfinder(context, state, isAm),
                        icon: const Icon(Icons.qr_code_scanner, color: Colors.cyanAccent, size: 22),
                        label: Text(
                          isAm ? "አውቶቡስ ሲደርስ QR ኮድ ይቃኙ (5.00 ብር)" : "Scan Bus Door QR on Arrival (5.00 ETB)",
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13.5),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMapFocusBtn({required String label, required IconData icon, required Color bgColor, required VoidCallback onTap}) {
    return Container(
      width: 44,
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
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold)),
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

  Future<void> _openQrScannerViewfinder(BuildContext context, TransitState state, bool isAm) async {
    final TransitReceipt? receipt = await showModalBottomSheet<TransitReceipt?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _CameraScannerModal(state: state, isAm: isAm),
    );
    if (receipt != null && context.mounted) {
      _showTicketReceipt(context, receipt, isAm);
    }
  }

  void _showTicketReceipt(BuildContext hostContext, TransitReceipt r, bool isAm) {
    showDialog(
      context: hostContext,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.teal, size: 55),
            const SizedBox(height: 8),
            Text(isAm ? "የመሳፈሪያ ትኬት ደረሰኝ" : "Official Boarding Pass", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text(r.txId, style: const TextStyle(fontSize: 10, color: Colors.grey, fontFamily: 'monospace')),
            const Divider(height: 20),
            _receiptRow(isAm ? "ተሳፋሪ" : "Passenger", r.passengerName),
            _receiptRow(isAm ? "ብዛት" : "Riders", isAm ? "${r.passengerCount} ተሳፋሪ (በአንድ በር)" : "${r.passengerCount} ${r.passengerCount == 1 ? 'Rider' : 'Riders (Board Together)'}"),
            _receiptRow(isAm ? "አውቶቡስ" : "Bus ID", r.busId),
            _receiptRow(isAm ? "መስመር" : "Route", r.line),
            _receiptRow(isAm ? "የተሳፈሩበት" : "Boarding Stop", r.boardingStop),
            _receiptRow(isAm ? "የተከፈለው" : "Fare Paid", isAm ? "${r.amount.toStringAsFixed(2)} ብር (ቴሌብር)" : "${r.amount.toStringAsFixed(2)} ETB (Telebirr)"),
            _receiptRow(isAm ? "ሰዓት" : "Timestamp", r.time),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.qr_code_2, size: 85, color: Color(0xFF0F223A)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(isAm ? "እሺ" : "Done", style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _receiptRow(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(v, textAlign: TextAlign.right, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0F223A))),
          ),
        ],
      ),
    );
  }
}

// IN-APP CAMERA SCANNER
class _CameraScannerModal extends StatefulWidget {
  final TransitState state;
  final bool isAm;

  const _CameraScannerModal({required this.state, required this.isAm});

  @override
  State<_CameraScannerModal> createState() => _CameraScannerModalState();
}

class _CameraScannerModalState extends State<_CameraScannerModal> {
  bool isProcessing = false;
  int passengerCount = 1;
  String selectedSim = "SIM 1 (Ethio Telecom)";
  bool otpSent = false;
  String? modalError;

  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController(text: '+251 9');
  final TextEditingController _otpCtrl = TextEditingController();
  final TextEditingController _pinCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    setState(() => modalError = null);
    final code = await widget.state.requestOtpForPhone(_phoneCtrl.text, selectedSim);
    if (!mounted) return;
    if (code == null) {
      setState(() => modalError = widget.state.lastAuthError);
    } else {
      setState(() => otpSent = true);
    }
  }

  Future<void> _triggerScan() async {
    setState(() => modalError = null);

    if (!widget.state.isPassengerSignedIn) {
      if (!otpSent) {
        await _sendOtp();
        return;
      }
      final ok = await widget.state.verifyOtpAndRegister(
        name: _nameCtrl.text,
        phone: _phoneCtrl.text,
        simSlot: selectedSim,
        otp: _otpCtrl.text,
        pin: _pinCtrl.text,
      );
      if (!mounted) return;
      if (!ok) {
        setState(() => modalError = widget.state.lastAuthError ?? "Verification failed");
        return;
      }
    }

    final pinToVerify = _pinCtrl.text.trim();
    if (!RegExp(r'^\d{4}$').hasMatch(pinToVerify)) {
      setState(() => modalError = widget.isAm ? "ለመክፈል ባለ 4 አሃዝ PIN ያስገቡ" : "Enter your 4-digit Payment PIN to authorize fare");
      return;
    }

    setState(() => isProcessing = true);
    final receipt = await widget.state.scanAndPayOnboard(
      widget.state.selectedBusId,
      widget.state.nearestServingStopName,
      passengerCount: passengerCount,
      pin: pinToVerify,
    );
    if (!mounted) return;

    if (receipt != null) {
      Navigator.of(context).pop(receipt);
    } else {
      setState(() {
        isProcessing = false;
        modalError = widget.state.lastPaymentError ?? "Payment failed";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool signedIn = widget.state.isPassengerSignedIn;
    final double totalFare = passengerCount * 5.00;
    final sims = ["SIM 1 (Ethio Telecom)", "SIM 2 (Safaricom)"];

    return Container(
      height: MediaQuery.of(context).size.height * 0.90,
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(22, 20, 22, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.isAm ? "የአውቶቡስ QR ኮድ መቃኛ" : "Scan In-Bus QR Validator",
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.of(context).pop()),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              signedIn
                  ? "${widget.state.userName} • ${widget.state.userPhoneNumber} (${widget.state.selectedSimSlot})"
                  : (widget.isAm ? "SIM ምርጫ + OTP + የክፍያ PIN ማረጋገጫ" : "Select active SIM, verify via OTP & set 4-digit Payment PIN"),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.cyanAccent, fontSize: 11, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            if (modalError != null)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: const Color(0xFF7F1D1D),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.redAccent),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.white, size: 17),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(modalError!, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),

            if (!signedIn) ...[
              DropdownButtonFormField<String>(
                value: selectedSim,
                dropdownColor: const Color(0xFF1E293B),
                style: const TextStyle(color: Colors.white, fontSize: 12.5),
                decoration: InputDecoration(
                  labelText: widget.isAm ? "በስልኩ ውስጥ ያለው ሲም ካርድ" : "Active SIM in Device",
                  labelStyle: const TextStyle(color: Colors.white70),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white24)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.cyanAccent)),
                ),
                items: sims.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) {
                  if (v != null) setState(() => selectedSim = v);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _nameCtrl,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: InputDecoration(
                  labelText: widget.isAm ? "ሙሉ ስም" : "Your Full Name",
                  labelStyle: const TextStyle(color: Colors.white70),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white24)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.cyanAccent)),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: InputDecoration(
                        labelText: widget.isAm ? "የሲም ስልክ ቁጥር" : "Phone Number on SIM",
                        labelStyle: const TextStyle(color: Colors.white70),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white24)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.cyanAccent)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0284C7),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: _sendOtp,
                    child: Text(otpSent ? (widget.isAm ? "እንደገና ላክ" : "Resend") : (widget.isAm ? "OTP ላክ" : "Send OTP"), style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              if (widget.state.demoOtpCode != null) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(color: const Color(0xFF064E3B), borderRadius: BorderRadius.circular(9), border: Border.all(color: const Color(0xFF34D399))),
                  child: Text(
                    widget.isAm ? "የሙከራ ኤስኤምኤስ ($selectedSim)፡ OTP ኮድ = ${widget.state.demoOtpCode}" : "Simulated SMS ($selectedSim): OTP Code = ${widget.state.demoOtpCode}",
                    style: const TextStyle(color: Color(0xFFA7F3D0), fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
              if (otpSent) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: _otpCtrl,
                  maxLength: 4,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: InputDecoration(
                    labelText: widget.isAm ? "ባለ 4 አሃዝ OTP ኮድ" : "4-Digit OTP Code",
                    labelStyle: const TextStyle(color: Colors.white70),
                    counterStyle: const TextStyle(color: Colors.white54),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white24)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.cyanAccent)),
                  ),
                ),
              ],
              const SizedBox(height: 10),
            ],


            Container(
              width: 155,
              height: 155,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.cyanAccent, width: 3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Stack(
                children: [
                  Center(child: Icon(Icons.qr_code_2, size: 100, color: Colors.white.withOpacity(0.15))),
                  if (isProcessing)
                    const Center(child: CircularProgressIndicator(color: Colors.cyanAccent))
                  else
                    Align(
                      alignment: Alignment.center,
                      child: Container(
                        width: 135,
                        height: 3,
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          boxShadow: [BoxShadow(color: Colors.redAccent.withOpacity(0.8), blurRadius: 10)],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.isAm ? "አብረው የሚሳፈሩ ተሳፋሪዎች ብዛት (በአንድ በር):" : "Riders Boarding Together (1 QR • Same Door):",
              style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [1, 2, 3, 4].map((count) {
                final selected = passengerCount == count;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: InkWell(
                      onTap: () => setState(() => passengerCount = count),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: selected ? const Color(0xFF0284C7) : Colors.white10,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: selected ? Colors.cyanAccent : Colors.white24),
                        ),
                        child: Text(
                          "$count",
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            if (signedIn || otpSent) ...[
              TextField(
                controller: _pinCtrl,
                obscureText: true,
                maxLength: 4,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white, fontSize: 14, letterSpacing: 4),
                decoration: InputDecoration(
                  labelText: signedIn ? (widget.isAm ? "ለመክፈል ባለ 4 አሃዝ PIN ያስገቡ" : "Enter 4-Digit Payment PIN to Pay") : (widget.isAm ? "ባለ 4 አሃዝ የክፍያ PIN ይፍጠሩ" : "Create 4-Digit Payment PIN"),
                  labelStyle: const TextStyle(color: Colors.cyanAccent, fontSize: 12),
                  counterStyle: const TextStyle(color: Colors.white54),
                  prefixIcon: const Icon(Icons.lock_outline, color: Colors.cyanAccent),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white24)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.cyanAccent)),
                ),
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 10),
            Text(
              widget.isAm ? "አውቶቡስ፡ ${widget.state.selectedBusId} • ፌርማታ፡ ${widget.state.nearestServingStopName}" : "Target: ${widget.state.selectedBusId} • Stop: ${widget.state.nearestServingStopName}",
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.cyanAccent, fontSize: 11, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0284C7),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: isProcessing ? null : _triggerScan,
                icon: Icon(signedIn || otpSent ? Icons.lock_open : Icons.sms, color: Colors.white),
                label: Text(
                  (!signedIn && !otpSent)
                      ? (widget.isAm ? "ሲሙን ለማረጋገጥ OTP ላክ" : "Send OTP to Verify SIM")
                      : (widget.isAm
                          ? "በPIN አረጋግጠው ይክፈሉ (${totalFare.toStringAsFixed(2)} ብር)"
                          : "Verify PIN & Pay ${totalFare.toStringAsFixed(2)} ETB ($passengerCount ${passengerCount == 1 ? 'Rider' : 'Riders'})"),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}