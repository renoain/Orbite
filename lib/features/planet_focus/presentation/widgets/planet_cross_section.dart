import 'package:flutter/material.dart';
import 'package:orbite/core/theme/app_theme.dart';

class PlanetLayerInfo {
  const PlanetLayerInfo({
    required this.id,
    required this.name,
    required this.description,
    this.hotspotX,
    this.hotspotY,
    this.temperature,
    this.depth,
    this.composition,
    this.funFact,
    this.funFactIsPlanet = false,
    this.imageUrl,
  });

  factory PlanetLayerInfo.fromJson(
    Map<String, dynamic> json, {
    String? planetFunFact,
  }) {
    final hotspot = json['hotspot'];
    final layerFact = _readString(json['fun_fact']);
    final fallbackFact = _readString(planetFunFact);
    final fact = layerFact ?? fallbackFact;
    return PlanetLayerInfo(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      hotspotX: hotspot is Map ? (hotspot['x'] as num?)?.toDouble() : null,
      hotspotY: hotspot is Map ? (hotspot['y'] as num?)?.toDouble() : null,
      temperature: _readString(json['temperature_c']),
      depth: _readString(json['depth_km']),
      composition: _readString(json['composition']),
      funFact: fact,
      funFactIsPlanet: layerFact == null && fallbackFact != null,
      imageUrl: _readString(json['image_url']),
    );
  }

  static String? _readString(Object? value) {
    if (value is! String) return null;
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  final String id;
  final String name;
  final String description;
  final double? hotspotX;
  final double? hotspotY;
  final String? temperature;
  final String? depth;
  final String? composition;
  final String? funFact;
  final bool funFactIsPlanet;
  final String? imageUrl;

  bool get hasHotspot => hotspotX != null && hotspotY != null;
}

class PlanetCrossSection extends StatelessWidget {
  const PlanetCrossSection({
    super.key,
    required this.imageAsset,
    required this.layers,
    required this.selectedLayerId,
    required this.onLayerTap,
    required this.semanticLabel,
  });

  final String imageAsset;
  final List<PlanetLayerInfo> layers;
  final String? selectedLayerId;
  final ValueChanged<PlanetLayerInfo> onLayerTap;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final hotspots = layers.where((layer) => layer.hasHotspot).toList();
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.biggest.shortestSide;
        if (!side.isFinite || side <= 0) {
          return const SizedBox.shrink();
        }
        return SizedBox(
          width: side,
          height: side,
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  imageAsset,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.medium,
                  semanticLabel: semanticLabel,
                  errorBuilder: (context, error, stackTrace) {
                    return const _CrossSectionUnavailable();
                  },
                ),
              ),
              for (final layer in hotspots)
                _HotspotPosition(
                  layer: layer,
                  side: side,
                  selected: layer.id == selectedLayerId,
                  onTap: () => onLayerTap(layer),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _HotspotPosition extends StatelessWidget {
  const _HotspotPosition({
    required this.layer,
    required this.side,
    required this.selected,
    required this.onTap,
  });

  static const double _targetSize = 48;

  final PlanetLayerInfo layer;
  final double side;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final x = layer.hotspotX!.clamp(0.0, 1.0);
    final y = layer.hotspotY!.clamp(0.0, 1.0);
    final left = (x * side - _targetSize / 2).clamp(0.0, side - _targetSize);
    final top = (y * side - _targetSize / 2).clamp(0.0, side - _targetSize);

    return Positioned(
      left: left,
      top: top,
      width: _targetSize,
      height: _targetSize,
      child: Semantics(
        selected: selected,
        child: IconButton(
          tooltip: 'Detail lapisan ${layer.name}',
          onPressed: onTap,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(
            width: _targetSize,
            height: _targetSize,
          ),
          style: IconButton.styleFrom(
            backgroundColor: Colors.transparent,
            hoverColor: Colors.white.withValues(alpha: 0.08),
            focusColor: Colors.white.withValues(alpha: 0.2),
            highlightColor: Colors.white.withValues(alpha: 0.12),
          ),
          icon: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            width: selected ? 34 : 30,
            height: selected ? 34 : 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.secondary,
              border: Border.all(
                color: selected
                    ? Colors.white
                    : Colors.black.withValues(alpha: 0.7),
                width: selected ? 3 : 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Center(
              child: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withValues(alpha: 0.8),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CrossSectionUnavailable extends StatelessWidget {
  const _CrossSectionUnavailable();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.public_off, color: Colors.white54, size: 40),
          SizedBox(height: 8),
          Text(
            'Gambar irisan belum tersedia',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

Future<void> showLayerDetailSheet({
  required BuildContext context,
  required PlanetLayerInfo layer,
  required String planetName,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      final media = MediaQuery.of(sheetContext);
      return Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 640,
            maxHeight: media.size.height * 0.85,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                24,
                12,
                24,
                24 + media.viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white54,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.secondary.withValues(alpha: 0.16),
                        ),
                        child: const Icon(
                          Icons.layers_outlined,
                          color: AppColors.secondary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              layer.name,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Struktur dalam $planetName',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.white60,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Tutup',
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  if (layer.imageUrl != null) ...[
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: SizedBox(
                        width: double.infinity,
                        height: 140,
                        child: Image.asset(
                          layer.imageUrl!,
                          fit: BoxFit.cover,
                          semanticLabel: 'Ilustrasi lapisan ${layer.name}',
                          errorBuilder: (context, error, stackTrace) {
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    layer.description,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white70,
                      height: 1.5,
                    ),
                  ),
                  if (layer.temperature != null ||
                      layer.depth != null ||
                      layer.composition != null) ...[
                    const SizedBox(height: 16),
                    if (layer.temperature != null)
                      _LayerMetaRow(
                        icon: Icons.thermostat,
                        label: 'Suhu',
                        value: layer.temperature!,
                      ),
                    if (layer.depth != null)
                      _LayerMetaRow(
                        icon: Icons.vertical_align_bottom,
                        label: 'Kedalaman',
                        value: layer.depth!,
                      ),
                    if (layer.composition != null)
                      _LayerMetaRow(
                        icon: Icons.science_outlined,
                        label: 'Komposisi',
                        value: layer.composition!,
                      ),
                  ],
                  if (layer.funFact != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.secondary.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.lightbulb_outline,
                            color: AppColors.secondary,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  layer.funFactIsPlanet
                                      ? 'Fakta planet'
                                      : 'Fakta lapisan',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: AppColors.secondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  layer.funFact!,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: Colors.white70,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _LayerMetaRow extends StatelessWidget {
  const _LayerMetaRow({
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
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.white70),
          const SizedBox(width: 8),
          SizedBox(
            width: 92,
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
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
