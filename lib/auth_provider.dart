// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// Real8:App auth provider - re-exported from the shared Sentin8 package.
export 'package:sentin8/sentin8.dart' show AppUser, AuthState, BffAuthProvider;

import 'package:sentin8/sentin8.dart';

/// Local alias for the shared BFF auth provider.
typedef AuthProvider = BffAuthProvider;
