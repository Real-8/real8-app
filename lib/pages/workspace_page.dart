// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// The workspace page: the layout host over the migrated tool panels.
//
// The page paints the default layout with the shared WorkspaceHost, opens a
// popped-out panel in a route, and persists the layout through
// real8-accounts/workspace/layouts when a person is signed in.

import 'package:flutter/material.dart';
import 'package:sentin8/sentin8.dart';

import '../app_context.dart';
import '../panels/registry.dart';

/// The workspace page.
class WorkspacePage extends StatefulWidget {
  /// Build the page.
  const WorkspacePage({super.key});

  @override
  State<WorkspacePage> createState() => _WorkspacePageState();
}

class _WorkspacePageState extends State<WorkspacePage> {
  LayoutNode _layout = defaultWorkspaceLayout();
  String _status = '';

  Future<void> _persist(LayoutNode next) async {
    final app = Real8AppContextProvider.of(context);
    final services = app?.services;
    final person = app?.auth.state.user?.id;
    if (services == null || person == null || person.isEmpty) return;
    final response = await services.accounts.post(
      '/v1/workspace/layouts',
      body: <String, dynamic>{
        'person_id': person,
        'name': app?.layoutName ?? 'default',
        'layout': next.toJson(),
      },
    );
    if (!mounted) return;
    setState(() {
      _status = response.isSuccess
          ? 'layout saved'
          : (response.error ?? 'layout save failed');
    });
  }

  void _popOut(PanelNode panel) {
    final app = Real8AppContextProvider.of(context);
    if (app == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PoppedOutPanel(
          panel: panel,
          tools: real8Tools(),
          bus: app.bus,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = Real8AppContextProvider.of(context);
    if (app == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workspace'),
        actions: [
          if (_status.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child:
                  Center(child: Text(_status, style: Sentin8Text.labelSmall)),
            ),
          IconButton(
            tooltip: 'Save layout',
            icon: const Icon(Icons.save),
            onPressed: () => _persist(_layout),
          ),
          IconButton(
            tooltip: 'Reset layout',
            icon: const Icon(Icons.restart_alt),
            onPressed: () => setState(() => _layout = defaultWorkspaceLayout()),
          ),
        ],
      ),
      body: WorkspaceHost(
        root: _layout,
        tools: real8Tools(),
        bus: app.bus,
        onLayoutChanged: (next) => setState(() => _layout = next),
        onPopOut: _popOut,
      ),
    );
  }
}
