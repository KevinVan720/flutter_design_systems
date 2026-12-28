import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'disclosure.dart';
import 'kit.dart';
import 'list_group.dart';

/// Rows that open, on one white ground, with a thin line between them.
///
/// Its children are [WeDisclosure]s, each with a [WeDisclosure.value]
/// of its own. The arrow keys, Home and End go from one to the next.
///
/// ```dart
/// WeAccordion<String>(
///   multiple: false,
///   initiallyExpanded: const {'returns'},
///   children: const [
///     WeDisclosure(
///       value: 'returns',
///       title: Text('Can I send it back?'),
///       child: Text('Yes, within thirty days.'),
///     ),
///     WeDisclosure(
///       value: 'repairs',
///       title: Text('Do you repair it?'),
///       child: Text('Bring it to the workshop.'),
///     ),
///   ],
/// )
/// ```
///
/// {@category Containers}
class WeAccordion<T> extends StatelessWidget {
  /// [children] on one ground.
  const WeAccordion({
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

  /// Whether its rows have a ground; without one they stand on what is round
  /// them, with a line between two.
  final bool framed;

  /// Its look over [WeThemeData.listGroupStyle]: the ground and
  /// the corners.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    return RawAccordion<T>(
      expanded: expanded,
      initiallyExpanded: initiallyExpanded,
      onExpansionChanged: onExpansionChanged,
      multiple: multiple,
      collapsible: collapsible,
      child: framed
          ? WePanel(
              part: WePart(context, [
                style,
                WeTheme.of(context).listGroupStyle,
              ], const {}),
              children: children,
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, child) in children.indexed) ...[
                  if (i > 0) const WeDivider(),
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
