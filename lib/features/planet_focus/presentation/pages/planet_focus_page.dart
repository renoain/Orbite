import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:orbite/app/di.dart';
import 'package:orbite/core/theme/app_theme.dart';
import 'package:orbite/features/planet_focus/presentation/widgets/planet_cross_section.dart';
import 'package:orbite/features/progress/domain/repositories/progress_repository.dart';

typedef PlanetLayerDataLoader = Future<Map<String, dynamic>> Function();

class PlanetFocusPage extends StatefulWidget {
  final String planetName;
  final String? planetId;
  final PlanetLayerDataLoader? loadLayerData;
  final ProgressRepository? progressRepository;

  const PlanetFocusPage({
    super.key,
    required this.planetName,
    this.planetId,
    this.loadLayerData,
    this.progressRepository,
  });

  @override
  State<PlanetFocusPage> createState() => _PlanetFocusPageState();
}

class _PlanetFocusPageState extends State<PlanetFocusPage> {
  static const _planetIds = [
    'mercury',
    'venus',
    'earth',
    'mars',
    'jupiter',
    'saturn',
    'uranus',
    'neptune',
  ];

  static const _planetNames = {
    'mercury': 'Merkurius',
    'venus': 'Venus',
    'earth': 'Bumi',
    'mars': 'Mars',
    'jupiter': 'Jupiter',
    'saturn': 'Saturnus',
    'uranus': 'Uranus',
    'neptune': 'Neptunus',
  };

  static const _interiorAssets = {
    'mercury': 'assets/images/interior/mercury_internal.png',
    'venus': 'assets/images/interior/venus_internal.png',
    'earth': 'assets/images/interior/earth_internal.png',
    'mars': 'assets/images/interior/mars_internal.png',
    'jupiter': 'assets/images/interior/jupiter_internal.png',
    'saturn': 'assets/images/interior/saturn_internal.png',
    'uranus': 'assets/images/interior/uranus_internal.png',
    'neptune': 'assets/images/interior/neptune_internal.png',
  };

  late int _planetIndex;
  int _selectedIndex = 0;
  bool _loading = true;
  bool _explored = false;
  String? _error;
  List<PlanetLayerInfo> _layers = const [];
  String _crossSectionAsset = 'assets/images/interior/earth_internal.png';

  @override
  void initState() {
    super.initState();
    final requestedId = widget.planetId;
    _planetIndex = _planetIds.indexOf(
      requestedId ?? _idFromName(widget.planetName),
    );
    if (_planetIndex < 0) _planetIndex = 2;
    unawaited(_loadLayers());
    unawaited(_loadExplored());
  }

  ProgressRepository get _progress =>
      widget.progressRepository ?? AppDependencies.progressRepository;

  Future<void> _loadExplored() async {
    final visited = await _progress.visitedPlanets();
    if (!mounted) return;
    setState(() => _explored = visited.contains(_planetName));
  }

