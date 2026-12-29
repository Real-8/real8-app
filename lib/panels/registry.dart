// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// The panel registry: tool id -> title + builder. The workspace host reads
// this map; a layout tree names a tool id.

import 'package:sentin8/sentin8.dart';

import 'agent_panel.dart';
import 'analytics_panel.dart';
import 'detail_panel.dart';
import 'device_panel.dart';
import 'globe_panel.dart';
import 'listing_panel.dart';
import 'map_panel.dart';
import 'mortgage_panel.dart';
import 'preview_panel.dart';
import 'price_panel.dart';
import 'search_panel.dart';
import 'social_panel.dart';
import 'table_panel.dart';

/// The default workspace layout: search on the left, map + table on the
/// right, price and detail stacked below the map.
LayoutNode defaultWorkspaceLayout() => const SplitNode(
      axis: SplitAxis.horizontal,
      children: <LayoutNode>[
        SplitNode(
          axis: SplitAxis.vertical,
          children: <LayoutNode>[
            PanelNode(tool: 'search'),
            PanelNode(tool: 'detail'),
          ],
          weights: <double>[0.45, 0.55],
        ),
        SplitNode(
          axis: SplitAxis.vertical,
          children: <LayoutNode>[
            PanelNode(tool: 'map'),
            PanelNode(tool: 'table'),
          ],
          weights: <double>[0.55, 0.45],
        ),
        SplitNode(
          axis: SplitAxis.vertical,
          children: <LayoutNode>[
            PanelNode(tool: 'price'),
            PanelNode(tool: 'mortgage'),
            PanelNode(tool: 'analytics'),
          ],
          weights: <double>[0.4, 0.3, 0.3],
        ),
      ],
      weights: <double>[0.22, 0.46, 0.32],
    );

/// The tool registry the workspace host paints from.
Map<String, WorkspaceTool> real8Tools() => <String, WorkspaceTool>{
      'search': WorkspaceTool(
        id: 'search',
        title: 'Search',
        builder: (_, __, ___) => const SearchPanel(),
      ),
      'map': WorkspaceTool(
        id: 'map',
        title: 'Map',
        builder: (_, __, ___) => const MapPanel(),
      ),
      'table': WorkspaceTool(
        id: 'table',
        title: 'Listings',
        builder: (_, __, ___) => const TablePanel(),
      ),
      'price': WorkspaceTool(
        id: 'price',
        title: 'Price',
        builder: (_, __, ___) => const PricePanel(),
      ),
      'detail': WorkspaceTool(
        id: 'detail',
        title: 'Property',
        builder: (_, __, ___) => const DetailPanel(),
      ),
      'mortgage': WorkspaceTool(
        id: 'mortgage',
        title: 'Mortgage',
        builder: (_, __, ___) => const MortgagePanel(),
      ),
      'analytics': WorkspaceTool(
        id: 'analytics',
        title: 'Analytics',
        builder: (_, __, ___) => const AnalyticsPanel(),
      ),
      'globe': WorkspaceTool(
        id: 'globe',
        title: 'Globe',
        builder: (_, __, ___) => const GlobePanel(),
      ),
      'agent': WorkspaceTool(
        id: 'agent',
        title: 'Agent',
        builder: (_, __, ___) => const AgentPanel(),
      ),
      'listing': WorkspaceTool(
        id: 'listing',
        title: 'Listing',
        builder: (_, __, ___) => const ListingPanel(),
      ),
      'preview': WorkspaceTool(
        id: 'preview',
        title: 'Preview',
        builder: (_, __, ___) => const PreviewPanel(),
      ),
      'camera': WorkspaceTool(
        id: 'camera',
        title: 'Camera',
        builder: (_, __, ___) => const CameraPanel(),
      ),
      'scanner': WorkspaceTool(
        id: 'scanner',
        title: 'Scanner',
        builder: (_, __, ___) => const ScannerPanel(),
      ),
      'augment': WorkspaceTool(
        id: 'augment',
        title: 'Augment',
        builder: (_, __, ___) => const AugmentPanel(),
      ),
      'speech': WorkspaceTool(
        id: 'speech',
        title: 'Speech',
        builder: (_, __, ___) => const SpeechPanel(),
      ),
      'share': WorkspaceTool(
        id: 'share',
        title: 'Share',
        builder: (_, __, ___) => const SharePanel(),
      ),
      'print': WorkspaceTool(
        id: 'print',
        title: 'Print',
        builder: (_, __, ___) => const PrintPanel(),
      ),
    };
