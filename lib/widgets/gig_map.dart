// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/map.dart';
import '../models/gig_model.dart';

/// Read-only OSM map with one marker per located gig.
class GigMap extends StatelessWidget {
  const GigMap({super.key, required this.gigs, required this.onGigTap});

  final List<GigModel> gigs;
  final ValueChanged<GigModel> onGigTap;

  static const String _tileUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final located = gigs
        .where((gig) => gig.location != null)
        .toList(growable: false);
    final center = _centerOf(located);

    return FlutterMap(
      options: MapOptions(
        initialCenter: center,
        initialZoom: defaultMapZoom,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: _tileUrl,
          userAgentPackageName: 'com.example.gig_finder',
          maxNativeZoom: 19,
        ),
        MarkerLayer(
          markers: [
            for (final gig in located)
              Marker(
                point: LatLng(
                  gig.location!.latitude,
                  gig.location!.longitude,
                ),
                width: 44,
                height: 44,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onGigTap(gig),
                  child: Tooltip(
                    message: gig.title,
                    child: Icon(
                      Icons.location_on,
                      size: 40,
                      color: theme.colorScheme.primary,
                      shadows: const <Shadow>[
                        Shadow(blurRadius: 4, color: Colors.black45),
                      ],
                    ),
                  ),
                ),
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
    );
  }

  /// Averages the marker positions so a city's gigs stay in view.
  static LatLng _centerOf(List<GigModel> located) {
    if (located.isEmpty) {
      return defaultMapCenter;
    }

    var latitude = 0.0;
    var longitude = 0.0;
    for (final gig in located) {
      latitude += gig.location!.latitude;
      longitude += gig.location!.longitude;
    }

    return LatLng(latitude / located.length, longitude / located.length);
  }
}
