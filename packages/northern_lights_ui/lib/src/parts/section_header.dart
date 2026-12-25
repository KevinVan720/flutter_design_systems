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
/// AuroraSectionHeader(
///   title: const Text('This week'),
///   trailing: AuroraButton.text(onPressed: showAll, child: const Text('All')),
/// )
/// ```
///
/// {@category Containers}
class AuroraSectionHeader extends StatelessWidget {
  /// A header that says [title].
  const AuroraSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.style,
  });

  /// The section's name.
  final Widget title;

  /// What stands at its end.
  final Widget? trailing;

  /// Its look over [AuroraThemeData.sectionHeaderStyle]: the words and the padding.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AuroraPart(context, [
      style,
      AuroraTheme.of(context).sectionHeaderStyle,
    ], const {});
    final c = part.colors;
    final type = part.theme.textTheme;
    final end = trailing;
    return Padding(
      padding: part.padding(const EdgeInsets.symmetric(vertical: 8)),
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
      DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
    );
  }
}
