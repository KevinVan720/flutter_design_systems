import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../helpers/styled.dart';
import '../component_themes.dart';
import '../helpers/cap_label.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'card.dart';
import 'group_header.dart';
import 'pressable.dart';

/// A part of a page with a heading, which can have a number and a button at its
/// end.
///
/// ```dart
/// MinimalSection(title: 'Last 12 weeks', count: Text('71 / 84'), child: heatmap)
/// ```
class MinimalSection extends StatelessWidget {
  /// A section titled [title].
  const MinimalSection({
    super.key,
    required this.title,
    required this.child,
    this.count,
    this.actionLabel,
    this.onAction,
    this.gutter = false,
    this.style,
  });

  /// The heading, shown in capitals.
  final String title;

  /// Its content.
  final Widget child;

  /// A number at the end of the heading, such as `2/3`.
  final Widget? count;

  /// The label of a button at the end of the heading, such as "View all".
  final Widget? actionLabel;

  /// Called when that button is pressed; null disables it.
  final VoidCallback? onAction;

  /// Whether the heading gets the side padding of the page
  /// ([MinimalChromeMetrics.gutter]) or the card, to line up with the rows of a
  /// [MinimalListSection]. [child] never gets one.
  final bool gutter;

  /// The style of the heading, over [MinimalComponentThemes.sectionHeader], as
  /// [MinimalSectionHeader.style].
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.sectionHeader], const {});
    final label = actionLabel;
    final figure = count;
    final side = !gutter
        ? EdgeInsets.zero
        : MinimalCard.rowInsetOf(context) ?? MinimalInsets.gutter;
    final Widget? action = label == null
        ? null
        : MinimalPressable(
            onPressed: onAction,
            // An action label with nothing behind it is a disabled control:
            // the ink, which the pressable dims as it dims every disabled
            // control (the muted ink dimmed again all but vanished).
            enabled: onAction != null,
            shape: t.shapes.mark,
            child: minimalCapLabel(
              minimalText(
                label,
                style: t.caption.medium.c(
                  onAction == null ? t.foreground : t.primaryText,
                ),
              ),
            ),
          );
    final header = MinimalSectionHeader(
      title,
      // A lone count is the header's own; a count beside an action rides
      // with it in the trailing slot.
      count: action == null ? figure : null,
      trailing: action == null
          ? null
          : figure == null
          ? action
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                minimalCapLabel(
                  minimalText(
                    figure,
                    style: t.mono.medium.c(t.mutedForeground),
                  ),
                ),
                const SizedBox.square(dimension: MinimalSpacing.s12),
                action,
              ],
            ),
      padding:
          so.paddingIn(context) ??
          EdgeInsets.fromLTRB(
            side.left,
            MinimalSectionHeader.inset.top,
            side.right,
            MinimalSectionHeader.inset.bottom,
          ),
      style: style,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [header, child],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title))
      ..add(DiagnosticsProperty<Widget>('count', count, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>(
          'actionLabel',
          actionLabel,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onAction', onAction))
      ..add(FlagProperty('gutter', value: gutter, ifTrue: 'gutter'))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
