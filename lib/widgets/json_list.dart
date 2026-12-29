// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// Real8:App shared list widget - renders a JSON array of objects as a list of
// title/subtitle rows.
//
// The product app pages are thin over the service read endpoints: each page
// loads a JSON array and renders it through this widget. A failure shows the
// service message rather than a blank panel.

import 'package:flutter/material.dart';
import 'package:sentin8/sentin8.dart';

/// Renders a list of JSON object rows with a title and a subtitle line.
class JsonList extends StatelessWidget {
  /// The rows (each a decoded JSON object).
  final List<Map<String, dynamic>> rows;

  /// Keys rendered as the title line of each row, in order.
  final List<String> titleKeys;

  /// Keys rendered as the subtitle line of each row, in order.
  final List<String> subtitleKeys;

  /// Text shown when there are no rows.
  final String emptyMessage;

  /// Build the list.
  const JsonList({
    super.key,
    required this.rows,
    required this.titleKeys,
    this.subtitleKeys = const <String>[],
    this.emptyMessage = 'Nothing to show yet.',
  });

  /// Coerce a decoded-JSON value into a list of object maps.
  static List<Map<String, dynamic>> rowsOf(Object? value) {
    if (value is List) {
      return value
          .whereType<Map>()
          .map((row) => row.map((k, v) => MapEntry(k.toString(), v)))
          .toList();
    }
    return <Map<String, dynamic>>[];
  }

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return GlassPanel(
        child: Padding(
          padding: const EdgeInsets.all(Sentin8Spacing.lg),
          child: Text(emptyMessage, style: Sentin8Text.bodyMedium),
        ),
      );
    }
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: rows.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final row = rows[index];
        final title = titleKeys
            .map((key) => row[key])
            .where((value) => value != null && '$value'.isNotEmpty)
            .join(' - ');
        final subtitle = subtitleKeys
            .map((key) => row[key])
            .where((value) => value != null && '$value'.isNotEmpty)
            .map((value) => '$key'.isEmpty ? '' : '$value')
            .join('  ');
        return ListTile(
          title: Text(title.isEmpty ? '-' : title),
          subtitle: subtitle.isEmpty ? null : Text(subtitle),
        );
      },
    );
  }
}
