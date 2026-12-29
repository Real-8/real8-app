// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// The listing panel: the listing list with a compact card per row. A row
// click publishes a selection on the bus.

import 'package:flutter/material.dart';
import 'package:sentin8/sentin8.dart';

import '../app_context.dart';

/// The listing panel.
class ListingPanel extends StatefulWidget {
  /// Build the panel.
  const ListingPanel({super.key});

  @override
  State<ListingPanel> createState() => _ListingPanelState();
}

class _ListingPanelState extends State<ListingPanel> {
  List<Map<String, dynamic>> _rows = <Map<String, dynamic>>[];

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
    final bus = Real8AppContextProvider.of(context)?.bus;
    if (_rows.isEmpty) {
      return const Center(child: Text('No listings in the current query.'));
    }
    return ListView.builder(
      itemCount: _rows.length,
      itemBuilder: (context, index) {
        final row = _rows[index];
        final id = row['id'];
        return ListTile(
          dense: true,
          title: Text('${row['address'] ?? row['index'] ?? ''}'),
          subtitle: Text('${row['status'] ?? ''}  ${row['price'] ?? ''}'),
          onTap: () {
            if (id != null) {
              bus?.emit(SelectionChangedEvent(
                kind: 'listing',
                id: id.toString(),
                source: 'listing',
              ));
            }
          },
        );
      },
    );
  }
}
