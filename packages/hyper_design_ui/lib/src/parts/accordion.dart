import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/outline.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'disclosure.dart';
import 'list_group.dart';
import 'list_tile.dart' show HyperRowPlace;

/// Rows that open, on one card, with a hairline between them.
///
/// Its children are [HyperDisclosure]s, each with a [HyperDisclosure.value]
/// of its own. The arrow keys, Home and End go from one to the next.
///
/// ```dart
/// HyperAccordion<String>(
///   multiple: false,
///   initiallyExpanded: const {'returns'},
///   children: const [
///     HyperDisclosure(
///       value: 'returns',
///       title: Text('Can I send it back?'),
///       child: Text('Yes, within thirty days.'),
///     ),
///     HyperDisclosure(
///       value: 'repairs',
///       title: Text('Do you repair it?'),
///       child: Text('Bring it to the workshop.'),
///     ),
///   ],
/// )
/// ```
///
/// {@category Containers}
class HyperAccordion<T> extends StatelessWidget {
  /// [children] on a panel.
  const HyperAccordion({
    super.key,
    required this.children,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.multiple = true,
    this.collapsible = true,
    this.framed = true,
    this.style,
  });

  /// The rows, from the top.
  final List<Widget> children;

  /// Which are open; its own state when null.
  final Set<T>? expanded;

  /// Which are open at first, while it keeps its own state.
  final Set<T> initiallyExpanded;

  /// Called with those that are open once a press opens or closes one.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether more than one can be open.
  final bool multiple;

  /// Whether the one open can be closed, where only one can be.
  final bool collapsible;

  /// Whether it brings its panel; without one it stands on what is round it.
  final bool framed;

  /// Its look over [HyperThemeData.listGroupStyle]: the panel, the corner and the padding round the rows.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final rows = [
      for (final (i, child) in children.indexed) ...[
        if (i > 0) const HyperPanelRule(),
        HyperRowPlace(
          corners: !framed
              ? HyperRoundedCorners.none
              : children.length == 1
              ? HyperRoundedCorners.all
              : i == 0
              ? HyperRoundedCorners.top
              : i == children.length - 1
              ? HyperRoundedCorners.bottom
              : HyperRoundedCorners.none,
          child: child,
        ),
      ],
    ];
    return RawAccordion<T>(
      expanded: expanded,
      initiallyExpanded: initiallyExpanded,
      onExpansionChanged: onExpansionChanged,
      multiple: multiple,
      collapsible: collapsible,
      child: framed
          ? HyperPanel(
              part: HyperPart(context, [
                style,
                HyperTheme.of(context).listGroupStyle,
              ], const {}),
              children: rows,
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rows,
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('multiple', value: multiple, ifFalse: 'one at a time'))
      ..add(FlagProperty('framed', value: framed, ifFalse: 'bare'))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
