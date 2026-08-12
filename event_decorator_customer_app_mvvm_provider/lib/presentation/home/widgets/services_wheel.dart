import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class ServicesWheel extends StatefulWidget {
  final List<String> services;
  final Duration interval;

  const ServicesWheel({
    super.key,
    required this.services,
    this.interval = const Duration(seconds: 2),
  });

  @override
  State<ServicesWheel> createState() => _ServicesWheelState();
}

class _ServicesWheelState extends State<ServicesWheel> {
  static const double _itemHeight = 32;
  static const int _visibleCount = 5; // 2 + center + 2

  late final FixedExtentScrollController _controller;
  Timer? _timer;
  int _virtualIndex = 0;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = FixedExtentScrollController(initialItem: 0);
    if (widget.services.length > 1) _startAutoScroll();
  }

  void _startAutoScroll() {
    _timer?.cancel();
    _timer = Timer.periodic(widget.interval, (_) {
      if (!mounted) return;
      _virtualIndex++;
      _controller.animateToItem(
        _virtualIndex,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void didUpdateWidget(covariant ServicesWheel oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.services.length != widget.services.length) {
      _selectedIndex = 0;
      _virtualIndex = 0;
      _controller.jumpToItem(0);
      _timer?.cancel();
      if (widget.services.length > 1) _startAutoScroll();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final services = widget.services;
    if (services.isEmpty) return const SizedBox.shrink();

    final selectedMod = _selectedIndex % services.length;

    return SizedBox(
      height: _itemHeight * _visibleCount,
      child: Stack(
        alignment: Alignment.center,
        children: [
          IgnorePointer(
            child: Container(
              height: _itemHeight,
              decoration: BoxDecoration(
                color: AppColors.primaryLight.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          ListWheelScrollView.useDelegate(
            controller: _controller,
            itemExtent: _itemHeight,
            diameterRatio: 2.6,
            physics: const NeverScrollableScrollPhysics(),
            onSelectedItemChanged: (i) => setState(() => _selectedIndex = i),
            childDelegate: ListWheelChildLoopingListDelegate(
              children: List.generate(services.length, (i) {
                final isCenter = i == selectedMod;
                return Center(
                  child: Text(
                    services[i],
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: isCenter ? 11 : 9,
                      fontWeight: isCenter ? FontWeight.w700 : FontWeight.w400,
                      color: isCenter
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
