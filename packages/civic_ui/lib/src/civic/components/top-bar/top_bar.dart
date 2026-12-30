import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../parts/content.dart';
import '../../parts/frame_scope.dart';
import '../../parts/glyph_slot.dart';
import '../../parts/paint.dart';
import '../../parts/spring.dart';
import '../../parts/style_slots.dart';
import '../../parts/underline.dart';
import '../../theme.dart';
import '../button-group/button_group.dart' show CivicButtonGroup;
import '../button/button.dart' show CivicButton;
import '../icon-button/icon_button.dart';
import '../split-button/split_button.dart' show CivicSplitButton;
import '../tooltip/tooltip.dart' show CivicTooltip;

// Whether [key] is drawn out to its own edge, as a key with words is: at the
// bar's end it stands on the page's margin. A sign alone, and words without a
// ground, keep clear room round themselves, which stands in the margin.
bool _reachesItsEdge(Widget key) => switch (key) {
  CivicButton() || CivicButtonGroup() || CivicSplitButton() => true,
  CivicTooltip(:final child) => _reachesItsEdge(child),
  _ => false,
};

/// The bar at the top of a page, with the name of the service.
///
/// In an app, show the name of the page instead, with a back button from
/// [autoLeading] as its [leading].
///
/// ```dart
/// CivicTopBar(
///   title: Text('Brindlemere parking permits'),
///   onTitlePressed: () => router.go('/'),
///   actions: [CivicIconButton(icon: Icon(LucideIcons.user), semanticLabel: 'Your account', onPressed: openAccount)],
/// )
/// ```
class CivicTopBar extends StatelessWidget {
  /// A bar with [title].
  const CivicTopBar({
    super.key,
    required this.title,
    this.emblem,
    this.leading,
    this.actions = const [],
    this.onTitlePressed,
    this.style,
  });

  /// The name of the service or the page.
  final Widget title;

  /// A logo before the title.
  final Widget? emblem;

  /// Shown before the title, such as the back button from [autoLeading] or a
  /// menu button.
  final Widget? leading;

  /// Buttons at the end.
  final List<Widget> actions;

  /// Called when the title is pressed, such as to go to the first page; null
  /// makes it no link.
  final VoidCallback? onTitlePressed;

  /// The least height, without the line under it and the device's safe area.
  static const double height = CivicChromeMetrics.topBar;

  /// Its style, over [CivicThemeData.topBarStyle].
  ///
  /// Doesn't use `padding`, `shape`, `borderRadius`, `corners` and `shadows`.
  final CivicStyle? style;

  /// The height of the line under the bar.
  static const double ruleHeight = CivicChromeMetrics.topBarRule;

  /// The background of the bar in the theme [t].
  static Color bandOf(CivicThemeData t) {
    final hsl = HSLColor.fromColor(t.isDark ? t.actionEdge : t.action);
    return hsl
        .withLightness(t.isDark ? 0.08 : 0.15)
        .withSaturation((hsl.saturation * 0.85).clamp(0, 1))
        .toColor();
  }

  /// The colour of the text on the bar in the theme [t].
  static Color onBandOf(CivicThemeData t) =>
      t.isDark ? t.textPrimary : t.background;

  /// A back button on a pushed page, a close button on a [CivicSheetPage], and
  /// null on the first page of an app. For [leading].
  ///
  /// ```dart
  /// CivicTopBar(title: Text('Your permit'), leading: CivicTopBar.autoLeading(context))
  /// ```
  static Widget? autoLeading(BuildContext context, {Key? key}) {
    final words = RawWidgetsLocalizations.of(context);
    void leave() => Navigator.maybePop(context);
    return switch (RawRoutePresentation.of(context)) {
      RawRoutePresentation.root => null,
      RawRoutePresentation.pushed => backButton(
        context,
        key: key,
        onPressed: leave,
      ),
      RawRoutePresentation.sheet => CivicIconButton(
        key: key,
        icon: const CivicGlyph(RawGlyph.close),
        semanticLabel: words.closeButtonLabel,
        tooltip: words.closeButtonLabel,
        onPressed: leave,
      ),
    };
  }

