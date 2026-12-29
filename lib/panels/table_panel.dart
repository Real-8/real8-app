// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// The table panel: the listing query result in a sortable table. A row click
// publishes a SelectionChangedEvent on the bus for the detail and price
// panels.

import 'package:flutter/material.dart';
import 'package:sentin8/sentin8.dart';

import '../app_context.dart';

/// The listing table panel.
class TablePanel extends StatefulWidget {
  /// Build the panel.
  const TablePanel({super.key});

  @override
  State<TablePanel> createState() => _TablePanelState();
}

class _TablePanelState extends State<TablePanel> {
  List<Map<String, dynamic>> _rows = <Map<String, dynamic>>[];
  int? _total;
  String? _sortColumn;
  bool _ascending = true;
  int? _selected;

  @override
  void initState() {
    super.initState();
    final bus = Real8AppContextProvider.of(context)?.bus;
    bus?.subscribe<QueryResultEvent>(_onResult, replay: true);
  }

  void _onResult(QueryResultEvent event) {
    if (!mounted) return;
    setState(() {
      _rows = event.rows;
      _total = event.total;
      _selected = null;
    });
  }

  List<Map<String, dynamic>> get _sorted {
    final rows = List<Map<String, dynamic>>.of(_rows);
    final column = _sortColumn;
    if (column == null) return rows;
    rows.sort((a, b) {
      final av = a[column];
      final bv = b[column];
      final cmp =
          (av is num && bv is num) ? av.compareTo(bv) : '$av'.compareTo('$bv');
      return _ascending ? cmp : -cmp;
    });
    return rows;
  }

  void _sort(String column) {
    setState(() {
      if (_sortColumn == column) {
        _ascending = !_ascending;
      } else {
        _sortColumn = column;
        _ascending = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final rows = _sorted;
    final bus = Real8AppContextProvider.of(context)?.bus;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(Sentin8Spacing.sm),
          child: Text(
            _total == null ? 'Listings' : 'Listings ($_total)',
            style: Sentin8Text.headlineMedium,
          ),
        ),
        Expanded(
          child: rows.isEmpty
              ? const Center(child: Text('Run a search to see listings.'))
              : SingleChildScrollView(
                  child: DataTable(
                    sortColumnIndex: _sortColumn == null
                        ? null
                        : const <String>[
                            'index',
                            'address',
                            'status',
                            'price',
                            'living_area',
                          ].indexOf(_sortColumn!),
                    sortAscending: _ascending,
                    columns: <DataColumn>[
                      DataColumn(
                        label: const Text('Index'),
                        onSort: (_, __) => _sort('index'),
                      ),
                      DataColumn(
                        label: const Text('Address'),
                        onSort: (_, __) => _sort('address'),
                      ),
                      DataColumn(
                        label: const Text('Status'),
                        onSort: (_, __) => _sort('status'),
                      ),
                      DataColumn(
                        label: const Text('Price'),
                        onSort: (_, __) => _sort('price'),
                      ),
                      DataColumn(
                        label: const Text('Area'),
                        onSort: (_, __) => _sort('living_area'),
                      ),
                    ],
                    rows: [
                      for (var i = 0; i < rows.length; i++)
                        DataRow(
                          selected: _selected == i,
                          onSelectChanged: (_) {
                            setState(() => _selected = i);
                            final id = rows[i]['id'];
                            if (id != null) {
                              bus?.emit(
                                SelectionChangedEvent(
                                  kind: 'listing',
                                  id: id.toString(),
                                  source: 'table',
                                ),
                              );
                            }
                          },
                          cells: <DataCell>[
                            DataCell(Text('${rows[i]['index'] ?? ''}')),
                            DataCell(Text('${rows[i]['address'] ?? ''}')),
                            DataCell(Text('${rows[i]['status'] ?? ''}')),
                            DataCell(Text('${rows[i]['price'] ?? ''}')),
                            DataCell(Text('${rows[i]['living_area'] ?? ''}')),
                          ],
                        ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}
