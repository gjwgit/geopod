/// Map tile layer widget for GeoMap.
///
// Time-stamp: <2025-12-18 Miduo>
///
/// Copyright (C) 2025, Software Innovation Institute, ANU.
///
/// Licensed under the GNU General Public License, Version 3 (the "License").
///
/// License: https://opensource.org/license/gpl-3-0.

library;

import 'package:flutter_map/flutter_map.dart';
import 'package:material_ui/material_ui.dart';

import 'package:geopod/services/map_settings_service.dart';

/// Midnight colour matrix for dark mode.

const midnightMatrix = <double>[
  -0.33,
  -0.33,
  -0.33,
  0,
  255,
  -0.33,
  -0.33,
  -0.33,
  0,
  255,
  -0.33,
  -0.33,
  -0.33,
  0,
  255,
  0,
  0,
  0,
  1,
  0,
];

/// Builds the tile layer with optional dark mode filter.

Widget buildMapTileLayer({
  required MapSettings mapSettings,
  required TileProvider tileProvider,
  required bool applyFilter,
}) {
  return ColorFiltered(
    colorFilter: applyFilter
        ? const ColorFilter.matrix(midnightMatrix)
        : const ColorFilter.mode(Colors.transparent, BlendMode.dst),
    child: TileLayer(
      // Use ObjectKey with tileProvider to ensure fresh TileLayer when provider changes
      // This prevents widget reuse issues when app resumes with a new provider.
      key: ObjectKey(tileProvider),
      urlTemplate: mapSettings.mapSource.urlTemplate,
      subdomains: mapSettings.mapSource.subdomains,
      userAgentPackageName: 'com.togaware.geopod',
      tileProvider: tileProvider,
      keepBuffer: 1,
      panBuffer: 1,
      maxZoom: 19,
      maxNativeZoom: mapSettings.mapSource.maxNativeZoom,
      retinaMode: false,
      tileUpdateTransformer: TileUpdateTransformers.throttle(
        const Duration(milliseconds: 100),
      ),
    ),
  );
}
