import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The name of a section in small grey words, with something at its end: a
/// count, a button.
///
/// What stands at the end goes under the name where the two have no room side
/// by side. A screen reader hears the name as a heading.
///
/// ```dart
/// WeSectionHeader(
///   title: const Text('This week'),
///   trailing: WeButton.text(onPressed: showAll, child: const Text('All')),
/// )
/// ```
///
/// {@category Containers}
class WeSectionHeader extends StatelessWidget {
  /// A header that says [title].
  const WeSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.style,
  });

  /// The section's name.
  final Widget title;

  /// What stands at its end.
  final Widget? trailing;

  /// Its look over [WeThemeData.sectionHeaderStyle]: the words and the
  /// padding.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = WePart(context, [
      style,
      WeTheme.of(context).sectionHeaderStyle,
    ], const {});
    final type = part.type;
    final end = trailing;
    return Padding(
      padding: part.padding(const EdgeInsets.fromLTRB(weSide, 0, weSide, 3)),
      child: RawBesideOrUnder(
        spacing: 12,
        underSpacing: 2,
        end: end == null
            ? null
            : DefaultTextStyle(style: type.secondary, child: end),
        child: Semantics(
          container: true,
          header: true,
          child: DefaultTextStyle(style: weSectionWords(part), child: title),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<WeStyle>('style', style, defaultValue: null),
    );
  }
}

/// The words over a section. Not exported.
TextStyle weSectionWords(WePart part) =>
    part.text(part.type.secondary, part.ink(part.colors.inkMuted));
