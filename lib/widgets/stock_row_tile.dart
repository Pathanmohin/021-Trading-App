import 'package:flutter/material.dart';
import '../models/stock.dart';
import '../utils/app_theme.dart';
import '../utils/formatter.dart';
import 'price_change_chip.dart';
import 'tick_flash_cell.dart';

class StockRowTile extends StatelessWidget {
  final Stock stock;
  final VoidCallback? onTap;
  final Widget? trailingIcon;
  final bool showReorderHandle;

  const StockRowTile({
    super.key,
    required this.stock,
    this.onTap,
    this.trailingIcon,
    this.showReorderHandle = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: TickFlashCell(
        stock: stock,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppTheme.cardBorder, width: 0.5),
            ),
          ),
          child: Row(
            children: [
              if (showReorderHandle) ...[
                const Icon(Icons.drag_indicator, color: AppTheme.textMuted, size: 20),
                const SizedBox(width: 12),
              ],
              // Symbol & Company
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stock.symbol,
                      style: const TextStyle(
                        color: AppTheme.textMain,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      stock.companyName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // LTP & Change Chip
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    Formatter.currency(stock.currentPrice),
                    style: const TextStyle(
                      color: AppTheme.textMain,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  PriceChangeChip(
                    change: stock.change,
                    changePercent: stock.changePercent,
                  ),
                ],
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 8),
                trailingIcon!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
