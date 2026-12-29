// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// Real8:App services - one BFF proxy client per Real8 service.
//
// Every call goes through Sentin8:BFF: {bff}/proxy/{service}/{path}. The app
// holds no access token; the browser session cookie is the credential and the
// BFF attaches the tenant-resolved user token server-side (DESIGN.md §2).

export 'package:sentin8/sentin8.dart'
    show
        ApiResponse,
        BffApiClient,
        generateCorrelationId,
        LayoutNode,
        LayoutTree,
        PanelNode,
        PoppedOutPanel,
        SplitAxis,
        SplitNode,
        WorkspaceBus,
        WorkspaceEvent,
        WorkspaceHost,
        WorkspaceLayout,
        WorkspaceTool,
        FilterChangedEvent,
        QueryResultEvent,
        SelectionChangedEvent,
        BoundsChangedEvent;

// The floorplan vocabulary belongs to the real8 vertical, not the platform:
// the plan model, the 2D editor, the 3D stage and the door/item catalogues
// come from the real8-owned package.
export 'package:real8_floorplan_ui/real8_floorplan_ui.dart';

import 'package:sentin8/sentin8.dart';

/// The Real8 service proxy clients the product app drives.
class Real8Services {
  final BffApiClient accounts;
  final BffApiClient mls;
  final BffApiClient listings;
  final BffApiClient valuation;
  final BffApiClient floorplan;
  final BffApiClient geo;

  Real8Services._({
    required this.accounts,
    required this.mls,
    required this.listings,
    required this.valuation,
    required this.floorplan,
    required this.geo,
  });

  /// Build the per-service BFF clients for one tenant session.
  factory Real8Services({
    required String bffBaseUrl,
    String? csrfToken,
    String? correlationId,
  }) {
    final base = bffBaseUrl.replaceAll(RegExp(r'/+$'), '');
    BffApiClient client(String service) => BffApiClient(
          bffBaseUrl: base,
          serviceName: service,
          csrfToken: csrfToken,
          correlationId: correlationId,
        );
    return Real8Services._(
      accounts: client('real8-accounts'),
      mls: client('real8-mls'),
      listings: client('real8-listings'),
      valuation: client('real8-valuation'),
      floorplan: client('real8-floorplan'),
      geo: client('real8-geo'),
    );
  }
}
