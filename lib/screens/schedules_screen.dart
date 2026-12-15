import 'package:flutter/material.dart';

class SchedulesScreen extends StatelessWidget {
  const SchedulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F223A),
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Corridor Schedules", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17)),
            Text("የአውቶቡስ የጊዜ ሰሌዳ • Real-Time Headways", style: TextStyle(color: Colors.white60, fontSize: 11)),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildDayHeader(),
          const SizedBox(height: 14),
          _buildScheduleCard(
            line: "Line 4 Anbessa",
            route: "Megenagna ➔ Mexico Square",
            operatingHours: "06:00 AM - 09:30 PM",
            frequency: "Every 8-12 mins",
            nextDeparture: "3 mins",
            badgeColor: const Color(0xFFD97706),
            badgeBg: const Color(0xFFFEF3C7),
          ),
          _buildScheduleCard(
            line: "Line 12 Sheger",
            route: "Bole Medhanealem ➔ Piassa",
            operatingHours: "06:15 AM - 09:00 PM",
            frequency: "Every 15 mins",
            nextDeparture: "7 mins",
            badgeColor: const Color(0xFF0284C7),
            badgeBg: const Color(0xFFE0F2FE),
          ),
          _buildScheduleCard(
            line: "LRT East-West",
            route: "Ayat Terminal ➔ Tor Hailoch",
            operatingHours: "06:00 AM - 10:00 PM",
            frequency: "Every 10 mins",
            nextDeparture: "4 mins",
            badgeColor: const Color(0xFF0F223A),
            badgeBg: Colors.grey.shade200,
          ),
          _buildScheduleCard(
            line: "Line 22 Anbessa",
            route: "Shiromeda ➔ Stadium",
            operatingHours: "06:30 AM - 08:30 PM",
            frequency: "Every 20 mins",
            nextDeparture: "12 mins",
            badgeColor: const Color(0xFFD97706),
            badgeBg: const Color(0xFFFEF3C7),
          ),
        ],
      ),
    );
  }

  Widget _buildDayHeader() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0F223A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.calendar_today, color: Color(0xFF38BDF8), size: 18),
              SizedBox(width: 10),
              Text("Today's Schedule: Normal Weekday", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
            ],
          ),
          Text("18 Active Lines", style: TextStyle(color: Color(0xFF34D399), fontSize: 11, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildScheduleCard({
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
                child: Text("Next: in $nextDeparture", style: TextStyle(color: Colors.green.shade800, fontWeight: FontWeight.bold, fontSize: 11)),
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