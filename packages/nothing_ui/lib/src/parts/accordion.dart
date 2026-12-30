import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'disclosure.dart';
import 'kit.dart';
import 'list_group.dart';

/// Several [NothingDisclosure]s below each other, of which one or, with
/// [multiple], several can be open.
///
/// Give each a [NothingDisclosure.value]. With a keyboard, the arrow keys move
/// between them.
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
  /// A list of [children].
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

  /// The sections.
  final List<Widget> children;

  /// The open sections, if you keep the state yourself; null lets it keep its
  /// own.
  final Set<T>? expanded;

  /// The sections that are open at first, if you don't give [expanded].
  final Set<T> initiallyExpanded;

  /// Called with the open sections when one opens or closes.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several can be open at once.
  final bool multiple;

  /// Whether the open one can be closed, where only one can be open.
  final bool collapsible;

  /// Whether its rows are on cards. Without them there is a line between two
  /// rows.
  final bool framed;

  /// Its style, over [NothingThemeData.listGroupStyle]: the cards and the
  /// corners.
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
