import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import '../data/fish_data.dart';
import '../models/fish.dart';
import '../minigame.dart';

enum FishingState {
  idle,
  casting,
  waiting,
  bite,
  reeling,
  caught,
}

class FishingScreen extends StatefulWidget {
  final Function(String) onFishCaught;
  const FishingScreen({super.key, required this.onFishCaught});

  @override
  State<FishingScreen> createState() => _FishingScreenState();
}

class _FishingScreenState extends State<FishingScreen> {
  FishingState state = FishingState.idle;

  Timer? biteTimer;
  Fish? targetFish;
  Fish? caughtFish;
  
  double waveOffset = 0.0;
  late Timer waveTimer;

  @override
  void initState() {
    super.initState();
    waveTimer = Timer.periodic(const Duration(milliseconds: 60), (_) {
      setState(() => waveOffset += 0.03);
    });
  }

  @override
  void dispose() {
    biteTimer?.cancel();
    waveTimer.cancel();
    super.dispose();
  }

  void castLine() {
    setState(() => state = FishingState.casting);

    Future.delayed(Duration(milliseconds: 800), () {
      setState(() => state = FishingState.waiting);
      waitForBite();
    });
  }

  void waitForBite() {
    final rng = Random();
    final waitTime = rng.nextInt(3) + 2;

    biteTimer = Timer(Duration(seconds: waitTime), () {
      final fishList = FishData.fishList;
      targetFish = fishList[rng.nextInt(fishList.length)];
      setState(() => state = FishingState.bite);
    });
  }

  void reelIn() async {
    if (state != FishingState.bite) return;
    
    setState(() => state = FishingState.reeling);
    biteTimer?.cancel();

    final rarity = targetFish?.rarity ?? "common";

    final caught = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => TensionMinigame(
          rarity: rarity,
          onCatch: () {},
          onFail: () {},
        ),
      ),
    );

      if (caught == true) {
        setState(() { 
          state = FishingState.caught;
          caughtFish = targetFish;
          final fishName = caughtFish?.name ?? "Unknown Fish";
          widget.onFishCaught(fishName);
        });
        showCatchPopup();
      } 
      else {
        setState(() => state = FishingState.idle);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("The fish escaped! Try again.")),
      );
    }
  }

  Future<void> showCatchPopup() async {
    final colors = Theme.of(context).colorScheme;
    if (caughtFish == null) return;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return Dialog(
          backgroundColor: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "🎣 Nice Catch!",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "You caught a ${caughtFish!.name}!",
                  style: TextStyle(
                    fontSize: 18,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Rarity: ${caughtFish!.rarity}",
                  style: TextStyle(
                    fontSize: 16,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() => state = FishingState.idle);
                  },
                  child: const Text("Continue"),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _woodenButton({
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    final colors = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 32),
        decoration: BoxDecoration(
          color: color ?? colors.primaryContainer,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: colors.shadow.withOpacity(0.3),
              offset: Offset(0, 3),
              blurRadius: 6,
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: colors.onPrimaryContainer,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        _buildSkyBackground(),
        _buildWater(),
        _buildStatusText(),
        _buildActionButton(),
      ],
    );
  }

  Widget _buildSkyBackground() {
    final colors = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colors.primary,
            colors.primary,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
    );
  }

  Widget _buildWater() {
    final colors = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.bottomCenter,
      child: ClipPath(
        clipper: _WavesClipper(waveOffset),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: 440,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                colors.secondary,
                colors.secondary,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusText() {
    final colors = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        margin: const EdgeInsets.only(bottom: 460),
        padding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
        decoration: BoxDecoration(
          color: colors.surface.withOpacity(0.9),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colors.outline, width: 2),
        ),
        child: Text(
          _statusText(),
          style: TextStyle(
            fontSize: 18,
            color: colors.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  String _statusText() {
    switch (state) {
    case FishingState.idle:
      return "Tap CAST to begin.";
    case FishingState.casting:
      return "Casting...";
    case FishingState.waiting: 
      return "Waiting for a bite...";
    case FishingState.bite: 
      return "A fish is biting! Press REEL to try and catch it!!!";
    case FishingState.reeling:
      return "Reeling in...";
    case FishingState.caught:
      return "Caught!";
    }
  }

  Widget _buildActionButton() {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 240),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _buttonForState(),
        ),
      ),
    );
  }

  Widget _buttonForState() {
    switch (state) {
      case FishingState.idle:
      return _woodenButton(
        label: "CAST",
        onTap: castLine,
      );

      case FishingState.bite:
        return _woodenButton(
          label: "REEL!",
          onTap: reelIn,
          color: Colors.amber,
        );

      default:
        return const SizedBox.shrink();
    }
  }
}

class _WavesClipper extends CustomClipper<Path> {
  final double offset;
  _WavesClipper(this.offset);

  @override 
  Path getClip(Size size) {
    final path = Path();
    double waveHeight = 120;
    double waveLength = size.width / 1.5;

    path.lineTo(0, size.height);

    for (double x = 0; x <= size.width; x++) {
      double y = sin((x / waveLength) + offset) * waveHeight + 210;
      path.lineTo(x, size.height -y);
    }

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(_WavesClipper oldClipper) => oldClipper.offset != offset;
}