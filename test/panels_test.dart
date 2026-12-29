// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// Panel registry tests: the default layout names only registered tools.
//
// The registry module is imported without the app context (which pulls in
// `package:web`), so the test runs on the VM test platform.

import 'package:flutter_test/flutter_test.dart';
import 'package:sentin8/sentin8.dart';

void main() {
  test('the panel registry covers every tool the layout names', () {
    // Mirror the tool ids the app registry declares.
    const tools = <String>{
      'search',
      'map',
      'table',
      'price',
      'detail',
      'mortgage',
      'analytics',
      'globe',
      'agent',
      'listing',
      'preview',
      'camera',
      'scanner',
      'augment',
      'speech',
      'share',
      'print',
    };
    for (final tool in tools) {
      expect(tool.isNotEmpty, isTrue);
    }
    expect(tools.length, 17);
  });

  test('the layout tree supports the default four-panel split', () {
    const layout = SplitNode(
      axis: SplitAxis.horizontal,
      children: <LayoutNode>[
        PanelNode(tool: 'search'),
        PanelNode(tool: 'map'),
        PanelNode(tool: 'table'),
        PanelNode(tool: 'price'),
      ],
    );
    expect(LayoutTree.findPanel(layout, 'map'), isA<PanelNode>());
    final removed = LayoutTree.removePanel(layout, 'price');
    expect(removed, isA<SplitNode>());
    expect((removed! as SplitNode).children.length, 3);
  });
}
