import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../utils/formatter.dart';

class PriceChangeChip extends StatelessWidget {
  final double change;
  final double changePercent;
  final bool showAbsoluteChange;
  final double fontSize;

  const PriceChangeChip({
    super.key,
    required this.change,
    required this.changePercent,
    this.showAbsoluteChange = true,
    this.fontSize = 12,
  });

  @override
  Widget build(BuildContext context) {
    final isUp = change > 0;
    final isDown = change < 0;

    final color = isUp ? AppTheme.gain : (isDown ? AppTheme.loss : AppTheme.textMuted);
    final bgColor = isUp ? AppTheme.gainBg : (isDown ? AppTheme.lossBg : AppTheme.surfaceLight);
    final icon = isUp ? Icons.arrow_drop_up : (isDown ? Icons.arrow_drop_down : null);

    final text = showAbsoluteChange
        ? '${Formatter.signedCurrency(change)} (${Formatter.percentage(changePercent)})'
        : Formatter.percentage(changePercent);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: fontSize + 4, color: color),
            const SizedBox(width: 2),
          ],
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
