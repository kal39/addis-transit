import 'package:flutter/material.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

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
            Text("Transit Pass & Wallet", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17)),
            Text("ዲጂታል የትራንስፖርት ክፍያ • Telebirr & CBE", style: TextStyle(color: Colors.white60, fontSize: 11)),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Digital Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F223A), Color(0xFF0284C7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, 6))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("ADDIS TRANSIT PASS", style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(8)),
                      child: const Text("ACTIVE", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text("Current Balance", style: TextStyle(color: Colors.white70, fontSize: 12)),
                const Text("184.50 ETB", style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Linked: Telebirr (09•• •• 42)", style: TextStyle(color: Colors.white70, fontSize: 11)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                      child: const Text("+ Top Up", style: TextStyle(color: Color(0xFF0F223A), fontWeight: FontWeight.bold, fontSize: 11)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Tap to Pay QR Box
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
            ),
            child: Column(
              children: [
                const Text("Tap-To-Ride QR Pass", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F223A))),
                const SizedBox(height: 4),
                const Text("Scan at Anbessa/Sheger bus entrance validator", style: TextStyle(fontSize: 11, color: Colors.grey)),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300, width: 2), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.qr_code_2, size: 140, color: Color(0xFF0F223A)),
                ),
                const SizedBox(height: 12),
                const Text("Fare: 5.00 - 7.00 ETB per trip", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0284C7))),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Recent Trips
          const Text("Recent Transit Trips", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F223A))),
          const SizedBox(height: 10),
          _buildTripHistory("Line 4 Anbessa • Gate 2", "Megenagna ➔ Mexico", "Today, 08:24 AM", "-5.00 ETB"),
          _buildTripHistory("Line 12 Sheger Express", "Bole ➔ Piassa", "Yesterday, 05:40 PM", "-7.50 ETB"),
          _buildTripHistory("LRT East-West", "Ayat ➔ Stadium", "Nov 4, 09:15 AM", "-10.00 ETB"),
        ],
      ),
    );
  }

  Widget _buildTripHistory(String line, String route, String date, String amount) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.directions_bus, size: 20, color: Color(0xFF0F223A)),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(line, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0F223A))),
                  Text(route, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  Text(date, style: const TextStyle(fontSize: 9, color: Colors.grey)),
                ],
              ),
            ],
          ),
          Text(amount, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.redAccent)),
        ],
      ),
    );
  }
}