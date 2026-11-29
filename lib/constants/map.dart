import 'package:latlong2/latlong.dart';

/// Fallback center for the location picker when a gig has no pin yet.
///
/// Without geocoding we cannot derive a city's coordinates, so this points at
/// Itajaí, the project's home city.
const LatLng defaultMapCenter = LatLng(-26.9078, -48.6619);

/// Zoom used when browsing gigs.
const double defaultMapZoom = 13;

/// Zoom used when picking a precise location.
const double locationPickerZoom = 15;
