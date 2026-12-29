// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// The profile supporting pages: contact, feedback, ask (a question about a
// listing) and the subscription page. Each writes through the owning service
// and never stores card data.

import 'package:flutter/material.dart';
import 'package:sentin8/sentin8.dart';

import '../app_context.dart';

/// The contact page: the person's contact details.
class ContactPage extends StatelessWidget {
  /// Build the page.
  const ContactPage({super.key});

  @override
  Widget build(BuildContext context) {
    final context0 = Real8AppContextProvider.of(context);
    final user = context0?.auth.state.user;
    return Scaffold(
      appBar: AppBar(title: const Text('Contact')),
      body: Padding(
        padding: const EdgeInsets.all(Sentin8Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Name: ${user?.displayName ?? '-'}'),
            Text('Email: ${user?.email ?? '-'}'),
          ],
        ),
      ),
    );
  }
}

/// The feedback page: a short message stored as a workspace comparable note
/// for the operator (no new table: the feedback rides the accounts workspace).
class FeedbackPage extends StatefulWidget {
  /// Build the page.
  const FeedbackPage({super.key});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  final _message = TextEditingController();
  String? _status;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final app = Real8AppContextProvider.of(context);
    final services = app?.services;
    final person = app?.auth.state.user?.id;
    if (services == null || person == null || person.isEmpty) {
      setState(() => _status = 'sign in to send feedback');
      return;
    }
    final response = await services.accounts.post(
      '/v1/comparables',
      body: <String, dynamic>{
        'person_id': person,
        'name': 'feedback',
        'listing_indices': <String>[_message.text.trim()],
      },
    );
    if (!mounted) return;
    setState(() {
      _status = response.isSuccess ? 'sent' : (response.error ?? 'send failed');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Feedback')),
      body: Padding(
        padding: const EdgeInsets.all(Sentin8Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _message,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Your feedback'),
            ),
            const SizedBox(height: Sentin8Spacing.md),
            FilledButton(onPressed: _submit, child: const Text('Send')),
            if (_status != null)
              Padding(
                padding: const EdgeInsets.only(top: Sentin8Spacing.sm),
                child: Text(_status!),
              ),
          ],
        ),
      ),
    );
  }
}

/// The ask page: ask a question about the selected listing.
class AskPage extends StatefulWidget {
  /// Build the page.
  const AskPage({super.key});

  @override
  State<AskPage> createState() => _AskPageState();
}

class _AskPageState extends State<AskPage> {
  final _question = TextEditingController();
  String? _status;

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final app = Real8AppContextProvider.of(context);
    final services = app?.services;
    final person = app?.auth.state.user?.id;
    final selection = app?.bus.latest<SelectionChangedEvent>();
    if (services == null || person == null || person.isEmpty) {
      setState(() => _status = 'sign in to ask a question');
      return;
    }
    final response = await services.accounts.post(
      '/v1/comparables',
      body: <String, dynamic>{
        'person_id': person,
        'name': 'question:${selection?.id ?? 'listing'}',
        'listing_indices': <String>[_question.text.trim()],
      },
    );
    if (!mounted) return;
    setState(() {
      _status =
          response.isSuccess ? 'question sent' : (response.error ?? 'failed');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ask')),
      body: Padding(
        padding: const EdgeInsets.all(Sentin8Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _question,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Your question'),
            ),
            const SizedBox(height: Sentin8Spacing.md),
            FilledButton(onPressed: _ask, child: const Text('Ask')),
            if (_status != null)
              Padding(
                padding: const EdgeInsets.only(top: Sentin8Spacing.sm),
                child: Text(_status!),
              ),
          ],
        ),
      ),
    );
  }
}

/// The subscription page: the person's subscription state (no card data).
class SubscriptionPage extends StatefulWidget {
  /// Build the page.
  const SubscriptionPage({super.key});

  @override
  State<SubscriptionPage> createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends State<SubscriptionPage> {
  Map<String, dynamic>? _subscription;
  String? _status;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final app = Real8AppContextProvider.of(context);
    final services = app?.services;
    final person = app?.auth.state.user?.id;
    if (services == null || person == null || person.isEmpty) return;
    final response = await services.accounts.get(
      '/v1/subscriptions',
      queryParams: <String, String>{'person_id': person},
    );
    if (!mounted || !response.isSuccess) return;
    final data = response.data?['data'] ?? response.data;
    if (data is Map<String, dynamic>) setState(() => _subscription = data);
  }

  Future<void> _subscribe(String plan) async {
    final app = Real8AppContextProvider.of(context);
    final services = app?.services;
    final person = app?.auth.state.user?.id;
    if (services == null || person == null || person.isEmpty) {
      setState(() => _status = 'sign in to manage a subscription');
      return;
    }
    final response = await services.accounts.post(
      '/v1/subscriptions',
      body: <String, dynamic>{
        'person_id': person,
        'plan_id': plan,
        'status': 'active',
      },
    );
    if (!mounted) return;
    setState(() {
      _status = response.isSuccess
          ? 'subscription saved'
          : (response.error ?? 'failed');
    });
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Subscription')),
      body: Padding(
        padding: const EdgeInsets.all(Sentin8Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_subscription != null) ...[
              Text('Plan: ${_subscription!['plan_id'] ?? '-'}'),
              Text('Status: ${_subscription!['status'] ?? '-'}'),
              const SizedBox(height: Sentin8Spacing.md),
            ] else
              const Text('No active subscription.'),
            Row(
              children: [
                FilledButton(
                  onPressed: () => _subscribe('pro'),
                  child: const Text('Pro'),
                ),
                const SizedBox(width: Sentin8Spacing.sm),
                OutlinedButton(
                  onPressed: () => _subscribe('star'),
                  child: const Text('Star'),
                ),
              ],
            ),
            if (_status != null)
              Padding(
                padding: const EdgeInsets.only(top: Sentin8Spacing.sm),
                child: Text(_status!),
              ),
          ],
        ),
      ),
    );
  }
}
