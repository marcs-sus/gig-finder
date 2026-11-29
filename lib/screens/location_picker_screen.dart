// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_dragmarker/flutter_map_dragmarker.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/map.dart';

/// Result of [LocationPickerScreen]: a point, or `null` when cleared.
class LocationPickerResult {
  const LocationPickerResult(this.location);

  final LatLng? location;
}

/// Full-screen map used to pick an optional gig location.
class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key, this.initialLocation});

  final LatLng? initialLocation;

  static Future<LocationPickerResult?> show(
    BuildContext context, {
    LatLng? initialLocation,
  }) {
    return Navigator.of(context).push<LocationPickerResult>(
      MaterialPageRoute<LocationPickerResult>(
        builder: (_) => LocationPickerScreen(initialLocation: initialLocation),
      ),
    );
  }

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  static const String _tileUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  late LatLng? _selected = widget.initialLocation;

  void _confirm() {
    final point = _selected;
    if (point == null) {
      return;
    }
    Navigator.of(context).pop(LocationPickerResult(point));
  }

  void _clear() {
    Navigator.of(context).pop(const LocationPickerResult(null));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = _selected;

    return Scaffold(
      appBar: AppBar(title: const Text('Pick location')),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: selected ?? defaultMapCenter,
              initialZoom: selected == null
                  ? defaultMapZoom
                  : locationPickerZoom,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
              onTap: (_, point) => setState(() => _selected = point),
            ),
            children: [
              TileLayer(
                urlTemplate: _tileUrl,
                userAgentPackageName: 'com.example.gig_finder',
                maxNativeZoom: 19,
              ),
              if (selected != null)
                DragMarkers(
                  markers: [
                    DragMarker(
                      point: selected,
                      size: const Size(48, 48),
                      builder: (_, _, isDragging) => Icon(
                        isDragging ? Icons.edit_location : Icons.location_on,
                        size: 44,
                        color: theme.colorScheme.error,
                        shadows: const <Shadow>[
                          Shadow(blurRadius: 4, color: Colors.black45),
                        ],
                      ),
                      onDragUpdate: (_, latLng) => _selected = latLng,
                    ),
                  ],
                ),
              RichAttributionWidget(
                attributions: [
                  TextSourceAttribution(
                    'OpenStreetMap contributors',
                    onTap: () => launchUrl(
                      Uri.parse('https://openstreetmap.org/copyright'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  selected == null
                      ? 'Tap the map to place the pin.'
                      : 'Drag the pin or tap the map to move it.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            children: [
              if (selected != null)
                TextButton.icon(
                  onPressed: _clear,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Remove'),
                ),
              const Spacer(),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: selected == null ? null : _confirm,
                child: const Text('Use location'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
