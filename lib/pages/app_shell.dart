// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// Real8:App shell - sidebar navigation and hash routing.
//
// The app is a reading surface over the Real8 services: every page loads its
// rows through the BFF proxy and renders them. Hash routes address
// `#/{page}` (e.g. `#/listings`, `#/appraisal`). The sidebar carries the
// tenant brand and the signed-in user menu.

import 'dart:js_interop';

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

import '../app_context.dart';
import '../auth_provider.dart';
import '../theme.dart';
import 'agents_page.dart';
import 'appraisal_page.dart';
import 'boards_page.dart';
import 'floorplan_page.dart';
import 'listings_page.dart';
import 'offices_page.dart';
import 'chats_page.dart';
import 'floorplan_editor_page.dart';
import 'legal_pages.dart';
import 'person_page.dart';
import 'places_page.dart';
import 'profile_pages.dart';
import 'diagnostics_page.dart';
import 'verification_page.dart';
import 'workspace_page.dart';

/// One navigation entry.
class _NavItem {
  final String label;
  final IconData icon;
  final String route;

  const _NavItem(this.label, this.icon, this.route);
}

/// The page tree of the product app.
class _Real8Nav {
  /// Landing route for the app.
  static const String defaultRoute = '/listings';

  /// The pages in sidebar order.
  static const List<_NavItem> items = [
    _NavItem('Workspace', Icons.space_dashboard, '/workspace'),
    _NavItem('Floorplan', Icons.architecture, '/floorplan'),
    _NavItem('Profile', Icons.person, '/profile'),
    _NavItem('Listings', Icons.home_work, '/listings'),
    _NavItem('Appraisal', Icons.calculate, '/appraisal'),
    _NavItem('Floorplans', Icons.architecture, '/floorplans'),
    _NavItem('Places', Icons.map, '/places'),
    _NavItem('Agents', Icons.badge, '/agents'),
    _NavItem('Offices', Icons.business_center, '/offices'),
    _NavItem('Boards', Icons.dashboard_customize, '/boards'),
    _NavItem('Messages', Icons.forum, '/chats'),
    _NavItem('Subscription', Icons.credit_card, '/subscription'),
    _NavItem('Verification', Icons.verified_user, '/verification'),
    _NavItem('Ask', Icons.help, '/ask'),
    _NavItem('Feedback', Icons.feedback, '/feedback'),
    _NavItem('Contact', Icons.contact_mail, '/contact'),
    _NavItem('Privacy', Icons.privacy_tip, '/privacy'),
    _NavItem('Terms', Icons.description, '/terms'),
    _NavItem('Diagnostics', Icons.bug_report, '/diagnostics'),
  ];
}

/// The Real8 product app shell.
class Real8AppShell extends StatefulWidget {
  /// Build the shell.
  const Real8AppShell({super.key});

  @override
  State<Real8AppShell> createState() => _Real8AppShellState();
}

class _Real8AppShellState extends State<Real8AppShell> {
  String _route = '/';
  bool _railCollapsed = false;

  @override
  void initState() {
    super.initState();
    final hash = web.window.location.hash;
    final route = hash.replaceFirst('#', '');
    _route = route.isEmpty ? _Real8Nav.defaultRoute : route;
    web.window.addEventListener(
      'hashchange',
      ((web.Event event) {
        final next = web.window.location.hash.replaceFirst('#', '');
        if (next.isNotEmpty && next != _route) {
          setState(() {
            _route = next;
          });
        }
      }).toJS,
    );
  }

  void _navigate(String route) {
    final target = route.isEmpty ? _Real8Nav.defaultRoute : route;
    web.window.history.replaceState(null, '', '#$target');
    setState(() {
      _route = target;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appContext = Real8AppContextProvider.of(context);
    final auth = appContext?.auth;
    final isSignedIn = auth?.state.isSignedIn ?? false;
    final runtime = appContext?.runtimeContext;
    final appName =
        (runtime?.appName.isNotEmpty ?? false) ? runtime!.appName : 'Real8';
    final displayName = runtime?.displayName ?? appName;
    final logoUrl = runtime?.brandLogoUrl ?? '';

    if (appContext == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!isSignedIn) {
      return _SignInPage(
        auth: auth,
        displayName: displayName,
        logoUrl: logoUrl,
      );
    }

    return Scaffold(
      body: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: _railCollapsed ? 72 : 260,
            child: _Sidebar(
              route: _route,
              onNavigate: _navigate,
              appName: appName,
              logoUrl: logoUrl,
              auth: auth,
              collapsed: _railCollapsed,
              onToggleRail: () => setState(() {
                _railCollapsed = !_railCollapsed;
              }),
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: _PageContent(route: _route)),
        ],
      ),
    );
  }
}

class _SignInPage extends StatelessWidget {
  final BffAuthProvider? auth;
  final String displayName;
  final String logoUrl;

