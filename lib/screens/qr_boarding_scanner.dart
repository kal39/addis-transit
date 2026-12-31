import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/transit_state.dart';

Future<void> openMandatoryQrBoardingFlow(
  BuildContext hostContext,
  TransitState state,
  bool isAm,
) async {
  final TransitReceipt? receipt = await showModalBottomSheet<TransitReceipt?>(
    context: hostContext,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _MandatoryQrBoardingModal(state: state),
  );
  if (receipt != null && hostContext.mounted) {
    showOfficialBoardingPassDialog(hostContext, state, receipt);
  }
}

void showOfficialBoardingPassDialog(
  BuildContext hostContext,
  TransitState state,
  TransitReceipt r,
) {
  final lineLabel = r.busId == 'ANB-1088'
      ? state.tr("Line 4B Anbessa Local", "መስመር 4B አንበሳ ሎካል", "Sarara 4B Anbassaa Naannoo")
      : state.tr("Line 4 Anbessa Express", "መስመር 4 አንበሳ ኤክስፕረስ", "Sarara 4 Anbassaa Ariifataa");

  showDialog(
    context: hostContext,
    barrierDismissible: true,
    builder: (dialogCtx) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      backgroundColor: Colors.white,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle, color: Colors.teal, size: 52),
              const SizedBox(height: 8),
              Text(
                state.tr("Official Boarding Pass", "የመሳፈሪያ ትኬት ደረሰኝ", "Waraqaa Seensaa Seera Qabeessa"),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Color(0xFF0F223A)),
              ),
              const SizedBox(height: 2),
              Text(r.txId, style: const TextStyle(fontSize: 10.5, color: Colors.grey, fontFamily: 'monospace')),
              const Divider(height: 22),
              _receiptRow(state.tr("Passenger", "ተሳፋሪ", "Imalaa"), r.passengerName),
              _receiptRow(
                state.tr("Riders", "ብዛት", "Baay'ina"),
                state.tr(
                  "${r.passengerCount} ${r.passengerCount == 1 ? 'Rider' : 'Riders (Board Together)'}",
                  "${r.passengerCount} ተሳፋሪ (በአንድ በር)",
                  "Imalaa ${r.passengerCount} (Karra tokko)",
                ),
              ),
              _receiptRow(state.tr("Bus ID", "አውቶቡስ", "Lakk. Baasii"), r.busId),
              _receiptRow(state.tr("Route", "መስመር", "Sarara"), lineLabel),
              _receiptRow(state.tr("Boarding Stop", "የተሳፈሩበት", "Buufata"), state.localizedStopName(r.boardingStop)),
              _receiptRow(
                state.tr("Fare Paid", "የተከፈለው", "Kaffaltii"),
                state.tr(
                  "${r.amount.toStringAsFixed(2)} ETB (Telebirr)",
                  "${r.amount.toStringAsFixed(2)} ብር (ቴሌብር)",
                  "Qarshii ${r.amount.toStringAsFixed(2)} (Telebirr)",
                ),
              ),
              _receiptRow(state.tr("Timestamp", "ሰዓት", "Yeroo"), r.time),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SizedBox(
                  width: 120,
                  height: 120,
                  child: CustomPaint(
                    size: const Size(120, 120),
                    painter: QrPainter(data: r.qrCode, version: QrVersions.auto, gapless: true),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFFB91C1C),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                  child: Text(state.tr("Done", "እሺ", "Tole"), style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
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
          child: Text(
            v,
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0F223A)),
          ),
        ),
      ],
    ),
  );
}

class _MandatoryQrBoardingModal extends StatefulWidget {
  final TransitState state;

  const _MandatoryQrBoardingModal({required this.state});

  @override
  State<_MandatoryQrBoardingModal> createState() => _MandatoryQrBoardingModalState();
}

class _MandatoryQrBoardingModalState extends State<_MandatoryQrBoardingModal> {
  final MobileScannerController _scannerController = MobileScannerController(detectionSpeed: DetectionSpeed.noDuplicates);

  String? scannedBusId;
  bool showManualCodeBox = false;
  bool isProcessing = false;
  int passengerCount = 1;
  String selectedSim = "SIM 1 (Ethio Telecom)";
  bool otpSent = false;
  String? modalError;

  final TextEditingController _busCodeCtrl = TextEditingController();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController(text: '+251 9');
  final TextEditingController _otpCtrl = TextEditingController();
  final TextEditingController _pinCtrl = TextEditingController();

