import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/content.dart';
import '../../parts/paint.dart';
import '../../parts/spring.dart';
import '../../parts/fit_words.dart';
import '../../parts/frame_scope.dart';
import '../../theme.dart';
import '../../parts/underline.dart';

/// The layout of a page: a [topBar], the navigation and the [body].
///
/// Give both kinds of navigation: [navigationBar] is shown below a window width
/// of [CivicLayout.expanded], [sideNavigation] from there. Leave both out for a
/// form with one question on a page.
///
/// The [body] stays above the keyboard, and the navigation at the bottom hides
/// while the keyboard is open.
///
/// ```dart
/// CivicScaffold(
///   topBar: const CivicTopBar(title: Text('Brindlemere parking permits')),
///   skipLinkLabel: 'Skip to main content',
///   body: CivicPageBody(title: Text('Your applications'), children: rows),
/// )
/// ```
class CivicScaffold extends StatefulWidget {
  /// A page with [body].
  const CivicScaffold({
    super.key,
    required this.body,
    this.topBar,
    this.navigationBar,
    this.sideNavigation,
    this.skipLinkLabel,
    this.pageWidth,
  });

  /// The page's content.
  final Widget body;

  /// The bar at the top, usually a [CivicTopBar].
  final Widget? topBar;

  /// The navigation below a window width of [CivicLayout.expanded]: a
  /// [CivicNavigationBar]. It is at the bottom on a phone and at the side from
  /// [CivicLayout.medium].
  final Widget? navigationBar;

  /// The navigation from a window width of [CivicLayout.expanded]: a
  /// [CivicSideNavigation].
  final Widget? sideNavigation;

  /// The label of a link that jumps over the navigation to the content, for the
  /// keyboard and screen readers. It shows only with the focus; null leaves it
  /// out.
  final String? skipLinkLabel;

  /// The width of the content in a wide window, for the bar and the page;
  /// [CivicLayout.pageWidth], 960, when null.
  final double? pageWidth;

  @override
  State<CivicScaffold> createState() => _CivicScaffoldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('skipLinkLabel', skipLinkLabel, defaultValue: null))
      ..add(DoubleProperty('pageWidth', pageWidth, defaultValue: null));
  }
}

class _CivicScaffoldState extends State<CivicScaffold> {
  final FocusNode _main = FocusNode(
    debugLabel: 'CivicScaffold main',
    skipTraversal: true,
  );

