// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// Real8:App app context - central runtime state.
//
// Holds the AppRuntimeContext, the BFF auth provider and the per-service
// clients, and provides them to the widget tree through an InheritedNotifier
// so the shell follows sign-in and sign-out without any polling.

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

import 'auth_provider.dart';
import 'bootstrap.dart';
import 'services.dart';

/// Central app context tying runtime context, auth and services together.
class Real8AppContext extends ChangeNotifier {
  /// Singleton instance for the one app window.
  static Real8AppContext? instance;

  final AppRuntimeContext runtimeContext;
  final AuthProvider auth;
  final String correlationId;

  Real8AppContext._({
    required this.runtimeContext,
    required this.auth,
    required this.correlationId,
  }) {
    Real8AppContext.instance = this;
    auth.addListener(_onAuthChanged);
    _updateServices();
  }

  /// Create the app context after bootstrap.
  static Future<Real8AppContext> create(
    AppRuntimeContext runtimeContext,
  ) async {
    final correlationId = generateCorrelationId(
      prefix: 'real8-app',
    );
    final auth = AuthProvider(
      bffBaseUrl: runtimeContext.bffBaseUrl,
      authDomain: runtimeContext.authDomain,
    );
    auth.onRedirect = (String url) {
      web.window.location.href = url;
    };
    await auth.init();
    return Real8AppContext._(
      runtimeContext: runtimeContext,
      auth: auth,
      correlationId: correlationId,
    );
  }

  Real8Services? _services;

  /// Typed per-service clients, rebuilt when the session changes.
  Real8Services? get services => _services;

  /// The shared workspace message bus (the one panel-to-panel channel).
  final WorkspaceBus bus = WorkspaceBus();

  /// A saved workspace layout name (persisted through real8-accounts).
  String layoutName = 'default';

  void _onAuthChanged() {
    _updateServices();
    notifyListeners();
  }

  void _updateServices() {
    _services = Real8Services(
      bffBaseUrl: runtimeContext.bffBaseUrl,
      csrfToken: auth.csrfToken,
      correlationId: correlationId,
    );
  }

  @override
  void dispose() {
    auth.removeListener(_onAuthChanged);
    auth.dispose();
    bus.dispose();
    Real8AppContext.instance = null;
    super.dispose();
  }
}

/// Provides the [Real8AppContext] to the widget tree.
class Real8AppContextProvider extends StatefulWidget {
  /// The resolved runtime context.
  final AppRuntimeContext runtimeContext;

  /// The subtree that reads the context.
  final Widget child;

  /// Build the provider around [child].
  const Real8AppContextProvider({
    super.key,
    required this.runtimeContext,
    required this.child,
  });

  /// Read the context from the nearest provider, or null outside one.
  static Real8AppContext? of(BuildContext context) {
    final inherited =
        context.dependOnInheritedWidgetOfExactType<Real8AppContextInherited>();
    return inherited?.context;
  }

  @override
  State<Real8AppContextProvider> createState() =>
      _Real8AppContextProviderState();
}

class _Real8AppContextProviderState extends State<Real8AppContextProvider> {
  Real8AppContext? _context;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final created = await Real8AppContext.create(widget.runtimeContext);
    if (mounted) {
      setState(() {
        _context = created;
      });
    }
  }

  @override
  void dispose() {
    _context?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_context == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Real8AppContextInherited(
      context: _context!,
      child: widget.child,
    );
  }
}

/// The inherited holder for [Real8AppContext].
class Real8AppContextInherited extends InheritedNotifier<Real8AppContext> {
  /// Wrap [child] with the app [context].
  const Real8AppContextInherited({
    super.key,
    required Real8AppContext context,
    required super.child,
  }) : super(notifier: context);

  /// The app context value.
  Real8AppContext get context => notifier!;
}
