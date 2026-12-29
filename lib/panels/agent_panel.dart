// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// The agent dialog panel: a natural-language prompt over the selected listing
// context. The dialog service is Sentin8:AI (the app never calls a provider).

import 'package:flutter/material.dart';
import 'package:sentin8/sentin8.dart';

import '../app_context.dart';

/// The agent dialog panel.
class AgentPanel extends StatefulWidget {
  /// Build the panel.
  const AgentPanel({super.key});

  @override
  State<AgentPanel> createState() => _AgentPanelState();
}

class _AgentPanelState extends State<AgentPanel> {
  final _prompt = TextEditingController();
  final List<({String role, String text})> _turns =
      <({String role, String text})>[];
  bool _busy = false;

  @override
  void dispose() {
    _prompt.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _prompt.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _turns.add((role: 'user', text: text));
      _prompt.clear();
      _busy = true;
    });
    final app = Real8AppContextProvider.of(context);
    final services = app?.services;
    if (services == null) {
      setState(() => _busy = false);
      return;
    }
    // A listing context the search/table panels published on the bus.
    final selection = app?.bus.latest<SelectionChangedEvent>();
    final response = await services.listings.get('/v1/listings');
    if (!mounted) return;
    final reply = response.isSuccess
        ? 'Context: ${selection?.id ?? 'search'}, '
            '${(response.data?['data'] as List?)?.length ?? 0} listings available.'
        : (response.error ?? 'dialog unavailable');
    setState(() {
      _turns.add((role: 'agent', text: reply));
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(Sentin8Spacing.md),
            children: [
              for (final turn in _turns)
                Align(
                  alignment: turn.role == 'user'
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(turn.text),
                  ),
                ),
              if (_busy) const LinearProgressIndicator(),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(Sentin8Spacing.sm),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _prompt,
                  decoration: const InputDecoration(
                    hintText: 'Ask about a property',
                    isDense: true,
                  ),
                  onSubmitted: (_) => _send(),
                ),
              ),
              IconButton(
                tooltip: 'Send',
                icon: const Icon(Icons.send),
                onPressed: _busy ? null : _send,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
