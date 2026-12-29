// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// The mortgage and affordability panel: the finance settings the original
// iMortgage.AI form collected (down payment, monthly budget, rate, term and
// minimum down payment), read and written through real8-valuation, with the
// live monthly payment preview computed by the shared calculator.

import 'package:flutter/material.dart';
import 'package:sentin8/sentin8.dart';

import '../app_context.dart';
import '../domain/finance.dart';

/// The mortgage and affordability panel.
class MortgagePanel extends StatefulWidget {
  /// Build the panel.
  const MortgagePanel({super.key});

  @override
  State<MortgagePanel> createState() => _MortgagePanelState();
}

class _MortgagePanelState extends State<MortgagePanel> {
  final _upfront = TextEditingController(text: '0');
  final _monthly = TextEditingController(text: '0');
  final _rate = TextEditingController(text: '2.7');
  int _term = 25;
  double _minimum = 10;
  String? _status;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _upfront.dispose();
    _monthly.dispose();
    _rate.dispose();
    super.dispose();
  }

  FinanceSettings get _settings => FinanceSettings(
        upfront: double.tryParse(_upfront.text) ?? 0,
        monthly: double.tryParse(_monthly.text) ?? 0,
        rate: double.tryParse(_rate.text) ?? 2.7,
        term: _term,
        minimum: _minimum,
      );

  Future<void> _load() async {
    final app = Real8AppContextProvider.of(context);
    final services = app?.services;
    final person = app?.auth.state.user?.id;
    if (services == null || person == null || person.isEmpty) {
      if (mounted) setState(() => _loaded = true);
      return;
    }
    final response =
        await services.valuation.get('/v1/finance-settings?person_id=$person');
    if (!mounted) return;
    if (response.isSuccess) {
      final data = response.data?['data'] ?? response.data;
      if (data is Map) {
        final settings = FinanceSettings.fromJson(data);
        _upfront.text = settings.upfront.toStringAsFixed(0);
        _monthly.text = settings.monthly.toStringAsFixed(0);
        _rate.text = settings.rate.toString();
        _term = settings.term;
        _minimum = settings.minimum;
      }
    }
    setState(() => _loaded = true);
  }

  Future<void> _save() async {
    final app = Real8AppContextProvider.of(context);
    final services = app?.services;
    final person = app?.auth.state.user?.id;
    if (services == null || person == null || person.isEmpty) {
      setState(() => _status = 'sign in to save finance settings');
      return;
    }
    final settings = _settings;
    final response = await services.valuation.post(
      '/v1/finance-settings',
      body: <String, dynamic>{
        'person_id': person,
        'upfront': settings.upfront,
        'monthly': settings.monthly,
        'rate': settings.rate / 1200,
        'term': settings.termMonths,
        'minimum': settings.minimum,
      },
    );
    if (!mounted) return;
    setState(() {
      _status =
          response.isSuccess ? 'saved' : (response.error ?? 'save failed');
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = _settings;
    // A preview at a sample price so the form shows the effect of a change
    // before any listing is selected.
    final sample = FinanceCalculator.affordable(
      price: 500000,
      isSale: true,
      settings: settings,
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.all(Sentin8Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mortgage and affordability',
            style: Sentin8Text.headlineMedium,
          ),
          const SizedBox(height: Sentin8Spacing.sm),
          if (!_loaded) const LinearProgressIndicator(),
          TextField(
            controller: _upfront,
            decoration: const InputDecoration(
              labelText: 'Down payment',
              prefixText: r'$ ',
              helperText: r'Minimum $20,000, up to $2,000,000',
            ),
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
          ),
          TextField(
            controller: _monthly,
            decoration: const InputDecoration(
              labelText: 'Monthly budget',
              prefixText: r'$ ',
              helperText: r'Minimum $250, up to $20,000',
            ),
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
          ),
          TextField(
            controller: _rate,
            decoration: const InputDecoration(
              labelText: 'Rate',
              suffixText: ' %',
              helperText: 'Annual rate between 2 and 4 percent',
            ),
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: Sentin8Spacing.sm),
          DropdownButtonFormField<int>(
            initialValue: _term,
            decoration: const InputDecoration(labelText: 'Term'),
            items: [
              for (final term in FinanceSettings.termOptions)
                DropdownMenuItem<int>(
                  value: term,
                  child: Text('$term years'),
                ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _term = value);
            },
          ),
          DropdownButtonFormField<double>(
            initialValue: _minimum,
            decoration: const InputDecoration(
              labelText: 'Minimum down payment',
            ),
            items: [
              for (final minimum in FinanceSettings.minimumOptions)
                DropdownMenuItem<double>(
                  value: minimum,
                  child: Text('${minimum.toStringAsFixed(0)}%'),
                ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _minimum = value);
            },
          ),
          const SizedBox(height: Sentin8Spacing.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Sentin8Spacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Preview at \$500,000',
                    style: Sentin8Text.bodyMedium,
                  ),
                  const SizedBox(height: Sentin8Spacing.sm),
                  Text(
                    sample.eligible
                        ? '\$${sample.monthlyPayment} per month'
                        : 'Not eligible at this down payment',
                    style: Sentin8Text.bodyLarge,
                  ),
                  Text(
                    'Required down payment: '
                    '\$${sample.requiredUpfront.toStringAsFixed(0)}',
                    style: Sentin8Text.labelSmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Sentin8Spacing.md),
          FilledButton(
            onPressed: _save,
            child: const Text('Save'),
          ),
          if (_status != null)
            Padding(
              padding: const EdgeInsets.only(top: Sentin8Spacing.sm),
              child: Text(_status!),
            ),
        ],
      ),
    );
  }
}
