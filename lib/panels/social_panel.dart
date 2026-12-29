// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// The social panels: share a listing and print a summary. The panel renders
// the selected listing as shareable text; a native build adds the platform
// share sheet.

import 'package:flutter/material.dart';
import 'package:sentin8/sentin8.dart';

import '../app_context.dart';

/// The share panel.
class SharePanel extends StatefulWidget {
  /// Build the panel.
  const SharePanel({super.key});

  @override
  State<SharePanel> createState() => _SharePanelState();
}

class _SharePanelState extends State<SharePanel> {
  String? _id;
  Map<String, dynamic>? _listing;

  @override
  void initState() {
    super.initState();
    final bus = Real8AppContextProvider.of(context)?.bus;
    bus?.subscribe<SelectionChangedEvent>((event) {
      if (event.kind == 'listing') _load(event.id);
    }, replay: true);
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
    if (_id == null) return const Center(child: Text('Select a listing.'));
    if (_listing == null)
      return const Center(child: CircularProgressIndicator());
    final text = '${_listing!['address'] ?? ''} - '
        '${_listing!['price'] ?? ''} - ${_listing!['status'] ?? ''}';
    return Padding(
      padding: const EdgeInsets.all(Sentin8Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Share', style: Sentin8Text.headlineMedium),
          const SizedBox(height: Sentin8Spacing.sm),
          SelectableText(text),
          const SizedBox(height: Sentin8Spacing.md),
          const Text(
            'Copy the summary to share it; a native build opens the platform '
            'share sheet.',
            style: Sentin8Text.labelSmall,
          ),
        ],
      ),
    );
  }
}

/// The print panel: a printable listing summary.
class PrintPanel extends StatefulWidget {
  /// Build the panel.
  const PrintPanel({super.key});

  @override
  State<PrintPanel> createState() => _PrintPanelState();
}

class _PrintPanelState extends State<PrintPanel> {
  String? _id;
  Map<String, dynamic>? _listing;

  @override
  void initState() {
    super.initState();
    final bus = Real8AppContextProvider.of(context)?.bus;
    bus?.subscribe<SelectionChangedEvent>((event) {
      if (event.kind == 'listing') _load(event.id);
    }, replay: true);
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
    if (_id == null) return const Center(child: Text('Select a listing.'));
    if (_listing == null)
      return const Center(child: CircularProgressIndicator());
    return SingleChildScrollView(
      padding: const EdgeInsets.all(Sentin8Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Listing summary', style: Sentin8Text.headlineMedium),
          const SizedBox(height: Sentin8Spacing.sm),
          for (final entry in _listing!.entries)
            Text('${entry.key}: ${entry.value ?? '-'}'),
        ],
      ),
    );
  }
}
