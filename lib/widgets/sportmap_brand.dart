import 'package:flutter/material.dart';

class SportMapBrand extends StatelessWidget {
  const SportMapBrand({super.key, this.compact = false});
  final bool compact;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(compact ? 10 : 22),
        child: Image.asset(
          'assets/brand/sportmap_icon.png',
          width: compact ? 36 : 88,
          height: compact ? 36 : 88,
        ),
      ),
      SizedBox(width: compact ? 10 : 16),
      Text(
        'SPORTMAP',
        style: TextStyle(
          fontWeight: FontWeight.w900,
          letterSpacing: compact ? 1.8 : 3,
          fontSize: compact ? 18 : 28,
        ),
      ),
    ],
  );
}

class EntranceFade extends StatelessWidget {
  const EntranceFade({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 650),
    curve: Curves.easeOutCubic,
    builder: (context, value, child) => Opacity(
      opacity: value,
      child: Transform.translate(
        offset: Offset(0, (1 - value) * 22),
        child: child,
      ),
    ),
    child: child,
  );
}
