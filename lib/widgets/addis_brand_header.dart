import 'package:flutter/material.dart';
import '../models/transit_state.dart';
import 'language_selector.dart';

class AddisBrandHeader extends StatelessWidget {
  final TransitState state;
  final String subtitle;
  final Widget? leadingAction;
  final List<Widget>? extraActions;
  final Color backgroundColor;

  const AddisBrandHeader({
    super.key,
    required this.state,
    required this.subtitle,
    this.leadingAction,
    this.extraActions,
    this.backgroundColor = const Color(0xFF0B162C),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: backgroundColor,
      padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 12, 16, 14),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    if (leadingAction != null) ...[
                      leadingAction!,
                      const SizedBox(width: 4),
                    ],
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAB308),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.directions_bus, color: Color(0xFF0F172A), size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.tr("Addis Transit", "አዲስ ትራንዚት", "Addis Tiraanzit"),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Color(0xFFFBBF24), fontSize: 10.5, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (extraActions != null) ...extraActions!,
                  LanguageSelectorChip(state: state, showFullLabel: true),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}