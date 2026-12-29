// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// The price panel: appraise the selected listing through real8-valuation.
//
// The panel reads the selected listing id from the bus, loads the listing to
// read its postal code, tax and living area, and calls the appraisal endpoint.
// The arithmetic happens in the service; the panel shows the result and the
// accuracy tier.

import 'package:flutter/material.dart';
import 'package:sentin8/sentin8.dart';

import '../app_context.dart';

/// The price panel.
class PricePanel extends StatefulWidget {
  /// Build the panel.
  const PricePanel({super.key});

  @override
  State<PricePanel> createState() => _PricePanelState();
}

class _PricePanelState extends State<PricePanel> {
  String? _listingId;
  Map<String, dynamic>? _listing;
  Map<String, dynamic>? _appraisal;
  String? _error;

  @override
  void initState() {
    super.initState();
    final bus = Real8AppContextProvider.of(context)?.bus;
    bus?.subscribe<SelectionChangedEvent>(
      (event) {
        if (event.kind == 'listing' && event.id != _listingId) {
          _loadListing(event.id);
        }
      },
      replay: true,
    );
  }

  Future<void> _loadListing(String id) async {
    final services = Real8AppContextProvider.of(context)?.services;
    if (services == null) return;
    setState(() {
      _listingId = id;
      _error = null;
    });
    final response = await services.listings.get('/v1/listings/$id');
    if (!mounted) return;
    if (!response.isSuccess) {
      setState(() => _error = response.error ?? 'listing read failed');
      return;
    }
    final data = response.data?['data'] ?? response.data;
    if (data is Map<String, dynamic>) {
      setState(() => _listing = data);
      await _appraise();
    }
  }

  Future<void> _appraise() async {
    final services = Real8AppContextProvider.of(context)?.services;
    final listing = _listing;
    if (services == null || listing == null) return;
    final postal = (listing['postal_code'] ?? '') as String;
    final tax = (listing['tax'] as num?)?.toDouble() ?? 0;
    final area = (listing['living_area'] as num?)?.toDouble() ?? 0;
    if (postal.length != 6 || tax <= 0 || area <= 0) {
      setState(() => _error = 'listing lacks the inputs an appraisal needs');
      return;
    }
    final response = await services.valuation.post(
      '/v1/appraisals',
      body: <String, dynamic>{
        'postal_code': postal,
        'tax': tax,
        'square_feet': area,
      },
    );
    if (!mounted) return;
    if (response.isSuccess) {
      final data = response.data?['data'] ?? response.data;
      setState(() => _appraisal = data is Map<String, dynamic> ? data : null);
    } else {
      setState(() => _error = response.error ?? 'appraisal failed');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(Sentin8Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Price', style: Sentin8Text.headlineMedium),
          const SizedBox(height: Sentin8Spacing.sm),
          if (_listingId == null)
            const Text('Select a listing to appraise it.')
          else if (_error != null)
            Text(_error!, style: const TextStyle(color: Colors.red))
          else if (_listing == null)
            const Center(child: CircularProgressIndicator())
          else ...[
            Text('${_listing!['index'] ?? ''}  ${_listing!['address'] ?? ''}'),
            const SizedBox(height: Sentin8Spacing.sm),
            Text('Listing price: ${_listing!['price'] ?? '-'}'),
            if (_appraisal != null) ...[
              const Divider(),
              Text('Estimated sale: ${_appraisal!['sale']}'),
              Text('Estimated lease: ${_appraisal!['lease']}'),
              Text('Sale accuracy tier: ${_appraisal!['sale_accuracy']}'),
              Text('Matched prefix: ${_appraisal!['matched_prefix'] ?? '-'}'),
            ],
          ],
        ],
      ),
    );
  }
}
