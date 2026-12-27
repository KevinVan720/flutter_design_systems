import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The name of a section, with something at its end: a count, a button.
///
/// What stands at the end goes under the name where the two have no room side
/// by side. A screen reader hears the name as a heading.
///
/// ```dart
/// BacklitSectionHeader(
///   title: const Text('This week'),
///   trailing: BacklitButton.text(onPressed: showAll, child: const Text('All')),
/// )
/// ```
///
/// {@category Containers}
class BacklitSectionHeader extends StatelessWidget {
  /// A header that says [title].
  const BacklitSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.style,
  });

  /// The section's name.
  final Widget title;

  /// What stands at its end.
  final Widget? trailing;

  /// Its look over [BacklitThemeData.sectionHeaderStyle]: the words and the padding.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = BacklitPart(context, [
      style,
      BacklitTheme.of(context).sectionHeaderStyle,
    ], const {});
    final c = part.colors;
    final type = part.theme.textTheme;
    final end = trailing;
    return Padding(
      padding: part.padding(const EdgeInsets.symmetric(vertical: 10)),
      child: RawBesideOrUnder(
        spacing: 12,
        underSpacing: 2,
        end: end == null
            ? null
            : DefaultTextStyle(
                style: type.secondary.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                child: end,
              ),
        child: Semantics(
          header: true,
          child: DefaultTextStyle(
            style: part.text(type.heading, part.ink(c.ink)),
            child: title,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
    );
  }
}
