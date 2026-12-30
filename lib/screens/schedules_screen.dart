import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transit_state.dart';
import '../widgets/language_selector.dart';

class SchedulesScreen extends StatelessWidget {
  const SchedulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TransitState>();

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F223A),
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(state.tr("Corridor Schedules", "የአውቶቡስ የጊዜ ሰሌዳ", "Sagantaa Yeroo Sararootaa"), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17)),
            Text(state.tr("Real-Time Headways", "የቀጥታ የመነሻ ሰዓት", "Yeroo Ka'umsaa Kallattii"), style: const TextStyle(color: Colors.white60, fontSize: 11)),
          ],
        ),
        actions: [
          Padding(padding: const EdgeInsets.only(right: 10), child: Center(child: LanguageSelectorChip(state: state))),
        ],
      ),
      body: ListView(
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
            badgeColor: const Color(0xFFD97706),
            badgeBg: const Color(0xFFFEF3C7),
          ),
          _buildScheduleCard(
            state: state,
            line: state.tr("Line 12 Sheger", "መስመር 12 ሸገር", "Sarara 12 Shagar"),
            route: state.tr("Bole Medhanealem ➔ Piassa", "ቦሌ መድኃኔዓለም ➔ ፒያሳ", "Boolee Madhaanii'alam ➔ Piyaassaa"),
            operatingHours: "06:15 AM - 09:00 PM",
            frequency: state.tr("Every 15 mins", "በየ 15 ደቂቃው", "Daq. 15 hunda"),
            nextDeparture: state.tr("7 mins", "7 ደቂቃ", "daq. 7"),
            badgeColor: const Color(0xFF0284C7),
            badgeBg: const Color(0xFFE0F2FE),
          ),
          _buildScheduleCard(
            state: state,
            line: state.tr("LRT East-West", "ቀላል ባቡር ምስራቅ-ምዕራብ", "Baabura Salphaa Baha-Dhihaa"),
            route: state.tr("Ayat Terminal ➔ Tor Hailoch", "አያት ተርሚናል ➔ ጦር ኃይሎች", "Ayaat ➔ Xoor Haayilooch"),
            operatingHours: "06:00 AM - 10:00 PM",
            frequency: state.tr("Every 10 mins", "በየ 10 ደቂቃው", "Daq. 10 hunda"),
            nextDeparture: state.tr("4 mins", "4 ደቂቃ", "daq. 4"),
            badgeColor: const Color(0xFF0F223A),
            badgeBg: Colors.grey.shade200,
          ),
          _buildScheduleCard(
            state: state,
            line: state.tr("Line 22 Anbessa", "መስመር 22 አንበሳ", "Sarara 22 Anbassaa"),
            route: state.tr("Shiromeda ➔ Stadium", "ሽሮሜዳ ➔ ስታዲየም", "Shiroomeedaa ➔ Istaadiyeemii"),
            operatingHours: "06:30 AM - 08:30 PM",
            frequency: state.tr("Every 20 mins", "በየ 20 ደቂቃው", "Daq. 20 hunda"),
            nextDeparture: state.tr("12 mins", "12 ደቂቃ", "daq. 12"),
            badgeColor: const Color(0xFFD97706),
            badgeBg: const Color(0xFFFEF3C7),
          ),
        ],
      ),
    );
  }

  Widget _buildDayHeader(TransitState state) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFF0F223A), borderRadius: BorderRadius.circular(16)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_today, color: Color(0xFF38BDF8), size: 18),
              const SizedBox(width: 10),
              Text(
                state.tr("Today's Schedule: Normal Weekday", "የዛሬው ሰሌዳ፡ መደበኛ የሥራ ቀን", "Sagantaa Har'aa: Guyyaa Hojii Idilee"),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ],
          ),
          Text(
            state.tr("18 Active Lines", "18 መስመሮች", "Sararoota 18"),
            style: const TextStyle(color: Color(0xFF34D399), fontSize: 11, fontWeight: FontWeight.bold),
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))],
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
          Text(route, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F223A))),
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