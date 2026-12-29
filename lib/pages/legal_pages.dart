// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// The legal pages (privacy policy and terms of service) migrated from the
// Angular legal routes.

import 'package:flutter/material.dart';
import 'package:sentin8/sentin8.dart';

/// The privacy policy page.
class PrivacyPolicyPage extends StatelessWidget {
  /// Build the page.
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(Sentin8Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('Privacy Policy', style: Sentin8Text.headlineLarge),
            SizedBox(height: Sentin8Spacing.md),
            Text(
              'Real8 processes real estate data on behalf of the tenant. '
              'The tenant resolves from the request hostname; every record is '
              'isolated to its environment.',
            ),
          ],
        ),
      ),
    );
  }
}

/// The terms of service page.
class TermsOfServicePage extends StatelessWidget {
  /// Build the page.
  const TermsOfServicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Terms of Service')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(Sentin8Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('Terms of Service', style: Sentin8Text.headlineLarge),
            SizedBox(height: Sentin8Spacing.md),
            Text(
              'Use of Real8 is governed by the agreement between the tenant '
              'and the operator. Data comes from registered MLS boards under '
              'their own terms.',
            ),
          ],
        ),
      ),
    );
  }
}