  Future<void> _markExplored() async {
    await _progress.markExplored(_planetName);
    if (!mounted) return;
    setState(() => _explored = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$_planetName ditandai sudah dijelajahi. Paspor bertambah.',
        ),
      ),
    );
  }

  String _idFromName(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('merk')) return 'mercury';
    if (lower.contains('venus')) return 'venus';
    if (lower.contains('bumi') || lower.contains('earth')) return 'earth';
    if (lower.contains('mars')) return 'mars';
    if (lower.contains('jup')) return 'jupiter';
    if (lower.contains('sat')) return 'saturn';
    if (lower.contains('uran')) return 'uranus';
    if (lower.contains('nept')) return 'neptune';
    return 'earth';
  }

  String get _planetId => _planetIds[_planetIndex];
  String get _planetName => _planetNames[_planetId] ?? _planetId;

  PlanetLayerInfo get _selectedLayer {
    final index = _selectedIndex < _layers.length
        ? _selectedIndex
        : _layers.length - 1;
    return _layers[index];
  }

  Future<Map<String, dynamic>> _loadLayerDataFromBundle() async {
    final jsonString = await rootBundle.loadString('assets/mock/layers.json');
    return json.decode(jsonString) as Map<String, dynamic>;
  }

  Future<void> _loadLayers() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final planetId = _planetId;
    try {
      final loader = widget.loadLayerData ?? _loadLayerDataFromBundle;
      final data = await loader();
      final planetData = data[planetId] as Map<String, dynamic>?;
      final planetFact = planetData?['fun_fact'] as String?;
      final rawLayers =
          (planetData?['layers'] as List<dynamic>?) ?? const <dynamic>[];
      final layers = <PlanetLayerInfo>[
        for (final item in rawLayers)
          if (item is Map<String, dynamic>)
            PlanetLayerInfo.fromJson(item, planetFunFact: planetFact),
      ];
      if (!mounted) return;
      setState(() {
        _layers = layers;
        _selectedIndex = 0;
        _crossSectionAsset =
            (planetData?['cross_section_image'] as String?) ??
            _interiorAssets[planetId] ??
            _interiorAssets['earth']!;
        _loading = false;
      });
    } catch (error) {
      debugPrint('Gagal memuat lapisan $planetId: $error');
      if (!mounted) return;
      setState(() {
        _error = 'Data lapisan gagal dimuat.';
        _loading = false;
      });
    }
  }

  Future<void> _switchPlanet(int delta) async {
    if (_loading) return;
    final newIndex = _planetIndex + delta;
    if (newIndex < 0 || newIndex >= _planetIds.length) return;
    setState(() {
      _planetIndex = newIndex;
      _selectedIndex = 0;
    });
    unawaited(_loadExplored());
    await _loadLayers();
  }

  void _selectLayer(int index) {
    if (index < 0 || index >= _layers.length) return;
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
  }

  void _stepLayer(int delta) {
    if (_layers.isEmpty) return;
    final next = _selectedIndex + delta;
    if (next < 0 || next >= _layers.length) return;
    _selectLayer(next);
  }

  void _openLayerSheet(PlanetLayerInfo layer) {
    final index = _layers.indexWhere((item) => item.id == layer.id);
    if (index >= 0 && index != _selectedIndex) {
      setState(() => _selectedIndex = index);
    }
    unawaited(
      showLayerDetailSheet(
        context: context,
        layer: layer,
        planetName: _planetName,
      ),
    );
  }

  void _onHorizontalDrag(DragEndDetails details) {
    final velocity = details.primaryVelocity;
    if (velocity == null) return;
    if (velocity < -200) {
      unawaited(_switchPlanet(1));
    } else if (velocity > 200) {
      unawaited(_switchPlanet(-1));
    }
  }

  void _onVerticalDrag(DragEndDetails details) {
    final velocity = details.primaryVelocity;
    if (velocity == null) return;
    if (velocity < -200) {
      _stepLayer(1);
    } else if (velocity > 200) {
      _stepLayer(-1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(_planetName),
        actions: [
          IconButton(
            tooltip: 'Planet sebelumnya',
            onPressed: !_loading && _planetIndex > 0
                ? () => unawaited(_switchPlanet(-1))
                : null,
            icon: const Icon(Icons.chevron_left),
          ),
          IconButton(
            tooltip: 'Planet berikutnya',
            onPressed: !_loading && _planetIndex < _planetIds.length - 1
                ? () => unawaited(_switchPlanet(1))
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_loading) {
      return _LoadingState(planetName: _planetName);
    }
    if (_error != null) {
      return _FocusStateMessage(
        icon: Icons.cloud_off,
        title: 'Data lapisan tidak bisa dimuat',
        message: 'Periksa koneksi atau coba lagi.',
        actionLabel: 'Coba Lagi',
        onAction: _loadLayers,
      );
    }
    if (_layers.isEmpty) {
      return _FocusStateMessage(
        icon: Icons.layers_clear,
        title: 'Belum ada data lapisan',
        message: 'Data interior $_planetName belum tersedia.',
        actionLabel: 'Muat Ulang',
        onAction: _loadLayers,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 760;
        final imageArea = _buildImageArea();
        final infoPanel = _buildInfoPanel(context, _selectedLayer);

        if (isWide) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: imageArea),
                const SizedBox(width: 24),
                SizedBox(width: 360, child: infoPanel),
              ],
            ),
          );
        }

        return Column(
          children: [
            Expanded(child: imageArea),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: constraints.maxHeight * 0.46,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: infoPanel,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildImageArea() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 560,
                  maxHeight: 560,
                ),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onHorizontalDragEnd: _onHorizontalDrag,
                    onVerticalDragEnd: _onVerticalDrag,
                    child: PlanetCrossSection(
                      imageAsset: _crossSectionAsset,
                      layers: _layers,
                      selectedLayerId: _selectedLayer.id,
                      onLayerTap: _openLayerSheet,
                      semanticLabel: 'Irisan struktur dalam $_planetName',
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          SizedBox(
            width: 44,
            child: _LayerRail(
              layers: _layers,
              selectedIndex: _selectedIndex,
              onSelected: _selectLayer,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoPanel(BuildContext context, PlanetLayerInfo layer) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Struktur dalam',
              style: theme.textTheme.labelMedium?.copyWith(
                color: Colors.white60,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              layer.name,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              layer.description,
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.white70,
                height: 1.5,
              ),
            ),
            if (layer.temperature != null ||
                layer.depth != null ||
                layer.composition != null) ...[
              const SizedBox(height: 12),
              if (layer.temperature != null)
                _LayerMetaLine(
                  icon: Icons.thermostat,
                  label: 'Suhu',
                  value: layer.temperature!,
                ),
              if (layer.depth != null)
                _LayerMetaLine(
                  icon: Icons.vertical_align_bottom,
                  label: 'Kedalaman',
                  value: layer.depth!,
                ),
              if (layer.composition != null)
                _LayerMetaLine(
                  icon: Icons.science_outlined,
                  label: 'Komposisi',
                  value: layer.composition!,
                ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _openLayerSheet(layer),
                icon: const Icon(Icons.open_in_full, size: 18),
                label: Text('Detail lapisan ${layer.name}'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: _explored
                  ? OutlinedButton.icon(
                      onPressed: null,
                      icon: const Icon(Icons.check_circle),
                      label: const Text('Sudah Dijelajahi'),
                    )
                  : FilledButton.icon(
                      onPressed: _markExplored,
                      style: FilledButton.styleFrom(
                        backgroundColor: theme.colorScheme.secondary,
                        foregroundColor: Colors.black,
                        minimumSize: const Size.fromHeight(48),
                      ),
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Tandai Sudah Dijelajahi'),
                    ),
            ),
            const SizedBox(height: 12),
            Text(
              'Ketuk titik pada gambar untuk detail. Geser atas/bawah untuk pindah lapisan, kiri/kanan untuk ganti planet.',
              style: theme.textTheme.labelSmall?.copyWith(
                color: Colors.white60,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LayerRail extends StatelessWidget {
  const _LayerRail({
    required this.layers,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<PlanetLayerInfo> layers;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 44,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: 16,
                bottom: 16,
                child: Container(width: 2, color: Colors.white12),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < layers.length; i++)
                    Semantics(
                      button: true,
                      selected: i == selectedIndex,
                      label: 'Lapisan ${layers[i].name}',
                      child: IconButton(
                        tooltip: layers[i].name,
                        onPressed: () => onSelected(i),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints.tightFor(
                          width: 44,
                          height: 44,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          hoverColor: Colors.white.withValues(alpha: 0.08),
                          focusColor: Colors.white.withValues(alpha: 0.2),
                        ),
                        icon: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: i == selectedIndex ? 14 : 10,
                          height: i == selectedIndex ? 14 : 10,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i == selectedIndex
                                ? AppColors.secondary
                                : Colors.white54,
                            border: Border.all(
                              color: i == selectedIndex
                                  ? Colors.white
                                  : Colors.white70,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LayerMetaLine extends StatelessWidget {
  const _LayerMetaLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.white70),
          const SizedBox(width: 8),
          SizedBox(
            width: 86,
            child: Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState({required this.planetName});

  final String planetName;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            'Memuat lapisan $planetName...',
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _FocusStateMessage extends StatelessWidget {
  const _FocusStateMessage({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white54, size: 48),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white70,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton(onPressed: onAction, child: Text(actionLabel)),
            ],
          ),
        ),
      ),
    );
  }
}
