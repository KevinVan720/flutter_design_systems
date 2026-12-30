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

/// Several [OneDisclosure]s below each other, of which one or, with [multiple], several can be open.
///
/// Give each a [OneDisclosure.value]. With a keyboard, the arrow keys move between them.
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
  /// A list of [children].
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

  /// The sections.
  final List<Widget> children;

  /// The open sections, if you keep the state yourself; null lets it keep its own.
  final Set<T>? expanded;

  /// The sections that are open at first, if you don't give [expanded].
  final Set<T> initiallyExpanded;

  /// Called with the open sections when one opens or closes.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several can be open at once.
  final bool multiple;

  /// Whether the open one can be closed, where only one can be open.
  final bool collapsible;

  /// Whether it has a panel around it.
  final bool framed;

  /// Its style, over [OneThemeData.listGroupStyle]: the panel, the corners and the space around the rows.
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