  @override
  void dispose() {
    _scannerController.dispose();
    _busCodeCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  String? _parseBusIdFromQr(String raw) {
    final upper = raw.trim().toUpperCase();
    if (upper == 'ANBESSA-BUS:ANB-1042' || upper == 'ANB-1042') return 'ANB-1042';
    if (upper == 'ANBESSA-BUS:ANB-1088' || upper == 'ANB-1088') return 'ANB-1088';
    return null;
  }

  Future<void> _acceptScannedBus(String rawPayload) async {
    final s = widget.state;
    final parsed = _parseBusIdFromQr(rawPayload);
    if (parsed == null) {
      setState(() {
        modalError = s.tr(
          "Invalid QR code. Please scan an official Anbessa Bus Door QR (ANB-1042 or ANB-1088).",
          "ትክክለኛ ያልሆነ QR ኮድ ነው። እባክዎ የአንበሳ አውቶቡስ በር QR (ANB-1042 ወይም ANB-1088) ይቃኙ።",
          "Koodiin QR sirrii miti. QR balbala awtoobisii Anbassaa (ANB-1042 ykn ANB-1088) skaanii godhaa.",
        );
      });
      return;
    }

    s.selectBus(parsed);
    try {
      await _scannerController.stop();
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      scannedBusId = parsed;
      modalError = null;
    });
  }

  Future<void> _rescanBusQr() async {
    setState(() {
      scannedBusId = null;
      modalError = null;
    });
    try {
      await _scannerController.start();
    } catch (_) {}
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

  Future<void> _triggerPay() async {
    final s = widget.state;
    setState(() => modalError = null);

    if (scannedBusId == null) {
      setState(() {
        modalError = s.tr(
          "Mandatory step: scan the Bus Door QR code first before paying.",
          "ለመክፈል መጀመሪያ የአውቶቡሱን በር QR ኮድ መቃኘት ግዴታ ነው።",
          "Kaffaluun dura QR balbala awtoobisii skaanii gochuun dirqama.",
        );
      });
      return;
    }

    if (!s.isPassengerSignedIn) {
      if (!otpSent) {
        await _sendOtp();
        return;
      }
      final ok = await s.verifyOtpAndRegister(
        name: _nameCtrl.text,
        phone: _phoneCtrl.text,
        simSlot: selectedSim,
        otp: _otpCtrl.text,
        pin: _pinCtrl.text,
      );
      if (!mounted) return;
      if (!ok) {
        setState(() => modalError = s.lastAuthError ?? s.tr("Verification failed", "ማረጋገጫው አልተሳካም", "Mirkaneessuun hin milkoofne"));
        return;
      }
    }

    final pinToVerify = _pinCtrl.text.trim();
    _pinCtrl.clear();
    if (!RegExp(r'^\d{4}$').hasMatch(pinToVerify)) {
      setState(() => modalError = s.tr("Enter your 4-digit Payment PIN to authorize fare", "ለመክፈል ባለ 4 አሃዝ PIN ያስገቡ", "Kaffaluuf PIN dijiitii 4 galchaa"));
      return;
    }

    setState(() => isProcessing = true);
    final receipt = await s.scanAndPayOnboard(
      scannedBusId!,
      s.nearestServingStopName,
      passengerCount: passengerCount,
      pin: pinToVerify,
    );
    if (!mounted) return;

    if (receipt != null) {
      Navigator.of(context).pop(receipt);
    } else {
      setState(() {
        isProcessing = false;
        modalError = s.lastPaymentError ?? s.tr("Payment failed", "ክፍያው አልተሳካም", "Kaffaltiin hin milkoofne");
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final bool signedIn = s.isPassengerSignedIn;
    final double totalFare = passengerCount * 5.00;
    final sims = ["SIM 1 (Ethio Telecom)", "SIM 2 (Safaricom)"];

    return Container(
      height: MediaQuery.of(context).size.height * 0.92,
      decoration: const BoxDecoration(
        color: Color(0xFF0B162C),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 18, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  s.tr("Scan Bus Door QR (Mandatory)", "የአውቶቡስ በር QR መቃኛ (ግዴታ)", "QR Balbala Baasii Skaanii (Dirqama)"),
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.of(context).pop()),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              scannedBusId == null
                  ? s.tr(
                      "Point your camera at the Bus Door QR sticker (or on Dashboard) to unlock payment",
                      "ክፍያ ከመፈጸምዎ በፊት የአውቶቡሱን በር QR ኮድ በካሜራ ይቃኙ",
                      "Kaffaltii banuuf kaameeraa keessan gara QR balbala baasiitti qabaa",
                    )
                  : (signedIn
                      ? "${s.userName} • ${s.userPhoneNumber} (${s.selectedSimSlot})"
                      : s.tr(
                          "Select active SIM, verify via OTP & set 4-digit Payment PIN",
                          "SIM ምርጫ + OTP + የክፍያ PIN ማረጋገጫ",
                          "SIM filadhaa, OTP'n mirkaneessaa PIN dijiitii 4 uumaa",
                        )),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFFFBBF24), fontSize: 11, fontWeight: FontWeight.bold),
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
                    Expanded(child: Text(modalError!, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold))),
                  ],
                ),
              ),

