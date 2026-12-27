import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'disclosure.dart';
import 'kit.dart';
import 'list_group.dart';

/// Rows that open, on one panel, with a hairline between them.
///
/// Its children are [NothingDisclosure]s, each with a [NothingDisclosure.value]
/// of its own. The arrow keys, Home and End go from one to the next.
///
/// ```dart
/// NothingAccordion<String>(
///   multiple: false,
///   initiallyExpanded: const {'returns'},
///   children: const [
///     NothingDisclosure(
///       value: 'returns',
///       title: Text('Can I send it back?'),
///       child: Text('Yes, within thirty days.'),
///     ),
///     NothingDisclosure(
///       value: 'repairs',
///       title: Text('Do you repair it?'),
///       child: Text('Bring it to the workshop.'),
///     ),
///   ],
/// )
/// ```
///
/// {@category Containers}
class NothingAccordion<T> extends StatelessWidget {
  /// [children] on a panel.
  const NothingAccordion({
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

  /// Whether its rows stand on cards; without them they stand on what is
  /// round them, with a line between two.
  final bool framed;

  /// Its look over [NothingThemeData.listGroupStyle]: the cards and the
  /// group's corners.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    return RawAccordion<T>(
      expanded: expanded,
      initiallyExpanded: initiallyExpanded,
      onExpansionChanged: onExpansionChanged,
      multiple: multiple,
      collapsible: collapsible,
      child: framed
          ? NothingPanel(
              part: NothingPart(context, [
                style,
                NothingTheme.of(context).listGroupStyle,
              ], const {}),
              children: children,
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, child) in children.indexed) ...[
                  if (i > 0) const NothingDivider(),
                  child,
                ],
              ],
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
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
