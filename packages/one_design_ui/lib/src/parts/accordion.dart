import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/outline.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'disclosure.dart';
import 'list_group.dart';
import 'list_tile.dart' show OneRowPlace;

/// Rows that open, on one card, with a line between them.
///
/// Its children are [OneDisclosure]s, each with a [OneDisclosure.value]
/// of its own. The arrow keys, Home and End go from one to the next.
///
/// ```dart
/// OneAccordion<String>(
///   multiple: false,
///   initiallyExpanded: const {'returns'},
///   children: const [
///     OneDisclosure(
///       value: 'returns',
///       title: Text('Can I send it back?'),
///       child: Text('Yes, within thirty days.'),
///     ),
///     OneDisclosure(
///       value: 'repairs',
///       title: Text('Do you repair it?'),
///       child: Text('Bring it to the workshop.'),
///     ),
///   ],
/// )
/// ```
///
/// {@category Containers}
class OneAccordion<T> extends StatelessWidget {
  /// [children] on a panel.
  const OneAccordion({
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

  /// Its look over [OneThemeData.listGroupStyle]: the panel, the corner and the padding round the rows.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final lines = OneTheme.of(context).feel.lines ?? true;
    final rows = [
      for (final (i, child) in children.indexed) ...[
        if (i > 0 && lines) const OnePanelRule(),
        OneRowPlace(
          corners: !framed
              ? OneRoundedCorners.none
              : children.length == 1
              ? OneRoundedCorners.all
              : i == 0
              ? OneRoundedCorners.top
              : i == children.length - 1
              ? OneRoundedCorners.bottom
              : OneRoundedCorners.none,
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
          ? OnePanel(
              part: OnePart(context, [
                style,
                OneTheme.of(context).listGroupStyle,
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}