  @override
  void dispose() {
    _main.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final width = MediaQuery.sizeOf(context).width;
    final wide = !CivicLayout.isApp(width);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final places = widget.navigationBar;
    final rail = !wide && width >= CivicLayout.medium && places != null
        ? CivicRailScope(child: places)
        : null;
    final side =
        (wide ? widget.sideNavigation : null) ??
        (rail == null
            ? null
            : MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: rail,
              ));
    final bottom = wide || rail != null || keyboard > 0 ? null : places;
    final top = widget.topBar;
    final skip = widget.skipLinkLabel;
    Widget main = Focus(
      focusNode: _main,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        child: widget.body,
      ),
    );
    // The body's foot clears the bar, or the keyboard. The same widgets with a
    // keyboard and without one: the page keeps its state as it comes, and the
    // field its focus.
    final clear = bottom != null || keyboard > 0;
    main = Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: MediaQuery(
        data: MediaQuery.of(context)
            .removePadding(removeTop: top != null, removeBottom: clear)
            .removeViewInsets(removeBottom: clear),
        child: main,
      ),
    );
    final frame = widget.pageWidth ?? CivicFrameScope.pageWidthOf(context);
    final column = CivicFrameScope(
      // Beside its own side navigation, or inside a frame's that stands one.
      besideNavigation:
          side != null || CivicFrameScope.besideNavigationOf(context),
      barOverNavigation: side != null,
      pageWidth: frame,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The bar's band is ink in light and dark mode: the status bar over it takes light signs.
          if (top != null)
            AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle.light,
              child: CivicBarSlot(child: top),
            ),
          Expanded(
            child: side == null
                ? main
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // The places start under the bar's words, where the
                      // centred frame starts.
                      if (rail != null)
                        side
                      else
                        Padding(
                          padding: EdgeInsetsDirectional.only(
                            start: CivicLayout.navigationOffset(
                              width,
                              frame: frame,
                            ),
                          ),
                          child: side,
                        ),
                      Expanded(child: main),
                    ],
                  ),
          ),
          // Toasts stand above the places, as a Scaffold keeps a snackbar
          // above its navigation bar.
          if (bottom != null) RawToasterKeepClear(child: bottom),
        ],
      ),
    );
    return RawStatusBarScrollToTop(
      child: ColoredBox(
        color: t.scaffoldBackground,
        child: DefaultTextStyle(
          style: context.civicText.body,
          child: skip == null
              ? column
              : Stack(
                  children: [
                    // The skip link comes first in reading and focus order,
                    // and stands over the bar only while it has the focus.
                    Positioned.fill(child: column),
                    PositionedDirectional(
                      top: MediaQuery.paddingOf(context).top,
                      start: 0,
                      child: _SkipLink(
                        label: skip,
                        onPressed: () {
                          _main.requestFocus();
                        },
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _SkipLink extends StatefulWidget {
  const _SkipLink({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  State<_SkipLink> createState() => _SkipLinkState();
}

class _SkipLinkState extends State<_SkipLink> {
  final _states = WidgetStatesController();

  @override
  void dispose() {
    _states.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    // Hidden until it has the focus, but always in a screen reader's reach
    // (its node and its action stay), and never in the way of a pointer: a
    // tap where it hides goes to what it covers, the bar's title.
    return ValueListenableBuilder<Set<WidgetState>>(
      valueListenable: _states,
      builder: (context, states, child) => _PassPointer(
        passes: !states.contains(WidgetState.focused),
        child: child,
      ),
      child: FocusTraversalOrder(
        order: const NumericFocusOrder(-1),
        child: RawButton(
          onPressed: widget.onPressed,
          role: RawButtonRole.link,
          semanticLabel: widget.label,
          excludeSemantics: true,
          mouseCursor: SystemMouseCursors.click,
          statesController: _states,
          builder: (context, states, _) => CivicSpringValue(
            value: states.contains(WidgetState.focused) ? 1 : 0,
            role: CivicMotionRole.focus,
            effects: true,
            builder: (context, focus, _) => Opacity(
              opacity: focus.clamp(0.0, 1.0),
              alwaysIncludeSemantics: true,
              child: CustomPaint(
                painter: CivicSurfacePainter(
                  fill: t.focus,
                  edgeColor: t.onFocus,
                  edgeHeight: 0,
                  press: 0,
                  focus: 1,
                  focusColor: t.focus,
                  barColor: t.focusBar,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    CivicSpacing.s20,
                    CivicSpacing.s12,
                    CivicSpacing.s20,
                    CivicSpacing.s16,
                  ),
                  child: CivicUnderlined(
                    style: text.label.copyWith(
                      color: t.onFocus,
                      decoration: TextDecoration.underline,
                      decorationColor: t.onFocus,
                    ),
                    child: Text(widget.label),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lets a mouse or a finger through [child] while [passes]; a screen reader
/// still reaches it.
class _PassPointer extends SingleChildRenderObjectWidget {
  const _PassPointer({required this.passes, super.child});

  final bool passes;

  @override
  _RenderPassPointer createRenderObject(BuildContext context) =>
      _RenderPassPointer(passes);

  @override
  void updateRenderObject(BuildContext context, _RenderPassPointer object) {
    object.passes = passes;
  }
}

class _RenderPassPointer extends RenderProxyBox {
  _RenderPassPointer(this.passes);

  bool passes;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      !passes && super.hitTest(result, position: position);
}

/// The content of a page: a heading with its [children], at most [maxWidth]
/// wide. It scrolls when it is long.
///
/// On a phone or a tablet the [action] stays at the bottom of the screen; in a
/// wide window it comes after the [children].
///
/// When the question is the heading of the page, leave out [title] and set
/// `isPageHeading` on the field.
///
/// ```dart
/// CivicPageBody(
///   backLink: CivicBackLink(onPressed: () => Navigator.of(context).maybePop()),
///   caption: Text('Question 2 of 5'),
///   action: CivicButton(onPressed: apply, child: const Text('Continue')),
///   children: [question],
/// )
/// ```
class CivicPageBody extends StatelessWidget {
  /// The content [children].
  const CivicPageBody({
    super.key,
    required this.children,
    this.backLink,
    this.errorSummary,
    this.caption,
    this.title,
    this.action,
    this.maxWidth,
    this.controller,
  });

  /// The content, from top to bottom.
  final List<Widget> children;

  /// A [CivicBackLink] above everything. In an app, use the back button of the
  /// top bar instead.
  final Widget? backLink;

  /// A [CivicErrorSummary], above the heading.
  final Widget? errorSummary;

  /// A small text above the heading, such as "Question 2 of 5".
  final Widget? caption;

  /// The heading of the page.
  final Widget? title;

  /// The main button of the page.
  final Widget? action;

  /// The greatest width of the content; [CivicThemeData.measure] when null.
  final double? maxWidth;

  /// The scroll controller; null creates one.
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final width = MediaQuery.sizeOf(context).width;
    final margin = CivicLayout.marginFor(width);
    final insets = MediaQuery.paddingOf(context);
    final back = backLink;
    final problems = errorSummary;
    final head = title;
    final over = caption;
    final act = action;
    final measure = maxWidth ?? context.civicTheme.measure;
    final app = CivicLayout.isApp(width);
    final start = CivicFrameScope.besideNavigationOf(context)
        ? margin
        : CivicLayout.frameInset(
            width,
            frame: CivicFrameScope.pageWidthOf(context),
          );
    final end = CivicFrameScope.endOf(context, width);
    // A pointer's back link is a shorter target than a finger's: the room
    // its target loses goes round it, so its words stand as far from the
    // bar and the heading on a desk as on a phone.
    final room = math.max(
      0.0,
      (RawTapTargets.of(context).touch.height -
              RawTapTargets.of(context).sizeOn().height) /
          2,
    );
    final foot = act != null && app;
    // A tablet's app page stands its column on a centred measure, not down
    // the start of a stretched phone's.
    final centred = app && width >= CivicLayout.medium;
    final scroll = SingleChildScrollView(
      controller: controller,
      padding: EdgeInsetsDirectional.fromSTEB(
        start,
        back == null ? CivicSpacing.s32 : CivicSpacing.s12 + room,
        // The page ends where the frame ends, under the bar's actions.
        end,
        foot ? CivicSpacing.s32 : CivicSpacing.s64 + insets.bottom,
      ),
      child: Align(
        alignment: centred
            ? Alignment.topCenter
            : AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: measure),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (back != null) ...[
                Align(alignment: AlignmentDirectional.centerStart, child: back),
                SizedBox(height: CivicSpacing.s24 + room),
              ],
              if (problems != null) ...[
                problems,
                const SizedBox(height: CivicSpacing.s32),
              ],
              if (over != null) ...[
                civicText(over, text.caption.copyWith(color: t.textSecondary)),
                const SizedBox(height: CivicSpacing.s4),
              ],
              if (head != null) ...[
                // The heading names the page's route, as a page's title
                // names a browser's tab.
                Semantics(
                  container: true,
                  header: true,
                  namesRoute: true,
                  child: civicFitSlot(head, style: text.headingXL),
                ),
                const SizedBox(height: CivicSpacing.s24),
              ],
              ...children,
              if (act != null && !app) ...[
                const SizedBox(height: CivicSpacing.s32),
                Align(alignment: AlignmentDirectional.centerStart, child: act),
              ],
            ],
          ),
        ),
      ),
    );
    if (!foot) return scroll;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: scroll),
        // The action's foot: the card's face over a hairline, the action in
        // the page's column. A toast stands above it, as a Scaffold keeps a
        // snackbar above its persistent footer buttons.
        RawToasterKeepClear(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: t.background,
              border: Border(top: BorderSide(color: t.rule)),
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                start,
                CivicSpacing.s12,
                end,
                CivicSpacing.s12 + insets.bottom,
              ),
              child: Align(
                alignment: centred
                    ? Alignment.center
                    : AlignmentDirectional.centerStart,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: measure),
                  // On a centred measure the action starts where the
                  // column's words do.
                  child: centred
                      ? Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: act,
                        )
                      : act,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('caption', caption, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(DoubleProperty('maxWidth', maxWidth, defaultValue: null));
  }
}
