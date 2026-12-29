// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// The globe panel: the listing points on an orthographic globe projection.
// Built on CustomPaint with no third-party 3D dependency: the points come from
// the query result on the bus.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sentin8/sentin8.dart';

import '../app_context.dart';
import '../domain/sun.dart';

/// The globe panel.
class GlobePanel extends StatefulWidget {
  /// Build the panel.
  const GlobePanel({super.key});

  @override
  State<GlobePanel> createState() => _GlobePanelState();
}

class _GlobePanelState extends State<GlobePanel> {
  List<Map<String, dynamic>> _rows = <Map<String, dynamic>>[];
  double _rotation = 0;

  @override
  void initState() {
    super.initState();
    final bus = Real8AppContextProvider.of(context)?.bus;
    bus?.subscribe<QueryResultEvent>((event) {
      if (!mounted) return;
      setState(() => _rows = event.rows);
    }, replay: true);
  }

  @override
  Widget build(BuildContext context) {
    // The sun at the current moment over the globe's reference point (the
    // first row's coordinate, or Toronto when the result is empty) drives the
    // day and night terminator, as the original 3D map did.
    var latitude = 43.65;
    var longitude = -79.38;
    if (_rows.isNotEmpty) {
      final first = _rows.first;
      latitude = (first['latitude'] as num?)?.toDouble() ?? latitude;
      longitude = (first['longitude'] as num?)?.toDouble() ?? longitude;
    }
    final sun = SunCalculator.position(
      date: DateTime.now().toUtc(),
      latitude: latitude,
      longitude: longitude,
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanUpdate: (d) => setState(() => _rotation += d.delta.dx / 100),
      child: CustomPaint(
        size: Size.infinite,
        painter: _GlobePainter(
          rows: _rows,
          rotation: _rotation,
          color: Theme.of(context).colorScheme.primary,
          sun: sun,
        ),
      ),
    );
  }
}

class _GlobePainter extends CustomPainter {
  final List<Map<String, dynamic>> rows;
  final double rotation;
  final Color color;
  final SunPosition sun;

  _GlobePainter({
    required this.rows,
    required this.rotation,
    required this.color,
    required this.sun,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.4;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color.withValues(alpha: 0.12)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // The day and night terminator: a shaded half of the sphere follows the
    // sun's azimuth, so a point on the dark side renders dimmer.
    final sunLambda = sun.azimuth + math.pi / 2;
    final lit = Rect.fromCircle(center: center, radius: radius);
    canvas.save();
    canvas.clipPath(Path()..addOval(lit));
    canvas.drawCircle(
      Offset(
        center.dx + math.cos(sunLambda) * radius * 2,
        center.dy - math.sin(sun.altitude) * radius * 2,
      ),
      radius,
      Paint()..color = color.withValues(alpha: 0.22),
    );
    canvas.restore();

    final paint = Paint()..color = color;
    for (final row in rows) {
      final lat = row['latitude'];
      final lng = row['longitude'];
      if (lat is! num || lng is! num) continue;
      final phi = (lat.toDouble()) * math.pi / 180;
      final lambda = (lng.toDouble()) * math.pi / 180 + rotation;
      final x = math.cos(phi) * math.sin(lambda);
      final y = math.sin(phi);
      final z = math.cos(phi) * math.cos(lambda);
      if (z <= 0) continue; // back face
      canvas.drawCircle(
        Offset(center.dx + x * radius, center.dy - y * radius),
        3,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GlobePainter oldDelegate) =>
      oldDelegate.rotation != rotation ||
      oldDelegate.rows != rows ||
      oldDelegate.sun.altitude != sun.altitude ||
      oldDelegate.sun.azimuth != sun.azimuth;
}
