import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class NumberPad extends StatelessWidget {
  const NumberPad({
    super.key,
    required this.enabled,
    required this.onDigit,
    required this.onBackspace,
  });

  final bool enabled;
  final void Function(int digit) onDigit;
  final VoidCallback onBackspace;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    Widget buildKey(String label, VoidCallback? onTap, {IconData? icon}) {
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 3),
          child: SizedBox(
            height: 50,
            child: Material(
              key: Key('keypad_$label'),
              color: enabled
                  ? colors.surface
                  : colors.givenTile.withValues(alpha: 0.6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: colors.border),
              ),
              child: InkWell(
                onTap: enabled ? onTap : null,
                borderRadius: BorderRadius.circular(12),
                child: Center(
                  child: icon != null
                      ? Icon(icon, size: 22, color: colors.primaryInk)
                      : Text(
                          label,
                          textScaler: TextScaler.noScaling,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: enabled
                                ? colors.primaryInk
                                : colors.secondaryInk,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            for (var d = 1; d <= 5; d++) buildKey('$d', () => onDigit(d)),
          ],
        ),
        Row(
          children: [
            for (var d = 6; d <= 9; d++) buildKey('$d', () => onDigit(d)),
            buildKey('0', () => onDigit(0)),
            buildKey('Backspace', onBackspace, icon: Icons.backspace_outlined),
          ],
        ),
      ],
    );
  }
}
