import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'disclosure.dart';
import 'kit.dart';
import 'list_group.dart';

/// Several [WeDisclosure]s below each other, each with its own
/// [WeDisclosure.value].
///
/// The arrow keys, Home and End move between them.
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
  /// A list of [children].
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

  /// The rows, in order, usually [WeDisclosure]s.
  final List<Widget> children;

  /// The values of the open rows. When null, it keeps them itself.
  final Set<T>? expanded;

  /// The values of the rows that are open at first, when [expanded] is null.
  final Set<T> initiallyExpanded;

  /// Called with the values of the open rows after one is opened or closed.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether more than one can be open.
  final bool multiple;

  /// Whether the open row can be closed, when only one can be open.
  final bool collapsible;

  /// Whether it has a background. Without one, there is only a line between the
  /// rows.
  final bool framed;

  /// Its style, over [WeThemeData.listGroupStyle], when it is [framed].
  ///
  /// Uses only `backgroundColor`, the border, `borderRadius` and `shadows`.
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
