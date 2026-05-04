import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/demo_state.dart';
import '../widgets/coin_display.dart';
import 'shop_screen.dart';

// ── Constants ──────────────────────────────────────────────────────

const int kGridCols = 5;
const int kGridRows = 4;

// Isometric tile dimensions
const double kTileW = 72.0; // full width of diamond
const double kTileH = 36.0; // full height of diamond (half of width)

// ── Coordinate helpers ─────────────────────────────────────────────

/// Converts grid (col, row) → isometric screen offset relative to
/// the top-centre of the grid origin.
Offset isoProject(int col, int row) {
  final sx = (col - row) * kTileW / 2;
  final sy = (col + row) * kTileH / 2;
  return Offset(sx, sy);
}

/// Total pixel size the whole grid occupies.
Size isoGridSize() {
  // Bottom-most tile: (0, kGridRows-1) and (kGridCols-1, 0)
  final maxX = ((kGridCols - 1) + (kGridRows - 1)) * kTileW / 2;
  final maxY = ((kGridCols - 1) + (kGridRows - 1)) * kTileH / 2;
  return Size(maxX, maxY + kTileH);
}

// ── GardenScreen ───────────────────────────────────────────────────

class GardenScreen extends StatelessWidget {
  const GardenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DemoState>();
    final ownedPlants = state.ownedPlants;

    return Scaffold(
      backgroundColor: const Color(0xFF1A3A2A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A3A2A),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Row(children: [
          Text('🌻', style: TextStyle(fontSize: 22)),
          SizedBox(width: 8),
          Text(
            'My Garden',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 20,
              color: Colors.white,
            ),
          ),
        ]),
        actions: const [CoinDisplay()],
      ),
      body: ownedPlants.isEmpty
          ? _EmptyGarden()
          : _IsoGridGarden(ownedPlants: ownedPlants),
    );
  }
}

// ── Empty state ────────────────────────────────────────────────────

class _EmptyGarden extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('🪴', style: TextStyle(fontSize: 80)),
            const SizedBox(height: 20),
            const Text(
              'Your garden is empty',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Focus to earn coins,\nthen grow your garden!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.6),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF52B788),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              icon: const Icon(Icons.shopping_cart_rounded, size: 18),
              label: const Text(
                'Visit Shop',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ShopScreen()),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

// ── Isometric Grid Garden ──────────────────────────────────────────

class _IsoGridGarden extends StatefulWidget {
  final List<OwnedPlant> ownedPlants;
  const _IsoGridGarden({required this.ownedPlants});

  @override
  State<_IsoGridGarden> createState() => _IsoGridGardenState();
}

class _IsoGridGardenState extends State<_IsoGridGarden>
    with TickerProviderStateMixin {
  // plantId per tile slot; null = empty
  final Map<int, String> _grid = {}; // key = col * 100 + row

  late List<AnimationController> _swayControllers;
  final _random = Random();

  // Track which tile is hovered / selected (for highlight)
  int? _hoveredKey;

  @override
  void initState() {
    super.initState();
    _placePlants();
    _buildSwayControllers();
  }

  @override
  void didUpdateWidget(_IsoGridGarden old) {
    super.didUpdateWidget(old);
    if (widget.ownedPlants.length != old.ownedPlants.length) {
      _placePlants();
      for (final c in _swayControllers) c.dispose();
      _buildSwayControllers();
    }
  }

  void _placePlants() {
    _grid.clear();
    final slots = <int>[];
    for (int c = 0; c < kGridCols; c++) {
      for (int r = 0; r < kGridRows; r++) {
        slots.add(_key(c, r));
      }
    }
    slots.shuffle(_random);

    for (int i = 0;
        i < widget.ownedPlants.length && i < slots.length;
        i++) {
      _grid[slots[i]] = widget.ownedPlants[i].plantId;
    }
  }

  void _buildSwayControllers() {
    _swayControllers = List.generate(widget.ownedPlants.length, (_) {
      return AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 1600 + _random.nextInt(800)),
      )..repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    for (final c in _swayControllers) c.dispose();
    super.dispose();
  }

  int _key(int col, int row) => col * 100 + row;

  Plant? _getPlant(String plantId) {
    try {
      return allPlants.firstWhere((p) => p.id == plantId);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final gridSize = isoGridSize();

    return SafeArea(
      child: Column(children: [
        // Stats bar
        _StatsBar(
          plantCount: widget.ownedPlants.length,
          speciesCount:
              widget.ownedPlants.map((p) => p.plantId).toSet().length,
        ),

        // Garden canvas
        Expanded(
          child: LayoutBuilder(builder: (ctx, constraints) {
            final availW = constraints.maxWidth;
            final availH = constraints.maxHeight;

            // Centre the iso grid in available space
            // originX = centre horizontally; leave some vertical padding
            final originX = availW / 2;
            final originY = availH * 0.18;

            // Build tile list sorted by depth (col+row ascending)
            final tileKeys = <int>[];
            for (int c = 0; c < kGridCols; c++) {
              for (int r = 0; r < kGridRows; r++) {
                tileKeys.add(_key(c, r));
              }
            }
            // Sort: lower col+row → draw first (back to front)
            tileKeys.sort((a, b) {
              final ac = a ~/ 100, ar = a % 100;
              final bc = b ~/ 100, br = b % 100;
              return (ac + ar).compareTo(bc + br);
            });

            // Collect plant widgets with their sort key
            int plantIndex = 0;
            

            return Stack(clipBehavior: Clip.none, children: [
              // Background gradient sky
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF0F2318),
                      Color(0xFF1A3A2A),
                    ],
                  ),
                ),
              ),

              // Subtle star-like dots in the background
              ...List.generate(18, (i) {
                final x = (i * 37 + 11) % availW.toInt();
                final y = (i * 53 + 7) % (availH * 0.3).toInt();
                return Positioned(
                  left: x.toDouble(),
                  top: y.toDouble(),
                  child: Container(
                    width: 2,
                    height: 2,
                    decoration: BoxDecoration(
                      color: Colors.white
                          .withOpacity(0.08 + (i % 3) * 0.04),
                      shape: BoxShape.circle,
                    ),
                  ),
                );
              }),

              // Tiles (back to front)
              ...tileKeys.map((key) {
                final col = key ~/ 100;
                final row = key % 100;
                final iso = isoProject(col, row);
                final screenX = originX + iso.dx;
                final screenY = originY + iso.dy;
                final isHovered = _hoveredKey == key;

                return Positioned(
                  left: screenX - kTileW / 2,
                  top: screenY,
                  child: GestureDetector(
                    onTap: () =>
                        setState(() => _hoveredKey = key),
                    child: _IsoTile(highlighted: isHovered),
                  ),
                );
              }),

              // Plants (also back to front)
              ...(() {
                final widgets = <Widget>[];
                for (final key in tileKeys) {
                  final plantId = _grid[key];
                  if (plantId == null) continue;
                  final plant = _getPlant(plantId);
                  if (plant == null) continue;

                  final col = key ~/ 100;
                  final row = key % 100;
                  final iso = isoProject(col, row);
                  final screenX = originX + iso.dx;
                  final screenY = originY + iso.dy;

                  final ctrl = plantIndex < _swayControllers.length
                      ? _swayControllers[plantIndex]
                      : _swayControllers.last;
                  plantIndex++;

                  // Plant size: consistent base size across grid
                  const plantSize = kTileW * 1.1;

                  widgets.add(Positioned(
                    // Centre plant horizontally on tile centre
                    // Anchor bottom of plant to top of tile
                    left: screenX - plantSize / 2,
                    top: screenY - plantSize + kTileH * 0.25,
                    child: AnimatedBuilder(
                      animation: ctrl,
                      builder: (_, child) => Transform.rotate(
                        angle: (ctrl.value - 0.5) * 0.06,
                        alignment: Alignment.bottomCenter,
                        child: child,
                      ),
                      child: SizedBox(
                        width: plantSize,
                        height: plantSize,
                        child: plant.imagePath.isNotEmpty
                            ? Image.asset(
                                plant.imagePath,
                                width: plantSize,
                                height: plantSize,
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.high,
                                errorBuilder: (_, __, ___) => Center(
                                  child: Text(
                                    plant.emoji,
                                    style: TextStyle(
                                        fontSize: plantSize * 0.55),
                                  ),
                                ),
                              )
                            : Center(
                                child: Text(
                                  plant.emoji,
                                  style: TextStyle(
                                      fontSize: plantSize * 0.55),
                                ),
                              ),
                      ),
                    ),
                  ));
                }
                return widgets;
              })(),
            ]);
          }),
        ),
      ]),
    );
  }
}

