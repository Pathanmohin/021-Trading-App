import 'package:flutter/material.dart';
import '../models/stock.dart';
import '../utils/app_theme.dart';

class TickFlashCell extends StatefulWidget {
  final Stock stock;
  final Widget child;
  final Duration flashDuration;

  const TickFlashCell({
    super.key,
    required this.stock,
    required this.child,
    this.flashDuration = const Duration(milliseconds: 400),
  });

  @override
  State<TickFlashCell> createState() => _TickFlashCellState();
}

class _TickFlashCellState extends State<TickFlashCell> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Color?> _colorAnimation;
  double _lastPrice = 0.0;

  @override
  void initState() {
    super.initState();
    _lastPrice = widget.stock.currentPrice;
    _controller = AnimationController(vsync: this, duration: widget.flashDuration);
    _colorAnimation = ColorTween(
      begin: Colors.transparent,
      end: Colors.transparent,
    ).animate(_controller);
  }

  @override
  void didUpdateWidget(TickFlashCell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.stock.currentPrice != _lastPrice) {
      final isUp = widget.stock.currentPrice > _lastPrice;
      _lastPrice = widget.stock.currentPrice;

      final targetColor = isUp
          ? AppTheme.gain.withOpacity(0.25)
          : AppTheme.loss.withOpacity(0.25);

      _colorAnimation = ColorTween(
        begin: targetColor,
        end: Colors.transparent,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              color: _colorAnimation.value,
              borderRadius: BorderRadius.circular(10),
            ),
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}
