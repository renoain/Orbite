import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orbite/app/di.dart';
import 'package:orbite/features/solar_system/presentation/widgets/rotating_planet_3d.dart';
import 'package:orbite/features/solar_system/domain/entities/planet_summary.dart';

class LearnPlanet {
  const LearnPlanet({
    required this.name,
    required this.description,
    required this.texture,
  });

  final String name;
  final String description;
  final String texture;
}

class LearnPage extends StatefulWidget {
  const LearnPage({
    super.key,
    this.isActive = true,
    this.loadPlanets,
  });

  final bool isActive;
  final Future<List<PlanetSummary>> Function()? loadPlanets;

  @override
State<LearnPage> createState() => _LearnPageState();
}

class _LearnPageState extends State<LearnPage> {
  List<LearnPlanet> _planets = const [];
  Set<String> _visited = const <String>{};
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant LearnPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _refreshProgress();
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final loader = widget.loadPlanets ?? AppDependencies.getPlanets.call;
      final summaries = await loader();
      final planets = <LearnPlanet>[
        for (final summary in summaries)
          if (summary.displayName != 'Matahari')
            LearnPlanet(
              name: summary.displayName,
              description: summary.description,
              texture: summary.textureUrl.isNotEmpty
                  ? summary.textureUrl
                  : summary.imageUrl,
            ),
      ];
      final prefs = await SharedPreferences.getInstance();
      final visited = prefs.getStringList('visited_planets') ?? const <String>[];
      if (!mounted) return;
      setState(() {
        _planets = planets;
        _visited = visited.toSet();
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Data planet tidak bisa dimuat.';
      });
    }
  }

  Future<void> _refreshProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _visited = (prefs.getStringList('visited_planets') ?? const <String>[])
            .toSet();
      });
    } catch (_) {
      return;
    }
  }

  LearnPlanet? get _featuredPlanet {
    if (_planets.isEmpty) return null;
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year)).inDays;
    return _planets[dayOfYear % _planets.length];
  }

  void _openPlanet(String name) {
    Navigator.pushNamed(context, '/focus', arguments: name).then((_) {
      if (mounted) _refreshProgress();
    });
  }

  void _openRoute(String route) {
    Navigator.pushNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (_loading) {
      return const _LearnLoading();
    }
    if (_error != null) {
      return SafeArea(
        child: _ErrorState(
          title: 'Planet tidak bisa dimuat',
          message: _error!,
          onRetry: _load,
        ),
      );
    }
    if (_planets.isEmpty) {
      return const SafeArea(child: _EmptyState());
    }

    final featured = _featuredPlanet!;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Container(
      color: Color(0xFF0B0B0B),
      child: ListView(
        padding: EdgeInsets.only(bottom: bottomInset + 104),
        children: [
          Center(
            child: RotatingPlanet3D(
              texturePath: featured.texture.isNotEmpty
                  ? featured.texture
                  : 'assets/textures/planet_earth_jpg.jpg',
              size: 150,
            ),
          ),
          _Section(
            title: 'Planet Hari Ini',
            child: _FeaturedPlanetCard(
              planet: featured,
              onTap: () => _openPlanet(featured.name),
            ),
          ),
          _Section(
            title: 'Menu',
            child: _QuickMenu(
              onOpenRoute: _openRoute,
              onOpenFocus: () => _openPlanet(featured.name),
            ),
          ),
          _Section(
            title: 'Paspor Planet',
            child: _PassportChips(
              planets: _planets,
              visited: _visited,
              onOpen: _openPlanet,
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _FeaturedPlanetCard extends StatelessWidget {
  const _FeaturedPlanetCard({required this.planet, required this.onTap});

  final LearnPlanet planet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Text(
        planet.name,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _QuickMenu extends StatelessWidget {
  const _QuickMenu({required this.onOpenRoute, required this.onOpenFocus});

  final ValueChanged<String> onOpenRoute;
  final VoidCallback onOpenFocus;

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        label: 'Pelajari Planet',
        note: 'Mengenali planet di tata surya',
        icon: Icons.remove,
        onTap: () => onOpenRoute('/planets'),
      ),
      (
        label: 'Daftar Planet',
        note: 'Semua planet',
        icon: Icons.public,
        onTap: () => onOpenRoute('/planets'),
      ),
      (
        label: 'Bandingkan',
        note: 'Ukuran & jarak',
        icon: Icons.compare_arrows,
        onTap: () => onOpenRoute('/compare'),
      ),
      (
        label: 'Musim Bumi',
        note: 'Kemiringan sumbu',
        icon: Icons.wb_sunny,
        onTap: () => onOpenRoute('/seasons'),
      ),
      (
        label: 'Gerhana 3D',
        note: 'Matahari, Bumi, Bulan',
        icon: Icons.contrast,
        onTap: () => onOpenRoute('/eclipse'),
      ),
      (
        label: 'Trivia',
        note: 'Kuis singkat',
        icon: Icons.quiz,
        onTap: () => onOpenRoute('/trivia'),
      ),
      (
        label: 'Focus',
        note: 'Planet terpilih',
        icon: Icons.center_focus_strong,
        onTap: onOpenFocus,
      ),
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: 124,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return _QuickMenuCard(
          label: item.label,
          note: item.note,
          icon: item.icon,
          onTap: item.onTap,
        );
      },
    );
  }
}

class _QuickMenuCard extends StatefulWidget {
  const _QuickMenuCard({
    required this.label,
    required this.note,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String note;
  final IconData icon;
  final VoidCallback onTap;

  @override
  State<_QuickMenuCard> createState() => _QuickMenuCardState();
}

class _QuickMenuCardState extends State<_QuickMenuCard> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 120));
    _scaleAnimation = Tween<double>(begin: 1, end: 0.95).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
    if (value) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Semantics(
      button: true,
      excludeSemantics: true,
      label: '${widget.label}. ${widget.note}',
      child: Material(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          borderRadius: BorderRadius.circular(16),
          child: AnimatedBuilder(
            animation: _scaleAnimation,
            child: Container(
              width: 80,
              height: 124,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: isDark
                    ? LinearGradient(
                        colors: [Color(0xFF1A1A1A), Color(0xFF2A2A2A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
              ),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      widget.icon,
                      size: 32,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      widget.note,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.white70,
                        fontSize: 10,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            builder: (context, child) => Transform.scale(
              scale: _scaleAnimation.value,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _PassportChips extends StatelessWidget {
  const _PassportChips({
    required this.planets,
    required this.visited,
    required this.onOpen,
  });

  final List<LearnPlanet> planets;
  final Set<String> visited;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.secondary;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final planet in planets)
          ActionChip(
            avatar: visited.contains(planet.name)
                ? Icon(Icons.check, size: 16, color: accent)
                : null,
            label: Text(planet.name),
            onPressed: () => onOpen(planet.name),
            backgroundColor: const Color(0xFF1A1A1A),
            side: const BorderSide(color: Color(0xFF2A2A2A)),
            labelStyle: TextStyle(
              color: visited.contains(planet.name)
                  ? Colors.white
                  : Colors.white70,
              fontSize: 12,
            ),
          ),
      ],
    );
  }
}

class _LearnLoading extends StatelessWidget {
  const _LearnLoading();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Memuat halaman belajar',
      child: const Center(child: CircularProgressIndicator()),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.title,
    required this.message,
    required this.onRetry,
  });

  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off, size: 48, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            OutlinedButton(onPressed: onRetry, child: const Text('Coba Lagi')),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.public_off,
              size: 64,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'Belum ada data planet',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Data planet akan muncul setelah muat.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}