// ── Iso Tile Widget ────────────────────────────────────────────────

class _IsoTile extends StatelessWidget {
  final bool highlighted;
  const _IsoTile({this.highlighted = false});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(kTileW, kTileH),
      painter: _IsoTilePainter(highlighted: highlighted),
    );
  }
}

class _IsoTilePainter extends CustomPainter {
  final bool highlighted;
  const _IsoTilePainter({required this.highlighted});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Diamond path: top, right, bottom, left
    final path = Path()
      ..moveTo(w / 2, 0)
      ..lineTo(w, h / 2)
      ..lineTo(w / 2, h)
      ..lineTo(0, h / 2)
      ..close();

    // Top face fill
    final fillColor = highlighted
        ? const Color(0xFF7EE8A2)
        : const Color(0xFF3D7A57);
    canvas.drawPath(path, Paint()..color = fillColor);

    // Left side face (depth illusion)
    final leftFace = Path()
      ..moveTo(0, h / 2)
      ..lineTo(w / 2, h)
      ..lineTo(w / 2, h + 10)
      ..lineTo(0, h / 2 + 10)
      ..close();
    canvas.drawPath(
      leftFace,
      Paint()..color = const Color(0xFF1E4D34),
    );

    // Right side face
    final rightFace = Path()
      ..moveTo(w, h / 2)
      ..lineTo(w / 2, h)
      ..lineTo(w / 2, h + 10)
      ..lineTo(w, h / 2 + 10)
      ..close();
    canvas.drawPath(
      rightFace,
      Paint()..color = const Color(0xFF2A5E40),
    );

    // Outline
    canvas.drawPath(
      path,
      Paint()
        ..color = highlighted
            ? const Color(0xFFB2F5CB)
            : const Color(0xFF52B788)
        ..style = PaintingStyle.stroke
        ..strokeWidth = highlighted ? 1.5 : 0.8,
    );
  }

  @override
  bool shouldRepaint(_IsoTilePainter old) =>
      old.highlighted != highlighted;
}

// ── Stats Bar ──────────────────────────────────────────────────────

class _StatsBar extends StatelessWidget {
  final int plantCount;
  final int speciesCount;
  const _StatsBar(
      {required this.plantCount, required this.speciesCount});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.25),
      padding:
          const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
      child: Row(children: [
        const Text('🌿', style: TextStyle(fontSize: 16)),
        const SizedBox(width: 8),
        Text(
          '$plantCount plant${plantCount == 1 ? '' : 's'} growing',
          style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: Colors.white,
              fontSize: 14),
        ),
        const Spacer(),
        Text(
          '$speciesCount species',
          style: TextStyle(
              color: Colors.white.withOpacity(0.6), fontSize: 13),
        ),
      ]),
    );
  }
}