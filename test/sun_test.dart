// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// Tests for the sun position used by the 3D map.

import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:real8_app/domain/sun.dart';

void main() {
  // Toronto in summer: the sun is up at noon and down at midnight.
  const latitude = 43.65;
  const longitude = -79.38;

  test('the sun is above the horizon at local noon in June', () {
    // 16:00 UTC is about local noon in Toronto in June (EDT).
    final noon = DateTime.utc(2026, 6, 21, 16);
    final position = SunCalculator.position(
      date: noon,
      latitude: latitude,
      longitude: longitude,
      applySourceOffset: false,
    );
    expect(position.isDaytime, isTrue);
    expect(position.altitudeDegrees, greaterThan(50));
  });

  test('the source offset maps a June date to the winter sun', () {
    // The Angular source subtracted 183 days in getPosition, so a June date
    // computes the winter altitude; the app keeps the offset so its shadow
    // direction matches the original 3D map.
    final position = SunCalculator.position(
      date: DateTime.utc(2026, 6, 21, 16),
      latitude: latitude,
      longitude: longitude,
    );
    expect(position.isDaytime, isTrue);
    expect(position.altitudeDegrees, lessThan(30));
  });

  test('the sun is below the horizon at local midnight in June', () {
    final midnight = DateTime.utc(2026, 6, 21, 4);
    final position = SunCalculator.position(
      date: midnight,
      latitude: latitude,
      longitude: longitude,
    );
    expect(position.isDaytime, isFalse);
  });

  test('the azimuth stays in a full turn', () {
    final position = SunCalculator.position(
      date: DateTime.utc(2026, 6, 21, 16),
      latitude: latitude,
      longitude: longitude,
    );
    expect(position.azimuthDegrees.abs(), lessThanOrEqualTo(360));
  });

  test('the source offset shifts the altitude', () {
    final date = DateTime.utc(2026, 6, 21, 16);
    final withOffset = SunCalculator.position(
      date: date,
      latitude: latitude,
      longitude: longitude,
    );
    final withoutOffset = SunCalculator.position(
      date: date,
      latitude: latitude,
      longitude: longitude,
      applySourceOffset: false,
    );
    expect(withOffset.altitude, isNot(closeTo(withoutOffset.altitude, 1e-9)));
  });

  test('refraction is positive and finite for a negative altitude', () {
    final refraction = SunCalculator.refraction(-0.1);
    expect(refraction.isFinite, isTrue);
    expect(refraction, greaterThan(0));
  });

  test('a position round-trips through JSON', () {
    const position = SunPosition(altitude: 0.5, azimuth: math.pi / 4);
    final decoded = SunPosition.fromJson(position.toJson());
    expect(decoded.altitude, closeTo(0.5, 1e-9));
    expect(decoded.azimuth, closeTo(math.pi / 4, 1e-9));
  });
}
