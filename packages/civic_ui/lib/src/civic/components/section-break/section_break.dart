import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/style_slots.dart';
import '../../theme.dart';

/// The space around a [CivicSectionBreak].
enum CivicSectionBreakSize {
  /// No space, for a line between rows.
  none,

  /// Some space, for a line inside a section.
  medium,

  /// More space, for a line between sections.
  large,
}

/// A line between two sections of a page. Use it when they have no headings.
///
/// ```dart
/// const CivicSectionBreak(size: CivicSectionBreakSize.large)
/// ```
class CivicSectionBreak extends StatelessWidget {
  /// A line.
  const CivicSectionBreak({
    super.key,
    this.size = CivicSectionBreakSize.none,
    this.style,
  });

  /// The space above and below it.
  final CivicSectionBreakSize size;

  /// Its style, over [CivicThemeData.dividerStyle].
  ///
  /// Uses only `edge`, `padding`, `minimumSize`, `maximumSize` and `fixedSize`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final room = switch (size) {
      CivicSectionBreakSize.none => 0.0,
      CivicSectionBreakSize.medium => CivicSpacing.s16,
      CivicSectionBreakSize.large => CivicSpacing.s32,
    };
    final so = RawStyleOf([style, context.civicTheme.dividerStyle], const {});
    return Padding(
      padding:
          so.padding(Directionality.of(context)) ??
          EdgeInsets.symmetric(vertical: room),
      child: SizedBox(
        // An app's size asks the rule's thickness (its height) and length.
        height: civicAsksSize(so)
            ? civicAskedSize(so, const Size(0, _hairline)).height
            : _hairline,
        width: so.fixedSize?.width ?? double.infinity,
        child: ColoredBox(color: civicDividerColor(context, style)),
      ),
    );
  }

  static const double _hairline = 1;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<CivicSectionBreakSize>(
          'size',
          size,
          defaultValue: CivicSectionBreakSize.none,
        ),
      )
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

/// The colour of a line: from [style], [CivicThemeData.dividerStyle], or else
/// the theme's.
Color civicDividerColor(BuildContext context, CivicStyle? style) {
  final t = context.civicTheme;
  return RawStyleOf([style, t.dividerStyle], const {}).sideColor ?? t.rule;
}
