import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../helpers/styled.dart';
import '../component_themes.dart';
import '../helpers/cap_label.dart';
import '../theme.dart';

/// A line of details: a text with something short before and after it, such as
/// an id and a time. The text is cut when there is no room.
///
/// At large text sizes it takes more lines.
///
/// ```dart
/// MinimalMetaRow(leading: Text('1047'), middle: Text('Hanna Berg · 3 loaves'), trailing: Text('09:30'))
/// ```
class MinimalMetaRow extends StatelessWidget {
  /// A line around [middle].
  const MinimalMetaRow({
    required this.middle,
    this.leading,
    this.leadingWidth,
    this.trailing,
    this.spacing = MinimalSpacing.s8,
    this.style,
    super.key,
  });

  /// The text in the middle.
  final Widget middle;

  /// Something short at the start.
  final Widget? leading;

  /// The least width of [leading], so that the texts of several lines start at
  /// the same place; null uses its own width.
  final double? leadingWidth;

  /// Something short at the end.
  final Widget? trailing;

  /// The gap between two texts.
  final double spacing;

  /// Its style, over [MinimalComponentThemes.metaRow]. The colour and the text
  /// style are those of [middle].
  ///
  /// Uses only `foregroundColor`, `textStyle`, `padding`, `minimumSize`,
  /// `maximumSize` and `fixedSize`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.metaRow], const {});
    final room = so.paddingIn(context);
    Widget framed(Widget row) =>
        so.sized(room == null ? row : Padding(padding: room, child: row));
    final middleType = so.textStyle == null && so.foregroundColor == null
        ? t.bodySmall
        : so.text(
            t.bodySmall,
            so.foregroundColor ?? t.bodySmall.color ?? t.foreground,
          );
    final figure = t.mono.c(t.mutedForeground);
    final slot = leadingWidth;
    Widget? lead = leading == null
        ? null
        : DefaultTextStyle.merge(
            style: figure,
            child: minimalCapLabel(leading!),
          );
    if (lead != null && slot != null) {
      lead = ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: MediaQuery.textScalerOf(context).scale(slot),
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: lead,
        ),
      );
    }
    // At large text the slots flow onto lines of their own (the middle
    // still ellipsizes at the row's width) rather than run off the line.
    if (MediaQuery.textScalerOf(context).scale(10) / 10 >=
        MinimalChromeMetrics.rowStackScale) {
      return framed(
        DefaultTextStyle.merge(
          style: middleType,
          child: Wrap(
            spacing: spacing,
            runSpacing: MinimalSpacing.s2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ?lead,
              DefaultTextStyle.merge(
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
                child: minimalCapLabel(middle),
              ),
              if (trailing != null)
                DefaultTextStyle.merge(
                  style: figure,
                  child: minimalCapLabel(trailing!),
                ),
            ],
          ),
        ),
      );
    }
    return framed(
      DefaultTextStyle.merge(
        style: middleType,
        child: Row(
          children: <Widget>[
            if (lead != null) ...<Widget>[lead, SizedBox(width: spacing)],
            Expanded(
              child: DefaultTextStyle.merge(
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
                child: minimalCapLabel(middle),
              ),
            ),
            if (trailing != null) ...<Widget>[
              SizedBox(width: spacing),
              DefaultTextStyle.merge(
                style: figure,
                child: minimalCapLabel(trailing!),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('leadingWidth', leadingWidth, defaultValue: null))
      ..add(DoubleProperty('spacing', spacing, defaultValue: MinimalSpacing.s8))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
