import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'kit.dart' show OneDivider;

/// The name of a section over its card, with a fine dotted line after it or with
/// something at its end: a count, a button.
///
/// What stands at the end goes under the name where the two have no room side
/// by side. A screen reader hears the name as a heading.
///
/// ```dart
/// OneSectionHeader(
///   title: const Text('This week'),
///   trailing: OneButton.text(
///     size: OneButtonSize.small,
///     onPressed: showAll,
///     child: const Text('View all'),
///   ),
/// )
/// ```
///
/// {@category Containers}
class OneSectionHeader extends StatelessWidget {
  /// A header that says [title].
  const OneSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.dotted = false,
    this.style,
  });

  /// The section's name.
  final Widget title;

  /// What stands at its end.
  final Widget? trailing;

  /// Whether a dotted line runs from the name to the end of the line.
  final bool dotted;

  /// Its look over [OneThemeData.sectionHeaderStyle]: the words and the padding.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, [
      style,
      OneTheme.of(context).sectionHeaderStyle,
    ], const {});
    final c = part.colors;
    final type = part.theme.textTheme;
    final end = trailing;
    final name = Semantics(
      header: true,
      child: DefaultTextStyle(
        style: part.text(type.heading, part.ink(c.inkMuted)),
        child: title,
      ),
    );
    return Padding(
      padding: part.padding(const EdgeInsets.fromLTRB(18, 16, 18, 6)),
      child: dotted && end == null
          ? Row(
              spacing: 12,
              children: [
                Flexible(flex: 0, child: name),
                const Expanded(child: OneDivider.dotted()),
              ],
            )
          : RawBesideOrUnder(
              spacing: 12,
              underSpacing: 2,
              end: end == null
                  ? null
                  : DefaultTextStyle(style: type.secondary, child: end),
              child: name,
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<OneStyle>('style', style, defaultValue: null),
    );
  }
}
