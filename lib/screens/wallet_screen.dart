import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transit_state.dart';
import '../widgets/language_selector.dart';
import '../widgets/addis_backdrop.dart';
import 'qr_boarding_scanner.dart';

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

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TransitState>();
    final isAm = state.isAmharic;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B162C),
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              state.tr("Anbessa Digital Wallet", "ዲጂታል ዋሌት እና ትኬት", "Boorsaa Diijitaalaa Anbassaa"),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              state.isPassengerSignedIn
                  ? "${state.userName} • ${state.selectedSimSlot}"
                  : state.tr("OTP + 4-Digit PIN required for payments", "ለክፍያ OTP እና ባለ 4 አሃዝ PIN ያስፈልጋል", "Kaffaltiif OTP fi PIN dijiitii 4 barbaachisa"),
              style: const TextStyle(color: Color(0xFFFBBF24), fontSize: 11, fontFamily: 'monospace'),
            ),
          ],
        ),
        actions: [
          Padding(padding: const EdgeInsets.only(right: 6), child: Center(child: LanguageSelectorChip(state: state))),
          if (state.isPassengerSignedIn)
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.white70),
              tooltip: state.tr("Sign Out", "ውጣ", "Ba'i"),
              onPressed: () => state.signOutPassenger(),
            ),
        ],
      ),
      body: AddisBackdrop(
        child: !state.isPassengerSignedIn
            ? _buildSignInView(state)
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xCC7F1D1D), Color(0xD4991B1B), Color(0xCCB91C1C)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFFEAB308).withOpacity(0.5)),
                      boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 14, offset: Offset(0, 6))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              state.tr("ANBESSA TRANSIT PASS", "የአንበሳ የጉዞ ካርድ", "KAARDII GEEJJIBAA ANBASSAA"),
                              style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(color: const Color(0xFFEAB308), borderRadius: BorderRadius.circular(8)),
                              child: Row(
                                children: [
                                  const Icon(Icons.verified_user, color: Color(0xFF0F172A), size: 10),
                                  const SizedBox(width: 4),
                                  Text(
                                    state.tr("OTP + PIN PROTECTED", "በOTP እና PIN የተጠበቀ", "OTP fi PIN'n EEGAMA"),
                                    style: const TextStyle(color: Color(0xFF0F172A), fontSize: 9, fontWeight: FontWeight.w900),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text(state.tr("Current Balance", "ቀሪ የሂሳብ መጠን", "Haftee Herregaa"), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        Text(
                          state.tr("${state.walletBalance.toStringAsFixed(2)} ETB", "${state.walletBalance.toStringAsFixed(2)} ብር", "Qarshii ${state.walletBalance.toStringAsFixed(2)}"),
                          style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text("${state.userName} (${state.userPhoneNumber})", style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold)),
                            ),
                            InkWell(
                              onTap: () async {
                                final ok = await state.topUpWallet(100.0);
                                if (ok && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(state.tr("Topped up +100.00 ETB on server!", "100.00 ብር ተጨምሯል!", "Qarshii 100.00 dabalamanii jiru!")),
                                    ),
                                  );
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                                child: Text(
                                  state.tr("+100 ETB Top Up", "+100 ብር ጨምር", "+Qar. 100 Dabali"),
                                  style: const TextStyle(color: Color(0xFFB91C1C), fontWeight: FontWeight.bold, fontSize: 11),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  InkWell(
                    onTap: () => openMandatoryQrBoardingFlow(context, state, isAm),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.87),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFEAB308), width: 1.5),
                        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8)],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: const Color(0xFFFEE2E2), borderRadius: BorderRadius.circular(12)),
                            child: const Icon(Icons.qr_code_scanner, color: Color(0xFFB91C1C), size: 28),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.tr("Scan Bus Door QR to Board & Pay", "በአውቶቡስ በር QR ኮድ ቃኝተው ይክፈሉ", "QR Balbala Awtoobisii Skaanii Godhaa Kaffalaa"),
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: Color(0xFF0F172A)),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  state.tr(
                                    "Mandatory Bus QR verification • 5.00 ETB/Rider • PIN protected",
                                    "የአውቶቡሱን በር QR መቃኘት ግዴታ ነው • 5.00 ብር/ተሳፋሪ",
                                    "QR balbalaa skaanii gochuun dirqama • Qar. 5.00/Nama",
                                  ),
                                  style: const TextStyle(fontSize: 11, color: Color(0xFFB91C1C), fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios, size: 14, color: Color(0xFFB91C1C)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        state.tr("Recent Trips & Digital Receipts", "የቅርብ ጊዜ ጉዞዎች እና ደረሰኞች", "Imalawwan Dhiyoo fi Nagaheewwan"),
                        style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: Colors.white),
                      ),
                      Text(
                        state.tr("${state.tripHistory.length} Trips", "${state.tripHistory.length} ጉዞዎች", "Imala ${state.tripHistory.length}"),
                        style: const TextStyle(fontSize: 11, color: Color(0xFFFDE68A), fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  ...state.tripHistory.map((receipt) => _buildReceiptCard(context, state, receipt)),
                ],
              ),
      ),
    );
  }

  Widget _buildSignInView(TransitState state) {
    final sims = ["SIM 1 (Ethio Telecom)", "SIM 2 (Safaricom)"];
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.87),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFDE68A)),
            boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 12)],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.sim_card_outlined, color: Color(0xFFB91C1C), size: 24),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      state.tr("Verify SIM Phone & Set Payment PIN", "የሲም ስልክ ያረጋግጡ እና የክፍያ PIN ይፍጠሩ", "Lakkoofsa SIM Mirkaneessaa PIN Uumaa"),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                state.tr(
                  "Live tracking works in Guest Mode. For payments, select the active SIM inside your device, verify via SMS OTP, and set a 4-digit Payment PIN.",
                  "ቀጥታ ካርታ ያለመግቢያ ይሰራል። ለክፍያ ግን በስልኩ ውስጥ ያለውን ሲም ይምረጡ፣ በOTP ያረጋግጡ፣ እና ባለ 4 አሃዝ PIN ይፍጠሩ።",
                  "Kaartaa kallattii galmaa'uu malee ni hojjeta. Kaffaltiif SIM bilbila keessaa filadhaa, OTP'n mirkaneessaa, PIN dijiitii 4 uumaa.",
                ),
                style: const TextStyle(fontSize: 12, height: 1.4, color: Color(0xFF475569)),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _selectedSim,
                decoration: InputDecoration(
                  labelText: state.tr("Active Device SIM Slot", "በስልኩ ውስጥ ያለው ሲም ካርድ", "SIM Bilbila Keessaa"),
                  prefixIcon: const Icon(Icons.sim_card, color: Color(0xFFB91C1C)),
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
                  labelText: state.tr("Full Name", "ሙሉ ስም", "Maqaa Guutuu"),
                  prefixIcon: const Icon(Icons.person_outline, color: Color(0xFFB91C1C)),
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
                        labelText: state.tr("Phone Number on $_selectedSim", "የሲም ስልክ ቁጥር ($_selectedSim)", "Lakkoofsa Bilbilaa ($_selectedSim)"),
                        prefixIcon: const Icon(Icons.phone_android, color: Color(0xFFB91C1C)),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD97706),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => _requestOtp(state),
                    child: Text(
                      _otpSent ? state.tr("Resend", "እንደገና ላክ", "Irra Deebi'i") : state.tr("Send OTP", "OTP ላክ", "OTP Ergi"),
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
                    state.tr(
                      "Simulated SMS to ${_phoneController.text} ($_selectedSim): Your Anbessa OTP is ${state.demoOtpCode}",
                      "የሙከራ ኤስኤምኤስ ወደ ${_phoneController.text} ($_selectedSim)፡ የአንበሳ OTP ኮድዎ ${state.demoOtpCode} ነው",
                      "SMS Yaalii gara ${_phoneController.text} ($_selectedSim): Koodiin OTP ${state.demoOtpCode} dha",
                    ),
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
                    labelText: state.tr("4-Digit OTP Code", "ባለ 4 አሃዝ OTP ኮድ", "Koodii OTP dijiitii 4"),
                    prefixIcon: const Icon(Icons.sms_outlined, color: Color(0xFFB91C1C)),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _pinController,
                  obscureText: true,
                  autofillHints: const <String>[],
                  enableSuggestions: false,
                  autocorrect: false,
                  maxLength: 4,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: state.tr("Create 4-Digit Payment PIN", "ባለ 4 አሃዝ የክፍያ PIN ይፍጠሩ", "PIN kaffaltii dijiitii 4 uumaa"),
                    prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFFB91C1C)),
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
                    backgroundColor: const Color(0xFFB91C1C),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _otpSent ? () => _completeRegistration(state) : () => _requestOtp(state),
                  icon: const Icon(Icons.verified_user, color: Color(0xFFFDE68A)),
                  label: Text(
                    _otpSent
                        ? state.tr("Verify OTP & Activate Wallet", "OTP አረጋግጠው ዋሌቱን ይክፈቱ", "OTP Mirkaneessaa Boorsaa Banaa")
                        : state.tr("Send Verification OTP", "የማረጋገጫ OTP ላክ", "OTP Mirkaneessaa Ergi"),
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

  Widget _buildReceiptCard(BuildContext context, TransitState state, TransitReceipt receipt) {
    final lineLabel = receipt.busId == 'ANB-1088'
        ? state.tr("Line 4B Anbessa Local", "መስመር 4B አንበሳ ሎካል", "Sarara 4B Anbassaa Naannoo")
        : state.tr("Line 4 Anbessa Express", "መስመር 4 አንበሳ ኤክስፕረስ", "Sarara 4 Anbassaa Ariifataa");

    return InkWell(
      onTap: () => showOfficialBoardingPassDialog(context, state, receipt),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.87),
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6)],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.qr_code_2, color: Color(0xFFB91C1C), size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.tr(
                            "$lineLabel (${receipt.passengerCount} ${receipt.passengerCount == 1 ? 'Rider' : 'Riders'})",
                            "$lineLabel (${receipt.passengerCount} ተሳፋሪ)",
                            "$lineLabel (Imalaa ${receipt.passengerCount})",
                          ),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0F172A)),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "${state.localizedStopName(receipt.boardingStop)} ➔ ${state.localizedStopName(receipt.destination)}",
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
                  state.tr("-${receipt.amount.toStringAsFixed(2)} ETB", "-${receipt.amount.toStringAsFixed(2)} ብር", "-Qar. ${receipt.amount.toStringAsFixed(2)}"),
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: Color(0xFFB91C1C)),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(4)),
                  child: Text(state.tr("VALIDATED", "ተረጋግጧል", "MIRKANA'EERA"), style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.green)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}