  /// A back button that calls [onPressed], for a page whose way back isn't the
  /// navigator's, such as a step of a form. For [leading].
  ///
  /// ```dart
  /// CivicTopBar(
  ///   title: Text('Apply for a permit'),
  ///   leading: CivicTopBar.backButton(context, onPressed: goBack),
  /// )
  /// ```
  static Widget backButton(
    BuildContext context, {
    required VoidCallback onPressed,
    Key? key,
  }) => CivicIconButton(
    key: key,
    // The back role points back as read: it turns right to left.
    icon: const CivicGlyph(RawGlyph.back),
    semanticLabel: RawWidgetsLocalizations.of(context).backButtonTooltip,
    tooltip: RawWidgetsLocalizations.of(context).backButtonTooltip,
    onPressed: onPressed,
  );

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf([style, t.topBarStyle], const {});
    final band = so.backgroundColor ?? bandOf(t);
    final onBand = so.foregroundColor ?? onBandOf(t);
    final heading = text.headingS.merge(so.textStyle);
    final top = MediaQuery.paddingOf(context).top;
    final inset = civicHeaderInset(context, heading);
    final mark = emblem;
    final lead = leading;
    final name = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: CivicSpacing.s12,
      children: [
        if (mark != null)
          IconTheme.merge(
            data: IconThemeData(color: onBand, size: so.iconSize ?? 28),
            child: mark,
          ),
        Flexible(child: civicText(title, heading.copyWith(color: onBand))),
      ],
    );
    final press = onTitlePressed;
    final titleWidget = press == null
        ? Semantics(header: false, child: name)
        : RawButton(
            onPressed: press,
            role: RawButtonRole.link,
            mouseCursor: SystemMouseCursors.click,
            builder: (context, states, _) => CivicSpringValue(
              value: states.contains(WidgetState.focused) ? 1 : 0,
              role: CivicMotionRole.focus,
              effects: true,
              builder: (context, focus, _) => CustomPaint(
                painter: CivicSurfacePainter(
                  fill: t.focus.withValues(alpha: 0),
                  edgeColor: t.onFocus,
                  edgeHeight: 0,
                  press: 0,
                  focus: focus,
                  focusColor: t.focus,
                  barColor: t.focusBar,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: CivicSpacing.s8,
                  ),
                  child: IconTheme.merge(
                    data: IconThemeData(
                      color: Color.lerp(onBand, t.onFocus, focus),
                    ),
                    child: DefaultTextStyle.merge(
                      style: TextStyle(
                        color: Color.lerp(onBand, t.onFocus, focus),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: CivicSpacing.s12,
                        children: [
                          if (mark != null)
                            IconTheme.merge(
                              data: IconThemeData(size: so.iconSize ?? 28),
                              child: mark,
                            ),
                          Flexible(
                            // A pointer over the way home, or a press on
                            // it, underlines it, as a link answers.
                            child: CivicUnderlined(
                              style: heading.copyWith(
                                color: Color.lerp(onBand, t.onFocus, focus),
                                decoration:
                                    states.contains(WidgetState.hovered) ||
                                        states.contains(WidgetState.pressed)
                                    ? TextDecoration.underline
                                    : TextDecoration.none,
                                decorationThickness: 3,
                                decorationColor: Color.lerp(
                                  onBand,
                                  t.onFocus,
                                  focus,
                                ),
                              ),
                              child: title,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
    // The bar's words start in line with the side navigation's places, or
    // with the centred page frame's start when there is none. As a
    // scaffold's top band the bar spans the window; anywhere else (in the
    // page, a pane, a sheet or a gallery's section narrower than the window)
    // it stands alone and centres that frame on its own width.
    final window = MediaQuery.sizeOf(context).width;
    final margin = CivicFrameScope.startOf(context, window);
    final endMargin = CivicFrameScope.endOf(context, window);
    final framed = CivicBarSlot.of(context);
    // From a desktop's width the way back (the leading control) hangs in the
    // gutter before the words, at most the gutter wide (the least of them
    // holds the 40 touch floor): the words keep the page's column line as a
    // page is pushed and popped. In an app's window, and in a bar standing
    // alone, it stands before them.
    final hang =
        lead != null &&
        framed &&
        !CivicLayout.isApp(window) &&
        margin >= CivicSpacing.s40;
    EdgeInsetsDirectional insets(double width) {
      final own = CivicLayout.frameInset(
        math.min(width, window),
        frame: CivicFrameScope.pageWidthOf(context),
      );
      final start = framed ? margin : own;
      final end = framed ? endMargin : own;
      return EdgeInsetsDirectional.only(
        top: top,
        // A hung control's gutter is the row's start.
        start: lead == null
            ? start
            : hang
            ? 0
            : start - CivicSpacing.s12,
        end: actions.isEmpty || _reachesItsEdge(actions.last)
            ? end
            : end - CivicSpacing.s12,
      );
    }

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: ColoredBox(
        color: band,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _WidthPadding(
              window: window,
              insets: insets,
              child: ConstrainedBox(
                constraints: civicAsksSize(so)
                    ? civicAskedBox(so, own: const Size(0, height))
                    : const BoxConstraints(minHeight: height),
                child: IconTheme.merge(
                  data: IconThemeData(color: onBand),
                  child: Row(
                    children: [
                      if (lead != null)
                        if (hang)
                          // The gutter, the control at its end: at most
                          // the gutter wide.
                          SizedBox(
                            width: margin,
                            child: Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: lead,
                            ),
                          )
                        else ...[
                          lead,
                          const SizedBox(width: CivicSpacing.s8),
                        ],
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: press == null
                                  ? inset
                                  : inset - CivicSpacing.s8,
                            ),
                            child: titleWidget,
                          ),
                        ),
                      ),
                      for (final action in actions) ...[
                        const SizedBox(width: CivicSpacing.s8),
                        action,
                      ],
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(
              // The style's side draws the rule (its width and colour).
              height: so.side?.width ?? ruleHeight,
              // In dark mode the action colour is a light one: the rule takes
              // its deeper edge, so it frames the band and doesn't outshine
              // the page.
              child: ColoredBox(
                color:
                    so.side?.color ??
                    so.sideColor ??
                    (t.isDark ? t.actionEdge : t.action),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(IntProperty('actions', actions.length))
      ..add(
        ObjectFlagProperty<VoidCallback>.has('onTitlePressed', onTitlePressed),
      )
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

/// Gives [child] a padding that depends on its width.
class _WidthPadding extends SingleChildRenderObjectWidget {
  const _WidthPadding({
    required this.window,
    required this.insets,
    required super.child,
  });

  final double window;
  final EdgeInsetsDirectional Function(double width) insets;

  @override
  _RenderWidthPadding createRenderObject(BuildContext context) =>
      _RenderWidthPadding(window, insets, Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderWidthPadding renderObject,
  ) => renderObject
    ..window = window
    ..insets = insets
    ..textDirection = Directionality.of(context);
}

class _RenderWidthPadding extends RenderShiftedBox {
  _RenderWidthPadding(this._window, this._insets, this._textDirection)
    : super(null);

  double _window;
  set window(double value) {
    if (value == _window) return;
    _window = value;
    markNeedsLayout();
  }

  EdgeInsetsDirectional Function(double width) _insets;
  set insets(EdgeInsetsDirectional Function(double width) value) {
    _insets = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  EdgeInsets _at(double width) =>
      _insets(width.isFinite ? width : _window).resolve(_textDirection);

  @override
  double computeMinIntrinsicWidth(double height) {
    final p = _at(_window);
    return p.horizontal +
        (child?.getMinIntrinsicWidth(math.max(0, height - p.vertical)) ?? 0);
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    final p = _at(_window);
    return p.horizontal +
        (child?.getMaxIntrinsicWidth(math.max(0, height - p.vertical)) ?? 0);
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    final p = _at(width);
    return p.vertical +
        (child?.getMinIntrinsicHeight(math.max(0, width - p.horizontal)) ?? 0);
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final p = _at(width);
    return p.vertical +
        (child?.getMaxIntrinsicHeight(math.max(0, width - p.horizontal)) ?? 0);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final p = _at(constraints.maxWidth);
    final inner = child?.getDryLayout(constraints.deflate(p)) ?? Size.zero;
    return constraints.constrain(
      Size(inner.width + p.horizontal, inner.height + p.vertical),
    );
  }

  @override
  void performLayout() {
    final p = _at(constraints.maxWidth);
    final c = child;
    if (c == null) {
      size = constraints.constrain(Size(p.horizontal, p.vertical));
      return;
    }
    c.layout(constraints.deflate(p), parentUsesSize: true);
    (c.parentData! as BoxParentData).offset = Offset(p.left, p.top);
    size = constraints.constrain(
      Size(c.size.width + p.horizontal, c.size.height + p.vertical),
    );
  }
}
