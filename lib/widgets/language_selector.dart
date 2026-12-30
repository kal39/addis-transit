import 'package:flutter/material.dart';
import '../models/transit_state.dart';

class LanguageSelectorChip extends StatelessWidget {
  final TransitState state;
  final bool showFullLabel;

  const LanguageSelectorChip({
    super.key,
    required this.state,
    this.showFullLabel = false,
  });

  @override
  Widget build(BuildContext context) {
    final String label = showFullLabel
        ? state.tr("English", "አማርኛ", "Afaan Oromoo")
        : state.currentLangBadge;

    return PopupMenuButton<AppLanguage>(
      tooltip: state.tr("Select Language", "ቋንቋ ይምረጡ", "Afaan Filadhu"),
      initialValue: state.currentLanguage,
      onSelected: (lang) => state.setLanguage(lang),
      itemBuilder: (ctx) => [
        PopupMenuItem(
          value: AppLanguage.en,
          child: Row(
            children: [
              if (state.currentLanguage == AppLanguage.en) const Icon(Icons.check, size: 16, color: Color(0xFF0284C7)) else const SizedBox(width: 16),
              const SizedBox(width: 8),
              const Text("English (EN)", style: TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        PopupMenuItem(
          value: AppLanguage.am,
          child: Row(
            children: [
              if (state.currentLanguage == AppLanguage.am) const Icon(Icons.check, size: 16, color: Color(0xFF0284C7)) else const SizedBox(width: 16),
              const SizedBox(width: 8),
              const Text("አማርኛ (አማ)", style: TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        PopupMenuItem(
          value: AppLanguage.om,
          child: Row(
            children: [
              if (state.currentLanguage == AppLanguage.om) const Icon(Icons.check, size: 16, color: Color(0xFF0284C7)) else const SizedBox(width: 16),
              const SizedBox(width: 8),
              const Text("Afaan Oromoo (OR)", style: TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.cyanAccent.withOpacity(0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.language, color: Colors.cyanAccent, size: 14),
            const SizedBox(width: 5),
            Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11.5)),
            const SizedBox(width: 2),
            const Icon(Icons.arrow_drop_down, color: Colors.cyanAccent, size: 16),
          ],
        ),
      ),
    );
  }
}