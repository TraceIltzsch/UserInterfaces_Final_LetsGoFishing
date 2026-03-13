import 'dart:async';
import 'dart:math';
import 'dart:math' as math;
import 'package:flutter/material.dart';

class TensionMinigame extends StatefulWidget {
  final String rarity;
  final VoidCallback onCatch;
  final VoidCallback onFail;

  const TensionMinigame({
    super.key,
    required this.rarity,
    required this.onCatch,
    required this.onFail,
  });

  @override
  State<TensionMinigame> createState() => _TensionMinigameState();
}

class _TensionMinigameState extends State<TensionMinigame> with SingleTickerProviderStateMixin {
  double pointerY = 0.5;
  double zoneTop = 0.2;
  double zoneHeight = 0.25;
  double progress = 0.5;
  double progressGain = 0.005;
  double progressLoss = 0.007;
  double pointerSpeed = 0.015;
  double gravity = 0.01;
  double movementTarget = 0.2;
  double targetChangeRate = 0.02;
  double smoothSpeed = 0.05;
  double t = 0.0;
  double sineSpeed = 0.03;
  double sineStrength = 0.20;

  final Random rng = Random();
  late Timer gameLoop;

  bool holding = false;
  bool gameOver = false;

  final double containerHeight = 380.0;
  final double barHeight = 350.0;
  final double iconHeight = 50.0;

  @override
  void initState() {
    super.initState();
    movementTarget = rng.nextDouble() * (1.0 - zoneHeight);
    applyDifficulty();
    gameLoop = Timer.periodic(const Duration(milliseconds: 16), _updateGame);
  }

  void applyDifficulty() {
    const double baseProgressionGain = 0.006;
    const double baseProgressionLoss = 0.008;
    const double baseZoneHeight = 0.2;
    const double baseSmooth = 0.05;
    const double baseTargetChange = 0.02;
    const double basePointerSpeed = 0.01;
    const double baseGravity = 0.01;
    const double baseSineSpeed = 0.03;
    const double baseSineStrength = 0.2;

    switch (widget.rarity.toLowerCase()) {
      case "common":
        progressGain = baseProgressionGain;
        progressLoss = baseProgressionLoss;
        zoneHeight = baseZoneHeight + 0.3;
        smoothSpeed = baseSmooth;
        targetChangeRate = baseTargetChange;
        pointerSpeed = basePointerSpeed;
        gravity = baseGravity;
        sineSpeed = baseSineSpeed;
        sineStrength = baseSineStrength;
      break;

      case "uncommon":
        progressGain = baseProgressionGain;
        progressLoss = baseProgressionLoss;
        zoneHeight = baseZoneHeight + 0.2;
        smoothSpeed = baseSmooth;
        targetChangeRate = baseTargetChange;
        pointerSpeed = basePointerSpeed;
        gravity = baseGravity;
        sineSpeed = baseSineSpeed * 1.1;
        sineStrength = baseSineStrength + 0.03;
      break;

      case "rare":
        progressGain = baseProgressionGain;
        progressLoss = baseProgressionLoss;
        zoneHeight = baseZoneHeight + 0.1;
        smoothSpeed = baseSmooth + 0.1;
        targetChangeRate = baseTargetChange + 0.005;
        pointerSpeed = basePointerSpeed;
        gravity = baseGravity;
        sineSpeed = baseSineSpeed * 1.2;
        sineStrength = baseSineStrength + 0.08;
      break;

      case "legendary":
        progressGain = baseProgressionGain;
        progressLoss = baseProgressionLoss;
        zoneHeight = baseZoneHeight;
        smoothSpeed = baseSmooth + 0.05;
        targetChangeRate = baseTargetChange + 0.005;
        pointerSpeed = basePointerSpeed;
        gravity = baseGravity;
        sineSpeed = baseSineSpeed * 1.35;
        sineStrength = baseSineStrength + 0.1;
      break;

      default:
      break;
    }
    //movementTarget = movementTarget.clamp(0.0, 1.0 - zoneHeight);
  }

  void _updateGame(Timer timer) {
    if (gameOver) return;
    setState(() {
      if (holding) {
        pointerY -= pointerSpeed;
      } 
      else {
        pointerY += gravity;
      }
      pointerY = pointerY.clamp(0.0, 1.0);
      if(rng.nextDouble() < targetChangeRate) {
        movementTarget = rng.nextDouble() * (1.0 - zoneHeight);
      }

      zoneTop += (movementTarget - zoneTop) * smoothSpeed;
      t += sineSpeed;
      zoneTop += math.sin(t) * sineStrength * 0.01;
      zoneTop = zoneTop.clamp(0.0, 1.0 - zoneHeight);

      bool insideZone = pointerY >= zoneTop && pointerY <= zoneTop + zoneHeight;

      if (insideZone) {
        progress += progressGain;
      } 
      else {
        progress -= progressLoss;
      }

      progress = progress.clamp(0.0, 2.0);

      if (progress >= 2.0) {
        gameOver = true;
        timer.cancel();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          widget.onCatch();
          Navigator.pop(context, true);
        });
        return;
      }
      if (progress <= 0.0) {
        gameOver = true;
        timer.cancel();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          widget.onFail();
          Navigator.pop(context, false);
        });
        return;
      }
    });
  }

  @override
  void dispose() {
    if (!gameOver && gameLoop.isActive) {
      gameLoop.cancel();
    }
    super.dispose();
  }

  double _computePointerTop() {
    final double top = pointerY * barHeight - iconHeight / 2.0;
    final maxTop = barHeight - iconHeight;
    return top.clamp(0.0, maxTop);
  }

  double _computeZoneTopPx() {
    return zoneTop * barHeight;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
 
    final pointerTop = _computePointerTop();
    final zoneTopPx = _computeZoneTopPx();
    final zonePxHeight = barHeight * zoneHeight;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: (_) {
        if (!gameOver) setState(() => holding = true);
      },
      onPanUpdate: (_) {
        if (!gameOver && !holding) setState(() => holding = true);
      },
      onPanEnd: (_) {
        if (!gameOver) setState(() => holding = false);
      },
      onPanCancel: () {
        if (!gameOver) setState(() => holding = false);
      },

      child: Scaffold(
        backgroundColor: colors.secondary,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Reel It In!",
                style: TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 28,
                    height: containerHeight,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white24, width: 2),
                    ),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        width: double.infinity,
                        height: containerHeight * (progress/2),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.greenAccent.shade100,
                              Colors.green.shade700,
                            ],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                          borderRadius: BorderRadius.circular(8)
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  Container(
                    width: 110,
                    height: containerHeight,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.brown.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEDE1C9),
                              borderRadius: BorderRadius.circular(12)
                            ),
                          ),
                        ),


                        Positioned(
                          top: zoneTopPx,
                          left: 10,
                          right: 10,
                          child: Container(
                            height: zonePxHeight,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.blueAccent.shade100.withOpacity(0.9),
                                  Colors.blue.shade700.withOpacity(0.9),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.blue.shade500.withOpacity(0.18),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                          ),
                        ),

                        Positioned(
                          top: pointerTop,
                          left: 18,
                          child: Container(
                            width: iconHeight,
                            height: iconHeight,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.brown.shade700,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.4),
                                  blurRadius: 6,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.arrow_right_alt,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 18),
              Text(
                gameOver ? (progress >= 1.0 ? "Caught!" : "Escaped") : "Hold anywhere to raise pointer",
                style: const TextStyle(fontSize: 18, color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