            if (scannedBusId == null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  width: double.infinity,
                  height: 230,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    border: Border.all(color: Colors.cyanAccent, width: 2.5),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      MobileScanner(
                        controller: _scannerController,
                        onDetect: (BarcodeCapture capture) {
                          for (final barcode in capture.barcodes) {
                            final raw = barcode.rawValue;
                            if (raw != null && raw.isNotEmpty) {
                              _acceptScannedBus(raw);
                              break;
                            }
                          }
                        },
                      ),
                      Container(
                        width: 170,
                        height: 170,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.cyanAccent.withOpacity(0.85), width: 2),
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: () => setState(() => showManualCodeBox = !showManualCodeBox),
                icon: const Icon(Icons.keyboard_alt_outlined, color: Colors.white70, size: 16),
                label: Text(
                  s.tr("No webcam / camera denied? Enter Bus Validator Code", "ካሜራ ከሌለ የአውቶቡስ ኮድ ያስገቡ", "Kaameeraan yoo hin jirre koodii baasii galchaa"),
                  style: const TextStyle(color: Colors.white70, fontSize: 11.5, fontWeight: FontWeight.bold),
                ),
              ),
              if (showManualCodeBox) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _busCodeCtrl,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                        decoration: InputDecoration(
                          hintText: "ANB-1042 / ANB-1088",
                          hintStyle: const TextStyle(color: Colors.white38),
                          labelText: s.tr("Bus Door Validator Code", "የአውቶቡስ በር ኮድ", "Koodii Balbala Baasii"),
                          labelStyle: const TextStyle(color: Colors.white70),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white24)),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.cyanAccent)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFB91C1C),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () => _acceptScannedBus(_busCodeCtrl.text),
                      child: Text(s.tr("Verify", "አረጋግጥ", "Mirkaneessi"), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ] else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                decoration: BoxDecoration(
                  color: const Color(0xFF064E3B),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF34D399)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.qr_code_scanner, color: Color(0xFF6EE7B7), size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.tr("✓ Bus Door QR Verified", "✓ የአውቶቡስ በር QR ተረጋግጧል", "✓ QR Balbala Baasii Mirkanaa'eera"),
                            style: const TextStyle(color: Color(0xFF6EE7B7), fontSize: 10.5, fontWeight: FontWeight.w900),
                          ),
                          Text(
                            "$scannedBusId • ${scannedBusId == 'ANB-1042' ? s.tr('Line 4 Express', 'መስመር 4 ኤክስፕረስ', 'Sarara 4 Ariifataa') : s.tr('Line 4B Local', 'መስመር 4B ሎካል', 'Sarara 4B Naannoo')}",
                            style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: _rescanBusQr,
                      child: Text(s.tr("Rescan", "እንደገና ቃኝ", "Irra Deebi'i"), style: const TextStyle(color: Colors.cyanAccent, fontSize: 11.5, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              if (!signedIn) ...[
                DropdownButtonFormField<String>(
                  value: selectedSim,
                  dropdownColor: const Color(0xFF1E293B),
                  style: const TextStyle(color: Colors.white, fontSize: 12.5),
                  decoration: InputDecoration(
                    labelText: s.tr("Active SIM in Device", "በስልኩ ውስጥ ያለው ሲም ካርድ", "SIM Bilbila Keessaa"),
                    labelStyle: const TextStyle(color: Colors.white70),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white24)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.cyanAccent)),
                  ),
                  items: sims.map((sim) => DropdownMenuItem(value: sim, child: Text(sim))).toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => selectedSim = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _nameCtrl,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: InputDecoration(
                    labelText: s.tr("Your Full Name", "ሙሉ ስም", "Maqaa Guutuu"),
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
                          labelText: s.tr("Phone Number on SIM", "የሲም ስልክ ቁጥር", "Lakkoofsa Bilbila SIM"),
                          labelStyle: const TextStyle(color: Colors.white70),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white24)),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.cyanAccent)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFB91C1C),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: _sendOtp,
                      child: Text(
                        otpSent ? s.tr("Resend", "እንደገና ላክ", "Irra Deebi'i") : s.tr("Send OTP", "OTP ላክ", "OTP Ergi"),
                        style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                if (s.demoOtpCode != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(color: const Color(0xFF064E3B), borderRadius: BorderRadius.circular(9), border: Border.all(color: const Color(0xFF34D399))),
                    child: Text(
                      s.tr(
                        "Simulated SMS ($selectedSim): OTP Code = ${s.demoOtpCode}",
                        "የሙከራ ኤስኤምኤስ ($selectedSim)፡ OTP ኮድ = ${s.demoOtpCode}",
                        "SMS Yaalii ($selectedSim): Koodiin OTP = ${s.demoOtpCode}",
                      ),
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
                      labelText: s.tr("4-Digit OTP Code", "ባለ 4 አሃዝ OTP ኮድ", "Koodii OTP dijiitii 4"),
                      labelStyle: const TextStyle(color: Colors.white70),
                      counterStyle: const TextStyle(color: Colors.white54),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white24)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.cyanAccent)),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
              ],

              Text(
                s.tr("Riders Boarding Together (1 QR • Same Door):", "አብረው የሚሳፈሩ ተሳፋሪዎች ብዛት (በአንድ በር):", "Imaltoota Waliin Yaabbatan (Karra Tokko):"),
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
                            color: selected ? const Color(0xFFB91C1C) : Colors.white10,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: selected ? const Color(0xFFEAB308) : Colors.white24),
                          ),
                          child: Text("$count", textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              if (signedIn || otpSent) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _pinCtrl,
                  obscureText: true,
                  autofillHints: const <String>[],
                  enableSuggestions: false,
                  autocorrect: false,
                  maxLength: 4,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white, fontSize: 14, letterSpacing: 4),
                  decoration: InputDecoration(
                    labelText: signedIn
                        ? s.tr("Enter 4-Digit Payment PIN to Pay", "ለመክፈል ባለ 4 አሃዝ PIN ያስገቡ", "Kaffaluuf PIN dijiitii 4 galchaa")
                        : s.tr("Create 4-Digit Payment PIN", "ባለ 4 አሃዝ የክፍያ PIN ይፍጠሩ", "PIN kaffaltii dijiitii 4 uumaa"),
                    labelStyle: const TextStyle(color: Colors.cyanAccent, fontSize: 12),
                    counterStyle: const TextStyle(color: Colors.white54),
                    prefixIcon: const Icon(Icons.lock_outline, color: Colors.cyanAccent),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white24)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.cyanAccent)),
                  ),
                ),
              ],

              const SizedBox(height: 8),
              Text(
                s.tr(
                  "Bus: $scannedBusId • Stop: ${s.localizedStopName(s.nearestServingStopName)}",
                  "አውቶቡስ፡ $scannedBusId • ፌርማታ፡ ${s.localizedStopName(s.nearestServingStopName)}",
                  "Baasii: $scannedBusId • Buufata: ${s.localizedStopName(s.nearestServingStopName)}",
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.cyanAccent, fontSize: 11, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB91C1C),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: isProcessing ? null : _triggerPay,
                  icon: Icon(signedIn || otpSent ? Icons.lock_open : Icons.sms, color: Colors.white),
                  label: Text(
                    (!signedIn && !otpSent)
                        ? s.tr("Send OTP to Verify SIM", "ሲሙን ለማረጋገጥ OTP ላክ", "SIM Mirkaneessuuf OTP Ergi")
                        : s.tr(
                            "Verify PIN & Pay ${totalFare.toStringAsFixed(2)} ETB ($passengerCount ${passengerCount == 1 ? 'Rider' : 'Riders'})",
                            "በPIN አረጋግጠው ይክፈሉ (${totalFare.toStringAsFixed(2)} ብር)",
                            "PIN Mirkaneessaa Kaffalaa (Qar. ${totalFare.toStringAsFixed(2)})",
                          ),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}