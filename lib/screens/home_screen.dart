import 'dart:math';
import 'package:flutter/material.dart';
import '../widgets/animated_water.dart';

class HomeScreen extends StatefulWidget {
  final List<String> recentCatches;
  const HomeScreen({super.key, required this.recentCatches});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final Random _rng = Random();
  final List<_FishEntry> _fishEntries = [];

  @override
  void initState() {
    super.initState();

    for (final fish in widget.recentCatches) {
      final durationSeconds = 8 + _rng.nextInt(7);
      final controller = AnimationController(
        vsync: this,
        duration: Duration(seconds: durationSeconds),
      );

      final begin = Offset(_rng.nextDouble(), _rng.nextDouble());
      final end = Offset(_rng.nextDouble(), _rng.nextDouble());

      Animation<Offset> animation = Tween<Offset>(begin: begin, end: end)
        .animate(CurvedAnimation(parent: controller, curve: Curves.easeInOut));

      final entry = _FishEntry(
        emoji: "🐟",
        name: fish,
        controller: controller,
        animation: animation,
      );

      controller.addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _setRandomTween(entry);
          entry.controller.forward(from: 0.0);
        }
      });
      _fishEntries.add(entry);
      controller.forward();
    }
  }

  void _setRandomTween(_FishEntry entry) {
    final current = entry.animation.value;
    final next = Offset(_rng.nextDouble(), _rng.nextDouble());

    entry.animation = Tween<Offset>(begin: current, end: next)
      .animate(CurvedAnimation(parent: entry.controller, curve: Curves.easeInOut));

    final newDuration = Duration(seconds: 7 + _rng.nextInt(9));
    entry.controller.duration = newDuration;
  }

  @override
  void dispose() {
    for (final e in _fishEntries) {
      e.controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Stack(
        children: [
          const AnimatedWater(),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Center(
                child: Text(
                  "🎣 Let's Go Fishing 🎣",
                  textAlign: TextAlign.center,
                  style: textTheme.headlineLarge?.copyWith(
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    color: colorScheme.onPrimary,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.4),
                        offset: Offset(2, 2),
                        blurRadius: 6,
                      ),
                      Shadow(
                        color: Colors.white.withOpacity(0.1),
                        offset: const Offset(-1, -1),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          ..._fishEntries.map((entry) {
            return AnimatedBuilder(
              animation: entry.controller,
              builder: (context, child) {
                final pos = entry.animation.value;
                final left = (pos.dx.clamp(0.0, 1.0)) * (screenSize.width - 120);
                final top = (pos.dy.clamp(0.0, 1.0)) * (screenSize.height - 200);

                final bob = sin(entry.controller.value * pi * 2) * 6.0;

                double rotation = (entry.animation is Tween<Offset>)
                    ? (entry.animation.value.dx - (entry.animation as Tween<Offset>).begin!.dx)
                    : (entry.controller.value - 0.5) * 0.2;
                rotation = rotation.clamp(-0.4, 0.4);

                return Positioned(
                  left: left,
                  top: top + bob,
                  child: Transform.rotate(
                    angle: rotation,
                    child: Opacity(
                      opacity: 0.98,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            entry.emoji,
                            style: const TextStyle(fontSize: 28),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor.withOpacity(0.25),
                              borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Theme.of(context).cardColor.withOpacity(0.4),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Theme.of(context).shadowColor.withOpacity(0.4),
                                  blurRadius: 6,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Text(
                              entry.name,
                              style: textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurface,
                                fontWeight: FontWeight.w600,
                                shadows: [
                                  Shadow(
                                    color: Colors.black26, 
                                    blurRadius: 4
                                  )
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          }).toList(),
        ],
      ),
    );
  }
}

class _FishEntry {
  final String emoji;
  final String name;
  final AnimationController controller;
  late Animation<Offset> animation;

  _FishEntry({
    required this.emoji,
    required this.name,
    required this.controller,
    required this.animation,
  });
}
