import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orbite/core/theme/app_theme.dart';

class HomeTutorialKeys {
  final GlobalKey hero = GlobalKey(debugLabel: 'home-tutorial-hero');
  final GlobalKey menu = GlobalKey(debugLabel: 'home-tutorial-menu');
  final GlobalKey passport = GlobalKey(debugLabel: 'home-tutorial-passport');
  final GlobalKey navbar = GlobalKey(debugLabel: 'home-tutorial-navbar');
}

class HomeTutorialStep {
  const HomeTutorialStep({
    required this.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  final GlobalKey key;
  final IconData icon;
  final String title;
  final String description;
}

class HomeTutorial {
  HomeTutorial._();

  static const storageKey = 'hasSeenHomeTutorial';

  static List<HomeTutorialStep> stepsFor(HomeTutorialKeys keys) {
    return [
      HomeTutorialStep(
        key: keys.hero,
        icon: Icons.public,
        title: 'Planet hari ini',
        description:
            'Ini planet rekomendasi untukmu hari ini. Ketuk untuk membuka '
            'tampilan detailnya.',
      ),
      HomeTutorialStep(
        key: keys.menu,
        icon: Icons.explore_outlined,
        title: 'Menu jelajah',
        description:
            'Dari sini kamu bisa membuka tata surya 3D, fase bulan, musim, '
            'gerhana, dan peta konstelasi.',
      ),
      HomeTutorialStep(
        key: keys.passport,
        icon: Icons.flag_outlined,
        title: 'Paspor planet',
        description:
            'Setiap planet yang kamu kunjungi tercatat di sini. Kumpulkan '
            'semuanya!',
      ),
      HomeTutorialStep(
        key: keys.navbar,
        icon: Icons.touch_app_outlined,
        title: 'Navigasi bawah',
        description:
            'Pakai navigasi ini untuk berpindah antara Explore, Learn, Trivia, '
            'dan Settings.',
      ),
    ];
  }

  static Future<bool> hasBeenSeen() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(storageKey) ?? false;
  }

  static Future<void> markSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(storageKey, true);
  }

  static Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(storageKey);
  }

  static Future<void> show(BuildContext context, HomeTutorialKeys keys) async {
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Tutorial Orbite',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (_, _, _) => HomeTutorialOverlay(steps: stepsFor(keys)),
      transitionBuilder: (_, animation, _, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
    await markSeen();
  }
}

class HomeTutorialOverlay extends StatefulWidget {
  const HomeTutorialOverlay({super.key, required this.steps});

  final List<HomeTutorialStep> steps;

  @override
  State<HomeTutorialOverlay> createState() => _HomeTutorialOverlayState();
}

class _HomeTutorialOverlayState extends State<HomeTutorialOverlay> {
  int _index = 0;
  Rect? _targetRect;

  bool get _isLast => _index == widget.steps.length - 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _goTo(0));
  }

  Future<void> _goTo(int index) async {
    if (index < 0 || index >= widget.steps.length) return;

    final targetContext = widget.steps[index].key.currentContext;
    if (targetContext != null) {
      await Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        alignment: 0.5,
      );
    }
    if (!mounted) return;

    final renderObject = widget.steps[index].key.currentContext
        ?.findRenderObject();
    Rect? rect;
    if (renderObject is RenderBox && renderObject.hasSize) {
      rect = renderObject.localToGlobal(Offset.zero) & renderObject.size;
    }

    setState(() {
      _index = index;
      _targetRect = rect;
    });
  }

  void _close() => Navigator.of(context).pop();

  void _next() {
    if (_isLast) {
      _close();
    } else {
      _goTo(_index + 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final size = media.size;
    final step = widget.steps[_index];
    final rect = _targetRect;

    final safeTop = media.padding.top;
    final safeBottom = media.padding.bottom;
    final cardWidth = math.min(360.0, size.width - 32);

    final spaceAbove = rect == null ? size.height / 2 : rect.top - safeTop;
    final spaceBelow = rect == null
        ? size.height / 2
        : size.height - safeBottom - rect.bottom;
    final cardAtTop = rect != null && spaceAbove > spaceBelow;

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {},
              child: CustomPaint(painter: _TutorialHolePainter(rect: rect)),
            ),
          ),
          if (rect != null)
            Positioned(
              left: rect.left - 6,
              top: rect.top - 6,
              width: rect.width + 12,
              height: rect.height + 12,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.secondary, width: 2),
                  ),
                ),
              ),
            ),
          Positioned(
            left: (size.width - cardWidth) / 2,
            top: cardAtTop ? safeTop + 20 : null,
            bottom: cardAtTop ? null : safeBottom + 20,
            width: cardWidth,
            child: _TutorialCard(
              step: step,
              index: _index,
              total: widget.steps.length,
              isLast: _isLast,
              onNext: _next,
              onSkip: _close,
            ),
          ),
        ],
      ),
    );
  }
}

class _TutorialHolePainter extends CustomPainter {
  const _TutorialHolePainter({this.rect});

  final Rect? rect;

  @override
  void paint(Canvas canvas, Size size) {
    var overlay = Path()..addRect(Offset.zero & size);
    final hole = rect;
    if (hole != null) {
      final punched = Path()
        ..addRRect(
          RRect.fromRectAndRadius(hole.inflate(6), const Radius.circular(20)),
        );
      overlay = Path.combine(PathOperation.difference, overlay, punched);
    }
    canvas.drawPath(
      overlay,
      Paint()..color = Colors.black.withValues(alpha: 0.78),
    );
  }

  @override
  bool shouldRepaint(_TutorialHolePainter oldDelegate) =>
      oldDelegate.rect != rect;
}

class _TutorialCard extends StatelessWidget {
  const _TutorialCard({
    required this.step,
    required this.index,
    required this.total,
    required this.isLast,
    required this.onNext,
    required this.onSkip,
  });

  final HomeTutorialStep step;
  final int index;
  final int total;
  final bool isLast;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
      decoration: BoxDecoration(
        color: const Color(0xFF16181D),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(step.icon, color: AppColors.secondary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  step.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${index + 1}/$total',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.55),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            step.description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.78),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              TextButton(
                onPressed: onSkip,
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white.withValues(alpha: 0.62),
                  minimumSize: const Size(48, 44),
                ),
                child: const Text('Lewati'),
              ),
              const Spacer(),
              FilledButton(
                onPressed: onNext,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  foregroundColor: Colors.black,
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  isLast ? 'Selesai' : 'Lanjut',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
