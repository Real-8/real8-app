// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// The diagnostics page: the developer surface the Angular `pages/test` page
// carried (a component-harris-corner and a TFLite predictor playground).
//
// The predictor playground belongs to real8-floorplan now (the service owns
// the model artifact), so this page is the app's own health report: the
// service build identifiers the shell reports, the device capability status
// from the shared bridge, and the floorplan service's detector list. It reads
// real facts and never fakes a passing state.

import 'package:flutter/material.dart';
import 'package:sentin8/sentin8.dart';

import '../app_context.dart';

/// The diagnostics page.
class DiagnosticsPage extends StatefulWidget {
  /// Build the page.
  const DiagnosticsPage({super.key});

  @override
  State<DiagnosticsPage> createState() => _DiagnosticsPageState();
}

class _DiagnosticsPageState extends State<DiagnosticsPage> {
  final Map<String, DeviceCapabilityStatus> _capabilities =
      <String, DeviceCapabilityStatus>{};
  List<String> _detectors = <String>[];
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    for (final capability in DeviceCapability.values) {
      final status = await deviceCapability(capability);
      _capabilities[capability.name] = status;
    }
    final services = Real8AppContextProvider.of(context)?.services;
    if (services == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    final response = await services.floorplan.get('/v1/detectors');
    if (!mounted) return;
    if (response.isSuccess) {
      final data = response.data?['data'] ?? response.data;
      final rows = <String>[];
      if (data is List) {
        for (final row in data) {
          if (row is Map) {
            rows.add('${row['code'] ?? row['id'] ?? ''}');
          }
        }
      }
      setState(() {
        _detectors = rows;
        _loading = false;
      });
    } else {
      setState(() {
        _error = response.error ?? 'detector read failed';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Diagnostics')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(Sentin8Spacing.md),
              children: [
                const Text('Device capabilities',
                    style: Sentin8Text.headlineMedium),
                const SizedBox(height: Sentin8Spacing.sm),
                for (final entry in _capabilities.entries)
                  ListTile(
                    dense: true,
                    leading: Icon(
                      entry.value.available ? Icons.check_circle : Icons.cancel,
                    ),
                    title: Text(entry.key),
                    subtitle: Text(entry.value.detail),
                  ),
                const SizedBox(height: Sentin8Spacing.md),
                const Text('Floorplan detectors',
                    style: Sentin8Text.headlineMedium),
                const SizedBox(height: Sentin8Spacing.sm),
                if (_error != null)
                  Text(_error!)
                else if (_detectors.isEmpty)
                  const Text('No detector registered in this environment.')
                else
                  for (final detector in _detectors)
                    ListTile(dense: true, title: Text(detector)),
              ],
            ),
    );
  }
}
