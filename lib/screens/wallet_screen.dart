import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transit_state.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController(text: "+251 9");
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _pinController = TextEditingController();
  String _selectedSim = "SIM 1 (Ethio Telecom)";
  bool _otpSent = false;
  int _selectedRiders = 1;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _requestOtp(TransitState state) async {
    final otp = await state.requestOtpForPhone(_phoneController.text, _selectedSim);
    if (!mounted) return;
    if (otp != null) {
      setState(() => _otpSent = true);
    }
  }

  Future<void> _completeRegistration(TransitState state) async {
    final ok = await state.verifyOtpAndRegister(
      name: _nameController.text,
      phone: _phoneController.text,
      simSlot: _selectedSim,
      otp: _otpController.text,
      pin: _pinController.text,
    );
    if (ok && mounted) {
      _otpController.clear();
      _pinController.clear();
      setState(() => _otpSent = false);
    }
  }

  Future<void> _promptPinAndPay(TransitState state, bool isAm) async {
    final TextEditingController payPinCtrl = TextEditingController();
    String? dialogError;

    await showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text(
            isAm ? "ባለ 4 አሃዝ የክፍያ PIN ያስገቡ" : "Enter 4-Digit Payment PIN",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isAm
                    ? "${(_selectedRiders * 5.00).toStringAsFixed(2)} ብር • $_selectedRiders ተሳፋሪ • ${state.selectedSimSlot}"
                    : "${(_selectedRiders * 5.00).toStringAsFixed(2)} ETB • $_selectedRiders ${_selectedRiders == 1 ? 'Rider' : 'Riders'} • ${state.selectedSimSlot}",
                style: const TextStyle(fontSize: 11.5, color: Color(0xFF0284C7), fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: payPinCtrl,
                obscureText: true,
                maxLength: 4,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: isAm ? "ባለ 4 አሃዝ PIN" : "4-Digit PIN",
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              if (dialogError != null)
                Text(dialogError!, style: const TextStyle(color: Colors.redAccent, fontSize: 11, fontWeight: FontWeight.bold)),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(dialogCtx).pop(), child: Text(isAm ? "ሰርዝ" : "Cancel")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F223A)),
              onPressed: () async {
                final receipt = await state.scanAndPayOnboard(
                  state.selectedBusId,
                  state.nearestServingStopName,
                  passengerCount: _selectedRiders,
                  pin: payPinCtrl.text,
                );
                if (receipt != null) {
                  if (dialogCtx.mounted) Navigator.of(dialogCtx).pop();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isAm
                              ? "ክፍያ ተረጋግጧል፡ ${receipt.txId} (${receipt.passengerCount} ተሳፋሪ • ${receipt.amount.toStringAsFixed(2)} ብር)"
                              : "Confirmed ${receipt.txId} (${receipt.passengerCount} rider(s) • ${receipt.amount.toStringAsFixed(2)} ETB)",
                        ),
                      ),
                    );
                  }
                } else {
                  setDialogState(() => dialogError = state.lastPaymentError ?? (isAm ? "ክፍያው አልተሳካም" : "Payment failed"));
                }
              },
              child: Text(isAm ? "አረጋግጥና ክፈል" : "Confirm & Pay", style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
    payPinCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TransitState>();
    final isAm = state.isAmharic;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F223A),
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(isAm ? "ዲጂታል ዋሌት እና ትኬት" : "Anbessa Digital Wallet", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            Text(
              state.isPassengerSignedIn
                  ? "${state.userName} • ${state.selectedSimSlot}"
                  : (isAm ? "ለክፍያ OTP እና ባለ 4 አሃዝ PIN ያስፈልጋል" : "OTP + 4-Digit PIN required for payments"),
              style: const TextStyle(color: Colors.cyanAccent, fontSize: 11, fontFamily: 'monospace'),
            ),
          ],
        ),
        actions: [
          Center(
            child: InkWell(
              onTap: () => state.toggleLanguage(),
              child: Container(
                margin: const EdgeInsets.only(right: 6),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                child: Text(isAm ? "EN" : "አማ", style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ),
          ),
          if (state.isPassengerSignedIn)
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.white70),
              tooltip: isAm ? "ውጣ" : "Sign Out",
              onPressed: () => state.signOutPassenger(),
            ),
        ],
      ),
      body: !state.isPassengerSignedIn
          ? _buildSignInView(state, isAm)
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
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
                          Text(isAm ? "የአንበሳ የጉዞ ካርድ" : "ANBESSA TRANSIT PASS", style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(color: Colors.teal.shade400, borderRadius: BorderRadius.circular(8)),
                            child: Row(
                              children: [
                                const Icon(Icons.verified_user, color: Colors.white, size: 10),
                                const SizedBox(width: 4),
                                Text(isAm ? "በOTP እና PIN የተጠበቀ" : "OTP + PIN PROTECTED", style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(isAm ? "ቀሪ የሂሳብ መጠን" : "Current Balance", style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      Text(
                        isAm ? "${state.walletBalance.toStringAsFixed(2)} ብር" : "${state.walletBalance.toStringAsFixed(2)} ETB",
                        style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 16),
                      Text("${state.userName} (${state.userPhoneNumber})", style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFF0284C7), width: 1.4),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isAm ? "አብረው የሚሳፈሩ ተሳፋሪዎች ብዛት (1 ትኬት • በአንድ በር)" : "Riders Boarding Together (1 Pass • Same Door)",
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [1, 2, 3, 4].map((count) {
                          final active = _selectedRiders == count;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: ChoiceChip(
                                label: Center(
                                  child: Text(isAm ? "$count ተሳፋሪ" : "$count ${count == 1 ? 'Rider' : 'Riders'}"),
                                ),
                                selected: active,
                                selectedColor: const Color(0xFF0284C7),
                                labelStyle: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: active ? Colors.white : const Color(0xFF0F223A),
                                ),
                                onSelected: (_) => setState(() => _selectedRiders = count),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: () => _promptPinAndPay(state, isAm),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(color: const Color(0xFFE0F2FE), borderRadius: BorderRadius.circular(12)),
                              child: const Icon(Icons.lock_person, color: Color(0xFF0284C7), size: 26),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(isAm ? "በPIN አረጋግጠው ይክፈሉ" : "Pay with 4-Digit PIN", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F223A))),
                                  const SizedBox(height: 2),
                                  Text(
                                    isAm
                                        ? "${(_selectedRiders * 5.00).toStringAsFixed(2)} ብር • $_selectedRiders ተሳፋሪ • ቀጥታ ይመዘገባል"
                                        : "${(_selectedRiders * 5.00).toStringAsFixed(2)} ETB • $_selectedRiders ${_selectedRiders == 1 ? 'Passenger' : 'Passengers'} • Syncs Live",
                                    style: const TextStyle(fontSize: 11, color: Color(0xFF0284C7), fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios, size: 14, color: Color(0xFF0284C7)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(isAm ? "የቅርብ ጊዜ ጉዞዎች እና ደረሰኞች" : "Recent Trips & Digital Receipts", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F223A))),
                    Text(isAm ? "${state.tripHistory.length} ጉዞዎች" : "${state.tripHistory.length} Trips", style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 10),

                ...state.tripHistory.map((receipt) => _buildReceiptCard(context, receipt, isAm)),
              ],
            ),
    );
  }

  Widget _buildSignInView(TransitState state, bool isAm) {
    final sims = ["SIM 1 (Ethio Telecom)", "SIM 2 (Safaricom)"];
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.sim_card_outlined, color: Color(0xFF0284C7), size: 24),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isAm ? "የሲም ስልክ ያረጋግጡ እና የክፍያ PIN ይፍጠሩ" : "Verify SIM Phone & Set Payment PIN",
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0F223A)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                isAm
                    ? "ቀጥታ ካርታ ያለመግቢያ ይሰራል። ለክፍያ ግን በስልኩ ውስጥ ያለውን ሲም ይምረጡ፣ በOTP ያረጋግጡ፣ እና ባለ 4 አሃዝ PIN ይፍጠሩ።"
                    : "Live tracking works in Guest Mode. For payments, select the active SIM inside your device, verify via SMS OTP, and set a 4-digit Payment PIN.",
                style: const TextStyle(fontSize: 12, height: 1.4, color: Color(0xFF475569)),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _selectedSim,
                decoration: InputDecoration(
                  labelText: isAm ? "በስልኩ ውስጥ ያለው ሲም ካርድ" : "Active Device SIM Slot",
                  prefixIcon: const Icon(Icons.sim_card),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: sims.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 13)))).toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedSim = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: isAm ? "ሙሉ ስም" : "Full Name",
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: isAm ? "የሲም ስልክ ቁጥር ($_selectedSim)" : "Phone Number on $_selectedSim",
                        prefixIcon: const Icon(Icons.phone_android),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0284C7),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => _requestOtp(state),
                    child: Text(
                      _otpSent ? (isAm ? "እንደገና ላክ" : "Resend") : (isAm ? "OTP ላክ" : "Send OTP"),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                ],
              ),
              if (state.demoOtpCode != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: const Color(0xFFECFDF5), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFF6EE7B7))),
                  child: Text(
                    isAm
                        ? "የሙከራ ኤስኤምኤስ ወደ ${_phoneController.text} ($_selectedSim)፡ የአንበሳ OTP ኮድዎ ${state.demoOtpCode} ነው"
                        : "Simulated SMS to ${_phoneController.text} ($_selectedSim): Your Anbessa OTP is ${state.demoOtpCode}",
                    style: const TextStyle(fontSize: 11.5, color: Color(0xFF065F46), fontWeight: FontWeight.bold),
                  ),
                ),
              ],
              if (_otpSent) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _otpController,
                  maxLength: 4,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: isAm ? "ባለ 4 አሃዝ OTP ኮድ" : "4-Digit OTP Code",
                    prefixIcon: const Icon(Icons.sms_outlined),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _pinController,
                  obscureText: true,
                  maxLength: 4,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: isAm ? "ባለ 4 አሃዝ የክፍያ PIN ይፍጠሩ" : "Create 4-Digit Payment PIN",
                    prefixIcon: const Icon(Icons.lock_outline),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
              if (state.lastAuthError != null) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: const Color(0xFFFEF2F2), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFFCA5A5))),
                  child: Text(state.lastAuthError!, style: const TextStyle(color: Color(0xFFB91C1C), fontSize: 11.5, fontWeight: FontWeight.bold)),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F223A),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _otpSent ? () => _completeRegistration(state) : () => _requestOtp(state),
                  icon: const Icon(Icons.verified_user, color: Colors.cyanAccent),
                  label: Text(
                    _otpSent
                        ? (isAm ? "OTP አረጋግጠው ዋሌቱን ይክፈቱ" : "Verify OTP & Activate Wallet")
                        : (isAm ? "የማረጋገጫ OTP ላክ" : "Send Verification OTP"),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReceiptCard(BuildContext context, TransitReceipt receipt, bool isAm) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.receipt_long, color: Color(0xFFEA580C), size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isAm
                            ? "${receipt.line} (${receipt.passengerCount} ተሳፋሪ)"
                            : "${receipt.line} (${receipt.passengerCount} ${receipt.passengerCount == 1 ? 'Rider' : 'Riders'})",
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0F223A)),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isAm ? "${receipt.boardingStop} ➔ ሜክሲኮ" : "${receipt.boardingStop} ➔ Mexico",
                        style: const TextStyle(fontSize: 10.5, color: Colors.grey),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text("${receipt.txId} • ${receipt.passengerName} • ${receipt.time}", style: const TextStyle(fontSize: 9.5, color: Colors.grey, fontFamily: 'monospace'), overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                isAm ? "-${receipt.amount.toStringAsFixed(2)} ብር" : "-${receipt.amount.toStringAsFixed(2)} ETB",
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: Colors.redAccent),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(4)),
                child: Text(isAm ? "ተረጋግጧል" : "VALIDATED", style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.green)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}