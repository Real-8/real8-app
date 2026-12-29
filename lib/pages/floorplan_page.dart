// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// The floorplan page - floorplan designs and detections from the floorplan service.

import 'package:flutter/material.dart';
import 'package:sentin8/sentin8.dart';

import '../app_context.dart';
import '../widgets/json_list.dart';

/// Floorplans page.
class FloorplanPage extends StatefulWidget {
  /// Build the page.
  const FloorplanPage({super.key});

  @override
  State<FloorplanPage> createState() => _FloorplanPageState();
}

class _FloorplanPageState extends State<FloorplanPage> {
  List<Map<String, dynamic>> _rows = <Map<String, dynamic>>[];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final services = Real8AppContextProvider.of(context)?.services;
    if (services == null) return;
    final response = await services.floorplan.get('/v1/designs');
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (response.isSuccess) {
        _rows = JsonList.rowsOf(response.data?['data'] ?? response.data);
      } else {
        _error = response.error ?? 'Request failed (${response.statusCode})';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(Sentin8Spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Floorplans', style: Sentin8Text.headlineLarge),
          const SizedBox(height: Sentin8Spacing.sm),
          const Text(
            'Floorplan designs under edit, with the detection models that read them.',
            style: Sentin8Text.bodyMedium,
          ),
          const SizedBox(height: Sentin8Spacing.lg),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_error != null)
            GlassPanel(
              child: Padding(
                padding: const EdgeInsets.all(Sentin8Spacing.md),
                child: Text(_error!, style: Sentin8Text.bodyMedium),
              ),
            )
          else
            JsonList(
              rows: _rows,
              titleKeys: const <String>['name'],
              subtitleKeys: const <String>['id'],
              emptyMessage: 'No designs recorded yet.',
            ),
        ],
      ),
    );
  }
}
