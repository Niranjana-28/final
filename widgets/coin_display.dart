import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/demo_state.dart';

class CoinDisplay extends StatelessWidget {
  const CoinDisplay({super.key});

  @override
  Widget build(BuildContext context) {
    final coins = context.watch<DemoState>().coins;
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Image.asset('assets/icons/coin.png',
          width: 24, height: 24,
          filterQuality: FilterQuality.high,
          errorBuilder: (_, __, ___) => const Icon(
              Icons.monetization_on_rounded,
              color: Color(0xFFFFD700), size: 24)),
        const SizedBox(width: 5),
        Text('$coins',
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 16,
            color: Colors.white,
            shadows: [Shadow(blurRadius: 4, color: Colors.black26)],
          )),
      ]),
    );
  }
}