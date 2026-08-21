import 'package:flutter/material.dart';
import '../models/order_record.dart';
import '../utils/app_theme.dart';
import '../utils/formatter.dart';

class OrderConfirmationScreen extends StatelessWidget {
  final OrderRecord order;

  const OrderConfirmationScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final isBuy = order.type == OrderType.buy;
    final themeColor = isBuy ? AppTheme.gain : AppTheme.loss;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Confirmation'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),

              // Success Icon Badge
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: themeColor.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: themeColor, width: 2),
                ),
                child: Icon(
                  Icons.check_circle_rounded,
                  size: 64,
                  color: themeColor,
                ),
              ),

              const SizedBox(height: 24),

              Text(
                '${isBuy ? "BUY" : "SELL"} ORDER EXECUTED',
                style: TextStyle(
                  color: themeColor,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Successfully executed ${order.quantity} shares of ${order.symbol}',
                style: const TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 32),

              // Details Receipt Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.cardBorder),
                ),
                child: Column(
                  children: [
                    _buildRow('Order ID', '#${order.id.substring(0, 8).toUpperCase()}'),
                    const Divider(color: AppTheme.cardBorder, height: 24),
                    _buildRow('Stock Symbol', order.symbol),
                    const SizedBox(height: 12),
                    _buildRow('Order Type', isBuy ? 'MARKET BUY' : 'MARKET SELL'),
                    const SizedBox(height: 12),
                    _buildRow('Quantity', '${order.quantity} shares'),
                    const SizedBox(height: 12),
                    _buildRow('Execution LTP', Formatter.currency(order.executionPrice)),
                    const SizedBox(height: 12),
                    _buildRow('Timestamp', Formatter.timestamp(order.timestamp)),
                    const Divider(color: AppTheme.cardBorder, height: 24),
                    _buildRow(
                      'Total Amount',
                      Formatter.currency(order.totalAmount),
                      isHighlight: true,
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        if (Navigator.canPop(context)) {
                          Navigator.of(context).pop();
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.textMain,
                        side: const BorderSide(color: AppTheme.cardBorder),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Back to Trading', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // Pop confirmation and switch to Holdings
                        if (Navigator.canPop(context)) {
                          Navigator.of(context).pop(true);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('View Holdings', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool isHighlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isHighlight ? AppTheme.textMain : AppTheme.textMuted,
            fontSize: isHighlight ? 15 : 13,
            fontWeight: isHighlight ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: AppTheme.textMain,
            fontSize: isHighlight ? 17 : 14,
            fontWeight: isHighlight ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
