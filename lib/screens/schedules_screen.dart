import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transit_state.dart';
import '../widgets/language_selector.dart';
import '../widgets/addis_backdrop.dart';

class SchedulesScreen extends StatelessWidget {
  const SchedulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TransitState>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B162C),
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(state.tr("Corridor Schedules", "የአውቶቡስ የጊዜ ሰሌዳ", "Sagantaa Yeroo Sararootaa"), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17)),
            Text(state.tr("Real-Time Headways", "የቀጥታ የመነሻ ሰዓት", "Yeroo Ka'umsaa Kallattii"), style: const TextStyle(color: Color(0xFFFBBF24), fontSize: 11)),
          ],
        ),
        actions: [
          Padding(padding: const EdgeInsets.only(right: 10), child: Center(child: LanguageSelectorChip(state: state))),
        ],
      ),
      body: AddisBackdrop(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildDayHeader(state),
            const SizedBox(height: 14),
            _buildScheduleCard(
              state: state,
              line: state.tr("Line 4 Anbessa", "መስመር 4 አንበሳ", "Sarara 4 Anbassaa"),
              route: state.tr("Megenagna ➔ Mexico Square", "መገናኛ ➔ ሜክሲኮ አደባባይ", "Maganaanyaa ➔ Addabaabayii Meeksikoo"),
              operatingHours: "06:00 AM - 09:30 PM",
              frequency: state.tr("Every 8-12 mins", "በየ 8-12 ደቂቃው", "Daq. 8-12 hunda"),
              nextDeparture: state.tr("3 mins", "3 ደቂቃ", "daq. 3"),
              badgeColor: const Color(0xFFB91C1C),
              badgeBg: const Color(0xFFFEE2E2),
            ),
            _buildScheduleCard(
              state: state,
              line: state.tr("Line 4B Anbessa", "መስመር 4B አንበሳ", "Sarara 4B Anbassaa"),
              route: state.tr("Megenagna ➔ Urael ➔ Mexico", "መገናኛ ➔ ኡራኤል ➔ ሜክሲኮ", "Maganaanyaa ➔ Uraa'el ➔ Meeksikoo"),
              operatingHours: "06:15 AM - 09:00 PM",
              frequency: state.tr("Every 12-15 mins", "በየ 12-15 ደቂቃው", "Daq. 12-15 hunda"),
              nextDeparture: state.tr("7 mins", "7 ደቂቃ", "daq. 7"),
              badgeColor: const Color(0xFFB45309),
              badgeBg: const Color(0xFFFEF3C7),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayHeader(TransitState state) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xE67F1D1D), Color(0xE6B91C1C)]),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEAB308).withOpacity(0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_today, color: Color(0xFFFDE68A), size: 18),
              const SizedBox(width: 10),
              Text(
                state.tr("Today's Schedule: Normal Weekday", "የዛሬው ሰሌዳ፡ መደበኛ የሥራ ቀን", "Sagantaa Har'aa: Guyyaa Hojii Idilee"),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ],
          ),
          Text(
            state.tr("2 Pilot Lines", "2 የሙከራ መስመሮች", "Sararoota 2"),
            style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleCard({
    required TransitState state,
    required String line,
    required String route,
    required String operatingHours,
    required String frequency,
    required String nextDeparture,
    required Color badgeColor,
    required Color badgeBg,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.87),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(8)),
                child: Text(line, style: TextStyle(color: badgeColor, fontWeight: FontWeight.bold, fontSize: 12)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFD1FAE5), borderRadius: BorderRadius.circular(8)),
                child: Text(
                  state.tr("Next: in $nextDeparture", "ቀጣይ፡ በ$nextDeparture ውስጥ", "Itti aanu: $nextDeparture keessatti"),
                  style: TextStyle(color: Colors.green.shade800, fontWeight: FontWeight.bold, fontSize: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(route, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A))),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.access_time, size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(operatingHours, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                ],
              ),
              Row(
                children: [
                  const Icon(Icons.repeat, size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(frequency, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}