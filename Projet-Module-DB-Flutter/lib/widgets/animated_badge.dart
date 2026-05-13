import 'package:flutter/material.dart';

class AnimatedBadge extends StatelessWidget {
  final Widget child;
  final int value;
  final Color? color;
  final bool showZero;

  const AnimatedBadge({
    super.key,
    required this.child,
    this.value = 0,
    this.color,
    this.showZero = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        if (value > 0 || showZero)
          Positioned(
            right: -5,
            top: -5,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: color ?? Theme.of(context).colorScheme.error,
                shape: BoxShape.circle,
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (Widget child, Animation<double> animation) {
                  return ScaleTransition(scale: animation, child: child);
                },
                child: Text(
                  '$value',
                  key: ValueKey<int>(value),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
