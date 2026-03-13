import 'package:flutter/material.dart';
import '../data/fish_data.dart';

class DexScreen extends StatelessWidget {
  final Set<String> caughtFish;
  const DexScreen({super.key, required this.caughtFish});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                "Fishing-Dex",
                style: Theme.of(context).textTheme.headlineLarge,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),

            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1,
                ),
                itemCount: FishData.fishList.length,
                itemBuilder: (context, index) {
                  final fish = FishData.fishList[index];
                  final isCaught = caughtFish.contains(fish.name);

                  return Container(
                    width: 50,
                    height: 50,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: isCaught ? colors.primary : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isCaught ? colors.secondary : Colors.grey,
                        width: 1.5,
                      ),
                    ),

                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.set_meal,
                          size: 30,
                          color: isCaught ? colors.secondary : Colors.grey.shade700,
                        ),

                        const SizedBox(height: 2),

                        Text(
                          fish.name,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: isCaught ? Colors.black : Colors.grey.shade700,
                          ),
                        ),

                        Text(
                          fish.rarity,
                          style: TextStyle(
                            fontSize: 18,
                            color: isCaught ? Colors.black87 : Colors.grey.shade600,
                          ),
                        ),

                        Icon(
                          isCaught ? Icons.check : Icons.close,
                          size: 24,
                          color: isCaught ? Colors.green : Colors.red,
                        ),
                      ],
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
