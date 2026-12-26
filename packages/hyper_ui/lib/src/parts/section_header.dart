import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The name of a section in small capitals over its card, with something at
/// its end: a count, a button.
///
/// What stands at the end goes under the name where the two have no room side
/// by side. A screen reader hears the name as a heading.
///
/// ```dart
/// HyperSectionHeader(
///   title: const Text('This week'),
///   trailing: HyperButton.text(onPressed: showAll, child: const Text('All')),
/// )
/// ```
///
/// {@category Containers}
class HyperSectionHeader extends StatelessWidget {
  /// A header that says [title].
  const HyperSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.capitals = true,
    this.style,
  });

  /// The section's name.
  final Widget title;

  /// What stands at its end.
  final Widget? trailing;

  /// Whether its words are set in capitals, in scripts that have them.
  final bool capitals;

  /// Its look over [HyperThemeData.sectionHeaderStyle]: the words and the padding.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, [
      style,
      HyperTheme.of(context).sectionHeaderStyle,
    ], const {});
    final c = part.colors;
    final type = part.theme.textTheme;
    final end = trailing;
    return Padding(
      padding: part.padding(const EdgeInsets.fromLTRB(16, 15, 16, 11.5)),
      child: RawBesideOrUnder(
        spacing: 12,
        underSpacing: 2,
        end: end == null
            ? null
            : DefaultTextStyle(style: type.secondary, child: end),
        child: Semantics(
          header: true,
          child: DefaultTextStyle(
            style: part.text(type.heading, part.ink(c.label)),
            child: capitals ? _capitals(title) : title,
          ),
        ),
      ),
    );
  }

  // The words in capitals; a screen reader hears them as they were given.
  static Widget _capitals(Widget words) {
    if (words is! Text) return words;
    final said = words.data;
    if (said == null) return words;
    return Text(
      said.toUpperCase(),
      key: words.key,
      style: words.style,
      textAlign: words.textAlign,
      maxLines: words.maxLines,
      overflow: words.overflow,
      semanticsLabel: words.semanticsLabel ?? said,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
    );
  }
}
