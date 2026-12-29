// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// The floorplan editor page: the 2D editor and the 3D stage side by side.
//
// The plan round-trips through real8-floorplan/designs; detection runs in the
// service (the app uploads the image key and reports or reads detections).

import 'package:flutter/material.dart';
import 'package:real8_floorplan_ui/real8_floorplan_ui.dart';
import 'package:sentin8/sentin8.dart';

import '../app_context.dart';

/// The floorplan editor page.
class FloorplanEditorPage extends StatefulWidget {
  /// The design to edit (loaded by the caller).
  final String designId;

  /// Build the page.
  const FloorplanEditorPage({super.key, required this.designId});

  @override
  State<FloorplanEditorPage> createState() => _FloorplanEditorPageState();
}

class _FloorplanEditorPageState extends State<FloorplanEditorPage> {
  Plan _plan = const Plan();
  bool _loading = true;
  String? _status;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final services = Real8AppContextProvider.of(context)?.services;
    if (services == null) return;
    final response =
        await services.floorplan.get('/v1/designs/${widget.designId}');
    if (!mounted) return;
    if (response.isSuccess) {
      final data = response.data?['data'] ?? response.data;
      if (data is Map<String, dynamic>) {
        final boundary = data['boundary'];
        if (boundary is Map && boundary['plan'] != null) {
          _plan = Plan.fromJson(boundary['plan']) ?? _plan;
        }
      }
    }
    setState(() => _loading = false);
  }

  Future<void> _save() async {
    final services = Real8AppContextProvider.of(context)?.services;
    if (services == null) return;
    final errors = _plan.validate();
    if (errors.isNotEmpty) {
      setState(() => _status = errors.join('; '));
      return;
    }
    final response = await services.floorplan.post(
      '/v1/designs',
      body: <String, dynamic>{
        'name': _plan.name,
        'boundary': <String, dynamic>{'plan': _plan.toJson()},
        'rooms': _plan.rooms
            .map((r) => <String, dynamic>{'name': r.name, 'corners': r.corners})
            .toList(),
      },
    );
    if (!mounted) return;
    setState(() {
      _status =
          response.isSuccess ? 'saved' : (response.error ?? 'save failed');
    });
  }

  Future<void> _detect() async {
    final services = Real8AppContextProvider.of(context)?.services;
    if (services == null) return;
    // The detector list is the service's registry: pick the first active
    // detector and run it against the design's image key.
    final detectors = await services.floorplan.get('/v1/detectors');
    if (!mounted || !detectors.isSuccess) return;
    final list =
        (detectors.data?['data'] ?? detectors.data) as List? ?? const [];
    if (list.isEmpty) {
      setState(() => _status = 'no detector registered');
      return;
    }
    final first = list.first as Map;
    final response = await services.floorplan.post(
      '/v1/detections/detect',
      body: <String, dynamic>{
        'design_id': widget.designId,
        'detector_id': first['id'],
        'image_object_key': 'floorplan/uploads/${widget.designId}.png',
        'objects': const <Map<String, dynamic>>[],
      },
    );
    if (!mounted) return;
    setState(() {
      _status = response.isSuccess
          ? 'detection run recorded'
          : (response.error ?? 'detection failed');
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Floorplan'),
        actions: [
          if (_status != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child:
                  Center(child: Text(_status!, style: Sentin8Text.labelSmall)),
            ),
          IconButton(
            tooltip: 'Save design',
            icon: const Icon(Icons.save),
            onPressed: _save,
          ),
          IconButton(
            tooltip: 'Run detection',
            icon: const Icon(Icons.center_focus_strong),
            onPressed: _detect,
          ),
        ],
      ),
      body: FloorplanEditorView(
        plan: _plan,
        onPlanChanged: (next) => setState(() => _plan = next),
      ),
    );
  }
}

/// The side-by-side 2D editor and 3D stage.
class FloorplanEditorView extends StatelessWidget {
  final Plan plan;
  final ValueChanged<Plan> onPlanChanged;

  const FloorplanEditorView({
    super.key,
    required this.plan,
    required this.onPlanChanged,
  });

  /// The room labels the 3D stage draws, built from the plan's rooms.
  List<Text3D> get _labels {
    final labels = <Text3D>[];
    for (final room in plan.rooms) {
      final corners = <PlanPoint>[];
      for (final index in room.corners) {
        if (index >= 0 && index < plan.corners.length) {
          corners.add(plan.corners[index]);
        }
      }
      labels.add(RoomLabel.forRoom(name: room.name, corners: corners));
    }
    return labels;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Floorplan2DEditor(plan: plan, onPlanChanged: onPlanChanged),
        ),
        const VerticalDivider(width: 1),
        Expanded(child: Floorplan3DStage(plan: plan, labels: _labels)),
      ],
    );
  }
}
