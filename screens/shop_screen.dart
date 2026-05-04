import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/demo_state.dart';
import '../widgets/coin_display.dart';

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DemoState>();
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF0),
      appBar: AppBar(
        backgroundColor: const Color(0xFF7A5C00),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Row(children: [
          Text('🛒', style: TextStyle(fontSize: 22)),
          SizedBox(width: 8),
          Text('Plant Shop',
              style:
                  TextStyle(fontWeight: FontWeight.w800, fontSize: 20)),
        ]),
        actions: const [CoinDisplay()],
      ),
      body: Column(children: [
        Container(
          color: const Color(0xFFFFD166).withOpacity(0.4),
          padding: const EdgeInsets.symmetric(
              vertical: 10, horizontal: 20),
          child: Row(children: [
            Image.asset('assets/icons/coin.png',
                width: 20,
                height: 20,
                filterQuality: FilterQuality.high,
                errorBuilder: (_, __, ___) => const Icon(
                    Icons.monetization_on_rounded,
                    color: Color(0xFF7A5C00),
                    size: 20)),
            const SizedBox(width: 8),
            Text('You have ${state.coins} coins to spend',
                style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF7A5C00),
                    fontSize: 14)),
          ]),
        ),
        Expanded(
          child: GridView.builder(
            padding: EdgeInsets.all(size.width * 0.035),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: size.width * 0.03,
              mainAxisSpacing: size.width * 0.03,
              childAspectRatio: 0.78,
            ),
            itemCount: allPlants.length,
            itemBuilder: (ctx, i) {
              final p = allPlants[i];
              return _ShopCard(
                plant: p,
                count: state.countOwned(p.id),
                canAfford: state.coins >= p.cost,
                onBuy: () {
                  final ok = context.read<DemoState>().buyPlant(p);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(ok
                        ? '${p.name} added to garden! 🌿'
                        : 'Not enough coins!'),
                    backgroundColor: ok
                        ? const Color(0xFF2D6A4F)
                        : Colors.red.shade400,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ));
                },
              );
            },
          ),
        ),
      ]),
    );
  }
}

class _ShopCard extends StatelessWidget {
  final Plant plant;
  final int count;
  final bool canAfford;
  final VoidCallback onBuy;

  const _ShopCard({
    required this.plant,
    required this.count,
    required this.canAfford,
    required this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: count > 0
                  ? [
                      const Color(0xFFD8F3DC),
                      const Color(0xFFF0FAF4)
                    ]
                  : [
                      const Color(0xFFFFFBF0),
                      const Color(0xFFFFF3E0)
                    ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: count > 0
                  ? const Color(0xFF52B788)
                  : Colors.grey.shade200,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 3),
              )
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                flex: 6,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 14, 12, 4),
                  child: Image.asset(
                    plant.imagePath,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                    errorBuilder: (_, __, ___) => Center(
                      child: Text(plant.emoji,
                          style: const TextStyle(fontSize: 52)),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  plant.name,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      color: Color(0xFF1B4332)),
                ),
              ),
              const SizedBox(height: 2),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  plant.description,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 10, color: Colors.grey.shade500),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
                child: GestureDetector(
                  onTap: canAfford ? onBuy : null,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: canAfford
                          ? const Color(0xFF2D6A4F)
                          : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset('assets/icons/coin.png',
                            width: 13,
                            height: 13,
                            filterQuality: FilterQuality.high,
                            errorBuilder: (_, __, ___) => Icon(
                                Icons.monetization_on_rounded,
                                color: canAfford
                                    ? Colors.white
                                    : Colors.grey,
                                size: 13)),
                        const SizedBox(width: 4),
                        Text(
                          'Buy · ${plant.cost}',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                            color: canAfford
                                ? Colors.white
                                : Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (count > 0)
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF2D6A4F),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('x$count',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800)),
            ),
          ),
      ],
    );
  }
}