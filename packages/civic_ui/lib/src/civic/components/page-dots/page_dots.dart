import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../localizations.dart';
import '../../parts/paint.dart';
import '../../parts/spring.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';

/// A mark for each page, with the current one wider, and a text such as "2 of 5".
///
/// ```dart
/// CivicPageDots(pageCount: 5, selectedIndex: 1, onPageChanged: (page) {})
/// ```
class CivicPageDots extends StatelessWidget {
  /// Marks for [pageCount] pages.
  const CivicPageDots({
    super.key,
    required this.pageCount,
    required this.selectedIndex,
    this.onPageChanged,
    this.pageLabel,
    this.style,
  }) : assert(pageCount > 0, 'There is at least one page.');

  /// The number of pages.
  final int pageCount;

  /// The index of the current page. The first is 0.
  final int selectedIndex;

  /// Called with the index of a pressed mark; null makes the marks no buttons.
  final ValueChanged<int>? onPageChanged;

  /// The name of a mark for a screen reader, from its number and the number of pages; "Page 2 of 5" in the app's
  /// language when null.
  final String Function(int page, int count)? pageLabel;

  /// Its style, over [CivicThemeData.pageDotsStyle].
  ///
  /// Doesn't use `edge`, `iconSize` and `shadows`. Also uses `tapTargetSize`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final words = RawWidgetsLocalizations.of(context);
    final so = RawStyleOf([style, t.pageDotsStyle], const {});
    final at = selectedIndex.clamp(0, pageCount - 1);
    final change = onPageChanged;
    return Wrap(
      spacing: CivicSpacing.s8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Wrap(
          children: [
            for (var i = 0; i < pageCount; i++)
              _floor(
                live: change != null,
                minSize: civicTapTarget(context, so),
                child: RawButton(
                  // The shown page's mark stays in reach of the keys; a press
                  // on it changes nothing.
                  onPressed: change == null
                      ? null
                      : () {
                          if (i != at) change(i);
                        },
                  selected: i == at,
                  semanticSelected: i == at,
                  semanticLabel:
                      pageLabel?.call(i + 1, pageCount) ??
                      CivicLocalizations.of(context).pageOf(i + 1, pageCount),
                  excludeSemantics: true,
                  mouseCursor: change == null
                      ? SystemMouseCursors.basic
                      : SystemMouseCursors.click,
                  builder: (context, states, _) => _Mark(
                    states: states,
                    shown: i == at,
                    live: change != null,
                    fill: so.backgroundColor ?? t.textPrimary,
                    so: so,
                  ),
                ),
              ),
          ],
        ),
        ExcludeSemantics(
          child: Text(
            words.positionLabel(at + 1, pageCount),
            style: context.civicText.bodySmall
                .merge(so.textStyle)
                .copyWith(color: so.foregroundColor ?? t.textSecondary),
          ),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('pageCount', pageCount))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onPageChanged',
          onPageChanged,
        ),
      )
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

// A live mark stands in the platform's tap floor; a mark that only says
// where the reader is keeps its own width.
Widget _floor({required bool live, Size? minSize, required Widget child}) =>
    live ? RawTapTargetPadding(minSize: minSize, child: child) : child;

class _Mark extends StatelessWidget {
  const _Mark({
    required this.states,
    required this.shown,
    required this.live,
    required this.fill,
    required this.so,
  });

  final Set<WidgetState> states;
  final bool shown;
  final bool live;
  final Color fill;

  // The dots' style: a dot's size (the page shown's is three dots wide),
  // its outline and side, and the room round it.
  final RawStyleOf so;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final wash = states.contains(WidgetState.pressed)
        ? 1.0
        : states.contains(WidgetState.hovered)
        ? 0.5
        : 0.0;
    return CivicSpringValue(
      value: shown ? 1 : 0,
      role: CivicMotionRole.state,
      builder: (context, on, _) => CivicSpringValue(
        value: wash,
        role: CivicMotionRole.press,
        builder: (context, w, _) => CivicSpringValue(
          value: states.contains(WidgetState.focused) ? 1 : 0,
          role: CivicMotionRole.focus,
          effects: true,
          builder: (context, focus, _) {
            // At rest a mark stands in the secondary text colour, 3:1 or
            // more on either ground (the rule's grey read 2:1 in light mode, 1.6:1
            // in dark mode); a pointer over it darkens it toward the shown one.
            final rest = Color.lerp(t.textSecondary, fill, w * 0.6)!;
            final mark = Color.lerp(
              Color.lerp(rest, fill, on)!,
              t.onFocus,
              focus,
            )!;
            final dot = civicAskedSize(so, const Size.square(8));
            final outline = civicGivenOutline(t, so);
            return SizedBox(
              // At least 24 wide when it is a button.
              width: dot.width * (1 + 2 * on) + (live ? 16 : 8),
              height: live
                  ? math.max(CivicMetrics.controlHeight, dot.height + 16)
                  : dot.height + 8,
              child: Center(
                child: CustomPaint(
                  painter: CivicSurfacePainter(
                    fill: t.focus.withValues(alpha: 0),
                    edgeColor: t.onFocus,
                    edgeHeight: 0,
                    press: 0,
                    focus: focus,
                    focusColor: t.focus,
                    barColor: t.focusBar,
                    outset: CivicMetrics.edge,
                  ),
                  // Room round the mark for the focus plate; a mark that
                  // only says where the reader is takes no focus.
                  child: Padding(
                    padding:
                        so.padding(Directionality.of(context)) ??
                        EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: live ? 8 : 4,
                        ),
                    child: SizedBox(
                      width: dot.width * (1 + 2 * on),
                      height: dot.height,
                      child: DecoratedBox(
                        decoration: outline == null
                            ? BoxDecoration(color: mark)
                            : ShapeDecoration(color: mark, shape: outline),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
