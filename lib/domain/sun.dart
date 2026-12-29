// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// The sun position for the 3D map: the same astronomical calculation the
// Angular `i-map3d` used (sun.ts and sun.helper.ts, a port of SunCalc), so the
// 3D building layer, the sky dome and the shadow direction agree with the
// original.
//
// The formula is a pure function of the date and the coordinate, so a test can
// assert the sun is above the horizon at noon and below it at midnight.

import 'dart:math' as math;

/// The sun's position at a moment and a place.
class SunPosition {
  /// The altitude above the horizon in radians.
  final double altitude;

  /// The azimuth in radians, with north at zero.
  final double azimuth;

  const SunPosition({required this.altitude, required this.azimuth});

  /// The altitude in degrees.
  double get altitudeDegrees => altitude * 180 / math.pi;

  /// The azimuth in degrees, with north at zero.
  double get azimuthDegrees => azimuth * 180 / math.pi;

  /// Whether the sun is at or above the horizon.
  bool get isDaytime => altitude >= 0;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'altitude': altitude,
        'azimuth': azimuth,
      };

  static SunPosition fromJson(Object? value) {
    if (value is! Map) return const SunPosition(altitude: 0, azimuth: 0);
    final map = value.map((k, v) => MapEntry(k.toString(), v));
    return SunPosition(
      altitude: (map['altitude'] as num?)?.toDouble() ?? 0,
      azimuth: (map['azimuth'] as num?)?.toDouble() ?? 0,
    );
  }
}

/// The sun position calculator.
class SunCalculator {
  SunCalculator._();

  static const double _rad = math.pi / 180;
  static const double _dayMs = 1000 * 60 * 60 * 24;
  static const double _j1970 = 2440588;
  static const double _j2000 = 2451545;
  static const double _obliquity = _rad * 23.4397;

  /// The sun position for [date] at [latitude] and [longitude].
  ///
  /// The `- 183` day offset matches the Angular source (`sun.helper.ts`
  /// `getPosition`), which compensated for an observed error. It is kept so
  /// the app's shadow direction matches the original.
  static SunPosition position({
    required DateTime date,
    required double latitude,
    required double longitude,
    bool applySourceOffset = true,
  }) {
    final lw = _rad * -longitude;
    final phi = _rad * latitude;
    final d = _toDays(date) - (applySourceOffset ? 183 : 0);
    final coords = _sunCoords(d);
    final h = _siderealTime(d, lw) - coords.rightAscension;
    return SunPosition(
      altitude: _altitude(h, phi, coords.declination),
      azimuth: _azimuth(h, phi, coords.declination) - math.pi / 2,
    );
  }

  static double _toJulian(DateTime date) =>
      date.millisecondsSinceEpoch / _dayMs - 0.5 + _j1970;

  static double _toDays(DateTime date) => _toJulian(date) - _j2000;

  static double _rightAscension(double l) =>
      math.atan2(math.sin(l) * math.cos(_obliquity), math.cos(l));

  static double _declination(double l) =>
      math.asin(math.sin(_obliquity) * math.sin(l));

  static double _azimuth(double h, double phi, double dec) => math.atan2(
        math.sin(h),
        math.cos(h) * math.sin(phi) - math.tan(dec) * math.cos(phi),
      );

  static double _altitude(double h, double phi, double dec) => math.asin(
        math.sin(phi) * math.sin(dec) +
            math.cos(phi) * math.cos(dec) * math.cos(h),
      );

  static double _siderealTime(double d, double lw) =>
      _rad * (280.16 + 360.9856235 * d) - lw;

  static double _solarMeanAnomaly(double d) =>
      _rad * (357.5291 + 0.98560028 * d);

  static double _eclipticLongitude(double m) {
    final c = _rad *
        (1.9148 * math.sin(m) +
            0.02 * math.sin(2 * m) +
            0.0003 * math.sin(3 * m));
    final p = _rad * 102.9372;
    return m + c + p + math.pi;
  }

  /// The declination and right ascension for a day number.
  static ({double declination, double rightAscension}) _sunCoords(double d) {
    final m = _solarMeanAnomaly(d);
    final l = _eclipticLongitude(m);
    return (
      declination: _declination(l),
      rightAscension: _rightAscension(l),
    );
  }

  /// The atmospheric refraction for an altitude in radians.
  static double refraction(double altitude) {
    final h = altitude < 0 ? 0.0 : altitude;
    return 0.0002967 / math.tan(h + 0.00312536 / (h + 0.08901179));
  }
}
