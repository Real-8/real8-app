// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// The search filter panel: the full workspace filter set (the Angular
// SHOW_ORDER: geo, shape, proximity, rank, reset, type, afford, ownership,
// nesw, price, maintenance, beds, baths, sqf, ...).
//
// The panel builds an FSQuery composite filter and publishes it on the
// workspace bus; the listings service evaluates it. The panel never filters
// rows locally.

import 'package:flutter/material.dart';
import 'package:sentin8/sentin8.dart';

import '../app_context.dart';

/// One filter field the panel can set.
class _FilterField {
  final String path;
  final String label;
  final String kind;
  final String? unit;

  const _FilterField(this.path, this.label, this.kind, [this.unit]);
}

const List<_FilterField> _fields = <_FilterField>[
  _FilterField('price', 'Price', 'minmax', r'$'),
  _FilterField('maintenance', 'Maintenance', 'minmax', r'$'),
  _FilterField('bed', 'Bedrooms', 'minmax'),
  _FilterField('bath', 'Bathrooms', 'min'),
  _FilterField('sqf', 'Living area', 'minmax', 'sq ft'),
  _FilterField('type', 'Property type', 'minmax'),
  _FilterField('ownership', 'Ownership', 'minmax'),
  _FilterField('style', 'Style', 'minmax'),
  _FilterField('nesw', 'Facing', 'minmax'),
  _FilterField('age', 'Age', 'minmax', 'yrs'),
  _FilterField('tax', 'Tax', 'minmax', r'$'),
  _FilterField('dom', 'Days on market', 'minmax'),
];

/// The search filter panel.
class SearchPanel extends StatefulWidget {
  /// Build the panel.
  const SearchPanel({super.key});

  @override
  State<SearchPanel> createState() => _SearchPanelState();
}

class _SearchPanelState extends State<SearchPanel> {
  final Map<String, TextEditingController> _min =
      <String, TextEditingController>{};
  final Map<String, TextEditingController> _max =
      <String, TextEditingController>{};
  final Set<String> _flags = <String>{};

  static const List<String> _booleanFlags = <String>[
    'pool',
    'ac',
    'fireplace',
    'garage',
    'waterfront',
    'balcony',
    'locker',
    'pet',
  ];

  @override
  void initState() {
    super.initState();
    for (final field in _fields) {
      _min[field.path] = TextEditingController();
      _max[field.path] = TextEditingController();
    }
    _apply();
  }

  @override
  void dispose() {
    for (final controller in _min.values) {
      controller.dispose();
    }
    for (final controller in _max.values) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Build the composite filter from the current inputs.
  Map<String, dynamic> _buildFilter() {
    final filters = <Map<String, dynamic>>[];
    for (final field in _fields) {
      final lo = double.tryParse(_min[field.path]!.text.trim());
      final hi = double.tryParse(_max[field.path]!.text.trim());
      if (lo != null) {
        filters.add(<String, dynamic>{
          'path': field.path,
          'op': 'GREATER_THAN_OR_EQUAL',
          'type': 'double',
          'val': lo,
        });
      }
      if (hi != null) {
        filters.add(<String, dynamic>{
          'path': field.path,
          'op': 'LESS_THAN_OR_EQUAL',
          'type': 'double',
          'val': hi,
        });
      }
    }
    for (final flag in _flags) {
      filters.add(<String, dynamic>{
        'path': flag,
        'op': 'EQUAL',
        'type': 'boolean',
        'val': true,
      });
    }
    return <String, dynamic>{
      'collection_id': 'listings',
      'composit_filter': <String, dynamic>{
        'filters': filters,
        'op': 'AND',
      },
      'limit': 100,
    };
  }

  void _apply() {
    final bus = Real8AppContextProvider.of(context)?.bus;
    bus?.emit(FilterChangedEvent(filter: _buildFilter(), source: 'search'));
    _fetch(bus);
  }

  Future<void> _fetch(WorkspaceBus? bus) async {
    final services = Real8AppContextProvider.of(context)?.services;
    if (services == null) return;
    final response = await services.listings.post(
      '/v1/listings/query',
      body: _buildFilter(),
    );
    if (!mounted) return;
    if (response.isSuccess) {
      final data = response.data ?? const <String, dynamic>{};
      final rows = (data['rows'] as List? ?? const [])
          .whereType<Map>()
          .map((r) => r.map((k, v) => MapEntry(k.toString(), v)))
          .toList();
      bus?.emit(
        QueryResultEvent(
          rows: rows,
          total: (data['total'] as num?)?.toInt(),
          source: 'search',
        ),
      );
    }
  }

  void _reset() {
    for (final controller in _min.values) {
      controller.clear();
    }
    for (final controller in _max.values) {
      controller.clear();
    }
    _flags.clear();
    setState(() {});
    _apply();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(Sentin8Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Search', style: Sentin8Text.headlineMedium),
              const Spacer(),
              TextButton(
                onPressed: _reset,
                child: const Text('Reset'),
              ),
            ],
          ),
          const SizedBox(height: Sentin8Spacing.sm),
          for (final field in _fields) ...[
            Text(field.label, style: Sentin8Text.labelSmall),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _min[field.path],
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: 'min',
                      suffixText: field.unit,
                    ),
                    keyboardType: TextInputType.number,
                    onSubmitted: (_) => _apply(),
                  ),
                ),
                if (field.kind == 'minmax') ...[
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextField(
                      controller: _max[field.path],
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: 'max',
                        suffixText: field.unit,
                      ),
                      keyboardType: TextInputType.number,
                      onSubmitted: (_) => _apply(),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: Sentin8Spacing.sm),
          ],
          const SizedBox(height: Sentin8Spacing.sm),
          const Text('Features', style: Sentin8Text.labelSmall),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final flag in _booleanFlags)
                FilterChip(
                  label: Text(flag),
                  selected: _flags.contains(flag),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _flags.add(flag);
                      } else {
                        _flags.remove(flag);
                      }
                    });
                    _apply();
                  },
                ),
            ],
          ),
          const SizedBox(height: Sentin8Spacing.md),
          FilledButton.icon(
            onPressed: _apply,
            icon: const Icon(Icons.search),
            label: const Text('Search'),
          ),
        ],
      ),
    );
  }
}
