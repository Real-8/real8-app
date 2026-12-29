// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// The preview panel: the selected listing's photo object keys from
// real8-listings. The bytes live in Sentin8:Storage; the panel reads the keys.

import 'package:flutter/material.dart';
import 'package:sentin8/sentin8.dart';

import '../app_context.dart';

/// The preview panel.
class PreviewPanel extends StatefulWidget {
  /// Build the panel.
  const PreviewPanel({super.key});

  @override
  State<PreviewPanel> createState() => _PreviewPanelState();
}

class _PreviewPanelState extends State<PreviewPanel> {
  String? _id;
  List<Map<String, dynamic>> _photos = <Map<String, dynamic>>[];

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
    final keys = <Map<String, dynamic>>[];
    if (data is Map<String, dynamic> && data['raw_object_key'] != null) {
      keys.add(<String, dynamic>{
        'id': data['raw_object_key'],
        'object_key': data['raw_object_key'],
      });
    }
    setState(() => _photos = keys);
  }

  @override
  Widget build(BuildContext context) {
    if (_id == null) return const Center(child: Text('Select a listing.'));
    if (_photos.isEmpty) {
      return const Center(child: Text('No preview objects for this listing.'));
    }
    return ListView(
      children: [
        for (final photo in _photos)
          ListTile(
            leading: const Icon(Icons.photo),
            title: Text('${photo['object_key'] ?? ''}'),
          ),
      ],
    );
  }
}
