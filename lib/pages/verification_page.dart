// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// The account verification page.
//
// The Angular page polled the Firebase user until `emailVerified` became true
// and resent Firebase's verification mail. That belongs to Sentin8:Auth now:
// the platform owns the identity record, the verification state and the mail.
// This page shows the session facts the BFF exposes, explains that
// verification is the platform's, and links to the platform's account page.
// It never claims a verified state the session did not report.

import 'package:flutter/material.dart';
import 'package:sentin8/sentin8.dart';

import '../app_context.dart';

/// The verification page.
class VerificationPage extends StatelessWidget {
  /// Build the page.
  const VerificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = Real8AppContextProvider.of(context);
    final auth = app?.auth;
    final user = auth?.state.user;
    final signedIn = auth?.state.isSignedIn ?? false;
    final scopes = auth?.state.scopes ?? const <String>[];
    return Scaffold(
      appBar: AppBar(title: const Text('Account Verification')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(Sentin8Spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Verification', style: Sentin8Text.headlineMedium),
            const SizedBox(height: Sentin8Spacing.sm),
            const Text(
              'Identity, verification links and verification mail are owned by '
              'Sentin8:Auth. This app reads the session the BFF exposes and '
              'does not hold a second identity record.',
              style: Sentin8Text.bodyMedium,
            ),
            const SizedBox(height: Sentin8Spacing.md),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(Sentin8Spacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      signedIn ? 'Signed in' : 'Not signed in',
                      style: Sentin8Text.bodyLarge,
                    ),
                    if (user != null) ...[
                      const SizedBox(height: Sentin8Spacing.sm),
                      Text('Email: ${user.email}',
                          style: Sentin8Text.bodyMedium),
                      Text(
                        'Display name: ${user.displayName ?? user.email}',
                        style: Sentin8Text.bodyMedium,
                      ),
                      const SizedBox(height: Sentin8Spacing.sm),
                      Text(
                        'The session reports ${scopes.length} scopes; a scope '
                        'the BFF does not report is not assumed.',
                        style: Sentin8Text.labelSmall,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: Sentin8Spacing.md),
            const Text(
              'To change or re-verify your account, use the platform account '
              'page. Signing out returns to the sign-in screen.',
              style: Sentin8Text.bodyMedium,
            ),
            const SizedBox(height: Sentin8Spacing.md),
            FilledButton(
              onPressed: () => auth?.signOut(),
              child: const Text('Sign out'),
            ),
          ],
        ),
      ),
    );
  }
}
