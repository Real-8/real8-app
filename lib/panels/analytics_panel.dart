// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// The rank and chart panel: listing aggregates read from
// real8-listings/aggregates, rendered as a ranked bar list.

import 'package:flutter/material.dart';
import 'package:sentin8/sentin8.dart';

import '../app_context.dart';

/// The rank and chart panel.
class AnalyticsPanel extends StatefulWidget {
  /// Build the panel.
  const AnalyticsPanel({super.key});

  @override
  State<AnalyticsPanel> createState() => _AnalyticsPanelState();
}

class _AnalyticsPanelState extends State<AnalyticsPanel> {
  List<Map<String, dynamic>> _groups = <Map<String, dynamic>>[];
  int? _total;
  double? _averagePrice;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final services = Real8AppContextProvider.of(context)?.services;
    if (services == null) return;
    final response = await services.listings.get('/v1/listings/aggregates');
    if (!mounted) return;
    if (response.isSuccess) {
      final data = response.data?['data'] ?? response.data;
      if (data is Map<String, dynamic>) {
        setState(() {
          _groups = ((data['groups'] as List?) ?? const [])
              .whereType<Map>()
              .map((g) => g.map((k, v) => MapEntry(k.toString(), v)))
              .toList();
          _total = (data['total'] as num?)?.toInt();
          _averagePrice = (data['average_price'] as num?)?.toDouble();
        });
      }
    } else {
      setState(() => _error = response.error ?? 'aggregate read failed');
    }
  }

  /// The bar fraction for one group, relative to the largest group.
  double _fraction(Map<String, dynamic> group) {
    final count = (group['count'] as num?)?.toDouble() ?? 0;
    final max = _groups.isEmpty
        ? 1.0
        : ((_groups.first['count'] as num?)?.toDouble() ?? 1.0);
    if (max <= 0) return 0;
    return (count / max).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Center(child: Text(_error!));
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(Sentin8Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Analytics', style: Sentin8Text.headlineMedium),
          const SizedBox(height: Sentin8Spacing.sm),
          Text('Total listings: ${_total ?? '-'}'),
          Text('Average price: ${_averagePrice?.toStringAsFixed(0) ?? '-'}'),
          const SizedBox(height: Sentin8Spacing.md),
          for (final group in _groups)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  SizedBox(width: 80, child: Text('${group['key']}')),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: _fraction(group),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('${group['count']}'),
                ],
              ),
            ),
          for (final group in _groups)
            Text(
              '${group['key']}: ${group['count']} listings, avg '
              '${(group['average_price'] as num?)?.toStringAsFixed(0) ?? '-'}',
              style: Sentin8Text.labelSmall,
            ),
        ],
      ),
    );
  }
}