  const _SignInPage({
    required this.auth,
    required this.displayName,
    required this.logoUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: GlassPanel(
          child: Padding(
            padding: const EdgeInsets.all(Sentin8Spacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (logoUrl.isNotEmpty)
                  Image.network(
                    logoUrl,
                    height: 96,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.home_work,
                      size: 64,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  )
                else
                  Icon(
                    Icons.home_work,
                    size: 64,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                const SizedBox(height: Sentin8Spacing.lg),
                Text(displayName, style: Sentin8Text.headlineLarge),
                const SizedBox(height: Sentin8Spacing.sm),
                const Text(
                  'Real estate intelligence',
                  style: Sentin8Text.bodyMedium,
                ),
                const SizedBox(height: Sentin8Spacing.xl),
                FilledButton.icon(
                  onPressed: () => auth?.signInWithAuth(),
                  icon: const Icon(Icons.login),
                  label: const Text('Sign In'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  final String route;
  final void Function(String) onNavigate;
  final String appName;
  final String logoUrl;
  final BffAuthProvider? auth;
  final bool collapsed;
  final VoidCallback onToggleRail;

  const _Sidebar({
    required this.route,
    required this.onNavigate,
    required this.appName,
    required this.logoUrl,
    required this.auth,
    required this.collapsed,
    required this.onToggleRail,
  });

  @override
  Widget build(BuildContext context) {
    final rail = Theme.of(context).colorScheme.surface;
    if (collapsed) {
      return Material(
        color: rail,
        child: Column(
          children: [
            SidebarBrand(
              logoUrl: logoUrl,
              appName: appName,
              fallbackIcon: Icons.home_work,
              collapsed: true,
              onToggle: onToggleRail,
            ),
            const Divider(),
            Expanded(
              child: ListView(
                padding:
                    const EdgeInsets.symmetric(vertical: Sentin8Spacing.sm),
                children: [
                  for (final item in _Real8Nav.items)
                    _SimpleNavItem(
                      item: item,
                      route: route,
                      onNavigate: onNavigate,
                      collapsed: true,
                    ),
                ],
              ),
            ),
            if (auth != null) ...[
              const Divider(),
              Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: Sentin8Spacing.xs),
                child: UserMenu(auth: auth!, collapsed: true),
              ),
            ],
          ],
        ),
      );
    }
    return Material(
      color: rail,
      child: Column(
        children: [
          SidebarBrand(
            logoUrl: logoUrl,
            appName: appName,
            fallbackIcon: Icons.home_work,
            onToggle: onToggleRail,
          ),
          const Divider(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: Sentin8Spacing.lg),
              children: [
                for (final item in _Real8Nav.items)
                  _SimpleNavItem(
                    item: item,
                    route: route,
                    onNavigate: onNavigate,
                  ),
              ],
            ),
          ),
          const Divider(),
          if (auth != null) UserMenu(auth: auth!),
        ],
      ),
    );
  }
}

class _SimpleNavItem extends StatelessWidget {
  final _NavItem item;
  final String route;
  final void Function(String) onNavigate;
  final bool collapsed;

  const _SimpleNavItem({
    required this.item,
    required this.route,
    required this.onNavigate,
    this.collapsed = false,
  });

  @override
  Widget build(BuildContext context) {
    final selected = route == item.route;
    if (collapsed) {
      return Semantics(
        button: true,
        selected: selected,
        label: item.label,
        child: Center(
          child: IconButton(
            icon: Icon(
              item.icon,
              size: 22,
              color: selected ? Theme.of(context).colorScheme.primary : null,
            ),
            tooltip: item.label,
            onPressed: () => onNavigate(item.route),
          ),
        ),
      );
    }
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: ListTile(
        leading: Icon(
          item.icon,
          size: 20,
          color: selected ? Theme.of(context).colorScheme.primary : null,
        ),
        title: Text(
          item.label,
          style: TextStyle(
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        selected: selected,
        onTap: () => onNavigate(item.route),
      ),
    );
  }
}

class _PageContent extends StatelessWidget {
  final String route;

  const _PageContent({required this.route});

  @override
  Widget build(BuildContext context) {
    switch (route) {
      case '/workspace':
        return const WorkspacePage();
      case '/floorplan':
        return const FloorplanEditorPage(
            designId: '00000000-0000-0000-0000-000000000000');
      case '/profile':
        return const PersonPage();
      case '/listings':
        return const ListingsPage();
      case '/appraisal':
        return const AppraisalPage();
      case '/floorplans':
        return const FloorplanPage();
      case '/places':
        return const PlacesPage();
      case '/agents':
        return const AgentsPage();
      case '/offices':
        return const OfficesPage();
      case '/boards':
        return const BoardsPage();
      case '/chats':
        return const ChatsPage();
      case '/subscription':
        return const SubscriptionPage();
      case '/verification':
        return const VerificationPage();
      case '/ask':
        return const AskPage();
      case '/feedback':
        return const FeedbackPage();
      case '/contact':
        return const ContactPage();
      case '/privacy':
        return const PrivacyPolicyPage();
      case '/terms':
        return const TermsOfServicePage();
      case '/diagnostics':
        return const DiagnosticsPage();
      default:
        return const ListingsPage();
    }
  }
}
