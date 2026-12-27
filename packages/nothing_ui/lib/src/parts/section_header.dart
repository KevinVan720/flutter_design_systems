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
/// NothingSectionHeader(
///   title: const Text('This week'),
///   trailing: NothingButton.text(onPressed: showAll, child: const Text('All')),
/// )
/// ```
///
/// {@category Containers}
class NothingSectionHeader extends StatelessWidget {
  /// A header that says [title].
  const NothingSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.style,
  });

  /// The section's name.
  final Widget title;

  /// What stands at its end.
  final Widget? trailing;

  /// Its look over [NothingThemeData.sectionHeaderStyle]: the words and the
  /// padding.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, [
      style,
      NothingTheme.of(context).sectionHeaderStyle,
    ], const {});
    final type = part.type;
    final end = trailing;
    return Padding(
      padding: part.padding(
        EdgeInsets.fromLTRB(8, 9, 8, part.isCompact ? 9 : 16),
      ),
      child: RawBesideOrUnder(
        spacing: 12,
        underSpacing: 2,
        end: end == null
            ? null
            : DefaultTextStyle(style: type.secondary, child: end),
        child: Semantics(
          container: true,
          header: true,
          child: DefaultTextStyle(
            style: nothingSectionWords(part),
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
      DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
    );
  }
}

/// The words over a section. Not exported.
TextStyle nothingSectionWords(NothingPart part) => part.text(
  part.type.label.copyWith(height: part.type.secondary.height),
  part.ink(part.colors.inkMuted),
);
