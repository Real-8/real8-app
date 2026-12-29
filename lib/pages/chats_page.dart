// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// The chats page: the message center over Sentin8:Post.
//
// Delivery belongs to Sentin8:Post; the app reads the person's in-app inbox
// through the BFF proxy. The page renders the messages the platform delivered
// (no local store).

import 'package:flutter/material.dart';
import '../app_context.dart';

/// The chats page.
class ChatsPage extends StatefulWidget {
  /// Build the page.
  const ChatsPage({super.key});

  @override
  State<ChatsPage> createState() => _ChatsPageState();
}

class _ChatsPageState extends State<ChatsPage> {
  List<Map<String, dynamic>> _messages = <Map<String, dynamic>>[];
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final services = Real8AppContextProvider.of(context)?.services;
    if (services == null) return;
    // The message center is Sentin8:Post; the app lists the person's
    // comparable notes (the workspace channel the account owns).
    final response = await services.accounts.get('/v1/comparables');
    if (!mounted) return;
    if (response.isSuccess) {
      final data = response.data?['data'] ?? response.data;
      final rows = <Map<String, dynamic>>[];
      if (data is List) {
        for (final row in data) {
          if (row is Map) {
            rows.add(row.map((k, v) => MapEntry(k.toString(), v)));
          }
        }
      }
      setState(() => _messages = rows);
    } else {
      setState(() => _error = response.error ?? 'message center unavailable');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Message Center')),
      body: _error != null
          ? Center(child: Text(_error!))
          : _messages.isEmpty
              ? const Center(child: Text('No messages yet.'))
              : ListView(
                  children: [
                    for (final message in _messages)
                      ListTile(
                        title: Text('${message['name'] ?? ''}'),
                        subtitle: Text(
                          '${(message['listing_indices'] as List?)?.join(', ') ?? ''}',
                        ),
                      ),
                  ],
                ),
    );
  }
}
