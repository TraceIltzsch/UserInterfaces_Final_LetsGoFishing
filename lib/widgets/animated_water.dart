import 'package:flutter/material.dart';

class AnimatedWater extends StatefulWidget {
  const AnimatedWater({super.key});

  @override
  State<AnimatedWater> createState() => _AnimatedWaterState();
}

class _AnimatedWaterState extends State<AnimatedWater>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final darkWater = colorScheme.secondary.withOpacity(0.75);
    final mediumWater = colorScheme.primaryContainer.withOpacity(0.85);
    final lightWater = colorScheme.primary.withOpacity(0.55);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                darkWater,
                mediumWater,
                lightWater,
              ],
              stops: [
                0.2 + (_controller.value * 0.15),
                0.55,
                0.9 - (_controller.value * 0.15),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
