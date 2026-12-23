/// Core map widget builder for GeoMapWidget.
///
// Time-stamp: <Wednesday 2025-12-18 08:22:27 +1100 Graham Williams>
///
/// Copyright (C) 2025, Software Innovation Institute, ANU.
///
/// Licensed under the GNU General Public License, Version 3 (the "License").
///
/// License: https://opensource.org/license/gpl-3-0.

library;

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'package:geopod/services/map_settings_service.dart';
import 'package:geopod/widgets/map/map_tile_layer.dart';
import 'package:geopod/widgets/map/marker_data.dart';
import 'package:geopod/widgets/map/places_marker_layer.dart';
import 'package:geopod/widgets/map/user_location_marker_layer.dart';

/// Builds the core FlutterMap widget with all layers.
///
/// Performance optimisations:
/// - Uses RepaintBoundary to isolate map repaints from overlay UI
/// - Defers marker layer updates when not animating.

Widget buildFlutterMapWidget({
  required MapController mapController,
  required Animation<double> fadeAnimation,
  required MapSettings mapSettings,
  required TileProvider tileProvider,
  required bool applyFilter,
  required List<MarkerData> filteredMarkers,
  required bool shouldAnimate,
  required void Function(TapPosition, LatLng) onTap,
  required void Function(TapPosition, LatLng) onLongPress,
  required void Function(MapCamera, bool) onPositionChanged,
  required void Function(MarkerData) onDeletePlace,
  required void Function(MarkerData) onEditPlace,
  required BuildContext context,
  required LatLng initialCenter,
  required double initialZoom,
  required LatLng? userLocation,
  LatLng? searchLocation,
  void Function()? onSearchMarkerTap,
  double? maxZoom,
}) {
  return RepaintBoundary(
    child: FadeTransition(
      opacity: fadeAnimation,
      child: FlutterMap(
        // Remove key to allow FlutterMap to properly handle tileProvider changes
        // The TileLayer's ObjectKey will handle proper recreation when needed.
        mapController: mapController,
        options: MapOptions(
          initialCenter: initialCenter,
          initialZoom: initialZoom,
          minZoom: 3.0,
          maxZoom: maxZoom ?? mapSettings.mapSource.maxNativeZoom.toDouble(),

          // Constrain latitude to ±85.11° (Web Mercator projection limits)
          // Longitude is unrestricted to allow horizontal map wrapping.
          cameraConstraint: const CameraConstraint.containLatitude(
            85.051129,
            -85.051129,
          ),
          onTap: onTap,
          onLongPress: onLongPress,
          onPositionChanged: onPositionChanged,
        ),
        children: [
          buildMapTileLayer(
            mapSettings: mapSettings,
            tileProvider: tileProvider,
            applyFilter: applyFilter,
          ),

          // NOTE: Do NOT wrap MarkerLayer in RepaintBoundary.
          // flutter_map 8.x uses MobileLayerTransformer to apply a GPU transform
          // to move layers during panning. A RepaintBoundary creates a separate
          // composited layer that does not automatically inherit this transform,
          // causing markers to appear detached from the map during fast drags.
          buildPlacesMarkerLayer(
            context: context,
            markers: filteredMarkers,
            shouldAnimate: shouldAnimate,
            onDelete: onDeletePlace,
            onEdit: onEditPlace,
          ),

          // Special (temporary) marker for a location found via search. Tapping
          // it lets the user save the location as a place.
          if (searchLocation != null)
            MarkerLayer(
              markers: [
                Marker(
                  point: searchLocation,
                  width: 44,
                  height: 44,
                  alignment: Alignment.topCenter,
                  child: GestureDetector(
                    onTap: onSearchMarkerTap,
                    child: const Tooltip(
                      message: 'Tap to save this location',
                      child: Icon(
                        Icons.location_on,
                        color: Colors.red,
                        size: 44,
                        shadows: [Shadow(blurRadius: 4, color: Colors.black54)],
                      ),
                    ),
                  ),
                ),
              ],
            ),

          // User location marker layer (always on top)
          ...() {
            final userLocationLayer = buildUserLocationMarkerLayer(
              userLocation: userLocation,
            );
            if (userLocationLayer == null) return const <Widget>[];
            return [RepaintBoundary(child: userLocationLayer)];
          }(),
        ],
      ),
    ),
  );
}

/// Builds the loading indicator overlay.

Widget buildLoadingIndicator({required bool isLoading}) {
  if (!isLoading) return const SizedBox.shrink();
  return const Positioned(
    top: 0,
    left: 0,
    right: 0,
    child: LinearProgressIndicator(
      backgroundColor: Colors.transparent,
      color: Colors.green,
    ),
  );
}
