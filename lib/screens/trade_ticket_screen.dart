import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/order_record.dart';
import '../models/stock.dart';
import '../providers/market_provider.dart';
import '../providers/portfolio_provider.dart';
import '../utils/app_theme.dart';
import '../utils/decimal_utils.dart';
import '../utils/formatter.dart';
import 'order_confirmation_screen.dart';

class TradeTicketScreen extends StatefulWidget {
  final String initialSymbol;
  final OrderType initialSide;
  final VoidCallback? onOpenHoldings;

  const TradeTicketScreen({
    super.key,
    required this.initialSymbol,
    this.initialSide = OrderType.buy,
    this.onOpenHoldings,
  });

  @override
  State<TradeTicketScreen> createState() => _TradeTicketScreenState();
}

class _TradeTicketScreenState extends State<TradeTicketScreen> {
  late String _selectedSymbol;
  late OrderType _orderSide;
  final TextEditingController _qtyController = TextEditingController(text: '1');
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _selectedSymbol = widget.initialSymbol;
    _orderSide = widget.initialSide;
    _qtyController.addListener(_validateInputs);
  }

  @override
  void dispose() {
    _qtyController.removeListener(_validateInputs);
    _qtyController.dispose();
    super.dispose();
  }

  bool _isSubmitting = false;

  int? get _parsedQuantity {
    final text = _qtyController.text.trim();
    if (text.isEmpty) return null;
    return int.tryParse(text);
  }

  void _validateInputs() {
    final text = _qtyController.text.trim();
    if (text.isEmpty) {
      if (_validationError != 'Please enter a quantity') {
        setState(() => _validationError = 'Please enter a quantity');
      }
      return;
    }
    final parsed = int.tryParse(text);
    if (parsed == null) {
      final err = double.tryParse(text) != null
          ? 'Fractional shares are not supported. Enter a whole number.'
          : 'Please enter a valid numeric quantity';
      if (_validationError != err) {
        setState(() => _validationError = err);
      }
      return;
    }
    if (parsed <= 0) {
      if (_validationError != 'Quantity must be greater than 0') {
        setState(() => _validationError = 'Quantity must be greater than 0');
      }
      return;
    }

    final market = context.read<MarketProvider>();
    final portfolio = context.read<PortfolioProvider>();
    final stock = market.getStock(_selectedSymbol);
    final ltp = stock?.currentPrice ?? 0.0;

    String? err;
    if (_orderSide == OrderType.buy) {
      err = portfolio.validateBuyOrder(symbol: _selectedSymbol, quantity: parsed, ltp: ltp);
    } else {
      err = portfolio.validateSellOrder(symbol: _selectedSymbol, quantity: parsed, ltp: ltp);
    }

    if (_validationError != err) {
      setState(() {
        _validationError = err;
      });
    }
  }

  void _adjustQty(int delta) {
    final current = _parsedQuantity ?? 1;
    final newQty = (current + delta).clamp(1, 999999);
    _qtyController.text = newQty.toString();
    _validateInputs();
  }

  Future<void> _submitOrder() async {
    if (_isSubmitting) return;

    final market = context.read<MarketProvider>();
    final portfolio = context.read<PortfolioProvider>();

    // Authoritative real-time execution price read
    final latestStock = market.getStock(_selectedSymbol);
    if (latestStock == null) return;

    final ltp = latestStock.currentPrice;
    final qty = _parsedQuantity;

    if (qty == null || qty <= 0) {
      _validateInputs();
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final OrderRecord record;
      if (_orderSide == OrderType.buy) {
        record = await portfolio.executeBuyOrder(
          symbol: _selectedSymbol,
          quantity: qty,
          ltp: ltp,
        );
      } else {
        record = await portfolio.executeSellOrder(
          symbol: _selectedSymbol,
          quantity: qty,
          ltp: ltp,
        );
      }

      if (!mounted) return;
      final result = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => OrderConfirmationScreen(order: record),
        ),
      );

      if (result == true && mounted) {
        widget.onOpenHoldings?.call();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppTheme.loss,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Order Ticket - $_selectedSymbol'),
      ),
      body: Consumer2<MarketProvider, PortfolioProvider>(
        builder: (context, market, portfolio, child) {
          final stock = market.getStock(_selectedSymbol) ?? Stock.initialStocks.first;
          final ltp = stock.currentPrice;
          final qty = _parsedQuantity ?? 0;
          final orderValueDec = DecimalUtils.multiply(ltp, qty);
          final orderValue = DecimalUtils.toDouble(orderValueDec);
          final walletBalance = portfolio.walletBalance;
          final heldQty = portfolio.getQuantityHeld(_selectedSymbol);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stock Selector Dropdown Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.cardBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.show_chart, color: AppTheme.secondary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedSymbol,
                            isExpanded: true,
                            dropdownColor: AppTheme.surfaceLight,
                            icon: const Icon(Icons.arrow_drop_down, color: AppTheme.textMain),
                            items: market.allStocks.map((s) {
                              return DropdownMenuItem<String>(
                                value: s.symbol,
                                child: Text(
                                  '${s.symbol} - ${s.companyName}',
                                  style: const TextStyle(
                                    color: AppTheme.textMain,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _selectedSymbol = val;
                                });
                                _validateInputs();
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Live LTP Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.cardBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Market Price (LTP)',
                            style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                Formatter.currency(ltp),
                                style: const TextStyle(
                                  color: AppTheme.textMain,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppTheme.gain,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                'LIVE',
                                style: TextStyle(
                                  color: AppTheme.gain,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _orderSide == OrderType.buy ? 'Available Balance' : 'Held Quantity',
                            style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _orderSide == OrderType.buy
                                ? Formatter.currency(walletBalance)
                                : '$heldQty shares',
                            style: TextStyle(
                              color: _orderSide == OrderType.buy ? AppTheme.secondary : AppTheme.textMain,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Buy / Sell Side Selector Toggle
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _orderSide = OrderType.buy;
                          });
                          _validateInputs();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: _orderSide == OrderType.buy
                                ? AppTheme.gain
                                : AppTheme.surfaceLight,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _orderSide == OrderType.buy
                                  ? AppTheme.gain
                                  : AppTheme.cardBorder,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'BUY',
                            style: TextStyle(
                              color: _orderSide == OrderType.buy
                                  ? Colors.black
                                  : AppTheme.textMuted,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _orderSide = OrderType.sell;
                          });
                          _validateInputs();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: _orderSide == OrderType.sell
                                ? AppTheme.loss
                                : AppTheme.surfaceLight,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _orderSide == OrderType.sell
                                  ? AppTheme.loss
                                  : AppTheme.cardBorder,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'SELL',
                            style: TextStyle(
                              color: _orderSide == OrderType.sell
                                  ? Colors.white
                                  : AppTheme.textMuted,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Quantity Input & Quick Increments
                const Text(
                  'Quantity (Shares)',
                  style: TextStyle(color: AppTheme.textMain, fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    IconButton.filledTonal(
                      onPressed: () => _adjustQty(-1),
                      icon: const Icon(Icons.remove),
                      style: IconButton.styleFrom(
                        backgroundColor: AppTheme.surfaceLight,
                        foregroundColor: AppTheme.textMain,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _qtyController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textMain,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Qty',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      onPressed: () => _adjustQty(1),
                      icon: const Icon(Icons.add),
                      style: IconButton.styleFrom(
                        backgroundColor: AppTheme.surfaceLight,
                        foregroundColor: AppTheme.textMain,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Quick Qty Pills (+1, +10, +50, +100)
                Wrap(
                  spacing: 8,
                  children: [1, 5, 10, 50, 100].map((step) {
                    return ActionChip(
                      label: Text('+$step'),
                      backgroundColor: AppTheme.surfaceLight,
                      labelStyle: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                      side: const BorderSide(color: AppTheme.cardBorder),
                      onPressed: () => _adjustQty(step),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 24),

                // Estimated Order Value Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.cardBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Projected Order Value',
                        style: TextStyle(color: AppTheme.textMuted, fontSize: 14),
                      ),
                      Text(
                        Formatter.currency(orderValue),
                        style: const TextStyle(
                          color: AppTheme.textMain,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),

                // Inline Validation Error Warning
                if (_validationError != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.lossBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.loss.withOpacity(0.5)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: AppTheme.loss, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _validationError!,
                            style: const TextStyle(
                              color: AppTheme.loss,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 32),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: (_validationError == null && !_isSubmitting) ? _submitOrder : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _orderSide == OrderType.buy ? AppTheme.gain : AppTheme.loss,
                      disabledBackgroundColor: AppTheme.surfaceLight,
                      foregroundColor: _orderSide == OrderType.buy ? Colors.black : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      '${_orderSide == OrderType.buy ? "BUY" : "SELL"} $_selectedSymbol',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
