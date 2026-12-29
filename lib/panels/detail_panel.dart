// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// The property detail panel: the selected listing's full normalized record,
// read from real8-listings.

import 'package:flutter/material.dart';
import 'package:sentin8/sentin8.dart';

import '../app_context.dart';

/// The property detail panel.
class DetailPanel extends StatefulWidget {
  /// Build the panel.
  const DetailPanel({super.key});

  @override
  State<DetailPanel> createState() => _DetailPanelState();
}

class _DetailPanelState extends State<DetailPanel> {
  String? _id;
  Map<String, dynamic>? _listing;

  @override
  void initState() {
    super.initState();
    final bus = Real8AppContextProvider.of(context)?.bus;
    bus?.subscribe<SelectionChangedEvent>(
      (event) {
        if (event.kind == 'listing') _load(event.id);
      },
      replay: true,
    );
  }

  Future<void> _load(String id) async {
    final services = Real8AppContextProvider.of(context)?.services;
    if (services == null) return;
    setState(() => _id = id);
    final response = await services.listings.get('/v1/listings/$id');
    if (!mounted || !response.isSuccess) return;
    final data = response.data?['data'] ?? response.data;
    if (data is Map<String, dynamic>) setState(() => _listing = data);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(Sentin8Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Property', style: Sentin8Text.headlineMedium),
          const SizedBox(height: Sentin8Spacing.sm),
          if (_id == null)
            const Text('Select a listing.')
          else if (_listing == null)
            const Center(child: CircularProgressIndicator())
          else
            for (final entry in _listing!.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 120,
                      child: Text(entry.key, style: Sentin8Text.labelSmall),
                    ),
                    Expanded(child: SelectableText('${entry.value ?? '-'}')),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
