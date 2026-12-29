// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// The map panel: listing markers on a flutter_map stage.
//
// The panel reads listing points from the listings query result on the bus,
// paints a marker per listing, and publishes a selection when a marker is
// tapped. The map is a rendering surface: the coordinates come from the
// service through the BFF proxy.

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:sentin8/sentin8.dart';

import '../app_context.dart';

/// The map panel.
class MapPanel extends StatefulWidget {
  /// Build the panel.
  const MapPanel({super.key});

  @override
  State<MapPanel> createState() => _MapPanelState();
}

class _MapPanelState extends State<MapPanel> {
  final MapController _controller = MapController();
  List<Map<String, dynamic>> _rows = <Map<String, dynamic>>[];
  LatLng _center = const LatLng(43.6532, -79.3832);

  @override
  void initState() {
    super.initState();
    final bus = Real8AppContextProvider.of(context)?.bus;
    bus?.subscribe<QueryResultEvent>(_onResult, replay: true);
  }

  void _onResult(QueryResultEvent event) {
    if (!mounted) return;
    setState(() => _rows = event.rows);
    // Centre on the first point when the result carries coordinates.
    for (final row in event.rows) {
      final lat = row['latitude'];
      final lng = row['longitude'];
      if (lat is num && lng is num) {
        setState(() => _center = LatLng(lat.toDouble(), lng.toDouble()));
        _controller.move(_center, _controller.camera.zoom);
        break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bus = Real8AppContextProvider.of(context)?.bus;
    final markers = <Marker>[];
    for (final row in _rows) {
      final lat = row['latitude'];
      final lng = row['longitude'];
      if (lat is! num || lng is! num) continue;
      final id = row['id'];
      markers.add(
        Marker(
          point: LatLng(lat.toDouble(), lng.toDouble()),
          width: 32,
          height: 32,
          child: GestureDetector(
            onTap: () {
              if (id != null) {
                bus?.emit(
                  SelectionChangedEvent(
                    kind: 'listing',
                    id: id.toString(),
                    source: 'map',
                  ),
                );
              }
            },
            child: const Icon(Icons.location_on, color: Colors.red, size: 30),
          ),
        ),
      );
    }
    return Stack(
      children: [
        FlutterMap(
          mapController: _controller,
          options: MapOptions(
            initialCenter: _center,
            initialZoom: 12,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'dev.sentin8.real8-app',
            ),
            MarkerLayer(markers: markers),
          ],
        ),
        Positioned(
          left: Sentin8Spacing.sm,
          bottom: Sentin8Spacing.sm,
          child: GlassPanel(
            child: Padding(
              padding: const EdgeInsets.all(Sentin8Spacing.sm),
              child: Text('${markers.length} listings'),
            ),
          ),
        ),
      ],
    );
  }
}
