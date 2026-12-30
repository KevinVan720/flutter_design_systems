/// A heading that can be pressed ([RawPressableHeading]).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'internal/browser_menu.dart';
import 'internal/heading_level.dart';

/// Tells a screen reader that a control is a heading too, such as the heading
/// of an accordion or of a table's column.
///
/// Don't set `Semantics.header` inside [child] as well. `RawDisclosure` (with
/// `heading`) and `RawDataTable` already do this for you.
///
/// ```dart
/// RawPressableHeading(
///   level: 3,
///   child: Semantics(
///     expanded: true,
///     child: RawButton(
///       onPressed: () {},
///       builder: (context, states, _) => const Text('Returns'),
///     ),
///   ),
/// )
/// ```
///
/// {@category Controls}
class RawPressableHeading extends StatelessWidget {
  /// Makes [child] a heading.
  const RawPressableHeading({super.key, this.level, required this.child})
    : assert(
        level == null || (level >= 1 && level <= 6),
        'a heading level is 1 to 6',
      );

  /// The level of the heading, from 1 to 6; null is 2 on the web and Android,
  /// and none on other platforms.
  final int? level;

  /// The control, such as a `RawButton`.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawBrowserMenu.inBrowser
      ? Semantics(
          container: true,
          explicitChildNodes: true,
          header: true,
          // With children and no level the engine would make it a <header>,
          // the page's banner.
          headingLevel: level ?? 2,
          child: MergeSemantics(child: child),
        )
      : MergeSemantics(
          child: Semantics(
            header: true,
            headingLevel: level ?? rawHeadingLevel,
            child: child,
          ),
        );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('level', level, defaultValue: null));
  }
}
