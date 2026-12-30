import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../helpers/page_measure.dart';
import '../internal/material_text.dart';
import '../theme.dart';
import 'shell_frame.dart';
import 'states.dart';
import 'top_bar.dart';
import 'route_chrome.dart';

/// A page: a [topBar], a [body] that scrolls, and a [footer] or something
/// [floating]. It keeps clear of the notch, the keyboard and the app's
/// navigation.
///
/// On a wide window, give it a [maxWidth] such as [MinimalLayout.contentWidth].
///
/// ```dart
/// MinimalScaffold(topBar: MinimalAppBar(title: 'Today', subtitle: 'Fri 28 Aug'), padding: EdgeInsets.zero, body: Column(children: rows))
/// ```
class MinimalScaffold extends StatelessWidget {
  /// A page with [body].
  const MinimalScaffold({
    super.key,
    required this.body,
    this.topBar,
    this.footer,
    this.floating,
    this.scroll = true,
    this.padding,
    this.fullBleed = false,
    this.maxWidth,
  }) : assert(
         footer == null || floating == null,
         'footer and floating both claim the bottom edge — pick one',
       );

  /// What it holds.
  final Widget body;

  /// The most the width of its content can be, with the padding; the content
  /// then stands in the middle. Null uses the whole width.
  final double? maxWidth;

  /// The bar at the top, usually a [MinimalAppBar]. When null, a first page has
  /// none and any other page gets one with only its back or close button.
  final Widget? topBar;

  /// Something at the bottom, such as a [MinimalActionBar]: at the edge of a
  /// phone, below the content on a wider window. Not together with [floating].
  final Widget? footer;

  /// Something over the content in the bottom corner, such as a button. The
  /// content can scroll past it.
  final Widget? floating;

  /// Whether [body] scrolls. Set it to false for one that scrolls by itself.
  final bool scroll;

  /// The padding of a [body] that scrolls; [MinimalInsets.screen] when null, or
  /// a sheet's own. Pass `EdgeInsets.zero` for a list from edge to edge.
  final EdgeInsetsGeometry? padding;

  /// Whether [body] reaches behind the status bar and the [topBar], as for a
  /// picture.
  final bool fullBleed;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final mq = MediaQuery.of(context);
    final register = MinimalRouteChrome.of(context);
    final footer = this.footer;
    final bar =
        topBar ??
        (register == MinimalRouteChrome.root ? null : const MinimalAppBar());

    // The shell paints the nav bar itself over a nav root's foot and asks
    // the root to reserve its height through MinimalShellInsets: a footer
    // docks above it, a floating control floats above it. The allowance is
    // measured from the display edge, so it spans the device inset.
    final shellAllowance = MinimalShellInsets.of(context);
    final foot = math.max(mq.padding.bottom, shellAllowance);

    final inSheet = register == MinimalRouteChrome.sheet;
    final scrolled =
        scroll && !(body is MinimalLoadingState || body is MinimalErrorState);
    // From the compact width up the footer follows the content (see the
    // class doc): a column that shrinks to the body and then the footer,
    // the body's scroll view taking no more than the pane leaves it.
    final follows =
        footer != null &&
        !inSheet &&
        !fullBleed &&
        scrolled &&
        !MinimalLayout.isCompact(context);
    // Kept clear of toasts (ui_core's RawToasterKeepClear), so a toast
    // shown over the page never covers its act.
    final Widget? footerBar;
    if (footer == null) {
      footerBar = null;
    } else if (inSheet) {
      // The card's own footer: the hairline inset to the card's padding,
      // exactly as a [MinimalBottomSheet] draws it.
      footerBar = RawToasterKeepClear(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            MinimalChromeMetrics.sheetPad,
            0,
            MinimalChromeMetrics.sheetPad,
            MinimalSpacing.s12,
          ),
          child: Container(
            padding: const EdgeInsets.only(top: MinimalSpacing.s12),
            decoration: BoxDecoration(border: Border(top: t.rule)),
            child: footer,
          ),
        ),
      );
    } else if (follows) {
      // Under the body, its hairline the column's width as the sheet's is
      // the card's: the page's ground under it, nothing docked.
      footerBar = RawToasterKeepClear(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            MinimalChromeMetrics.gutter,
            0,
            MinimalChromeMetrics.gutter,
            MinimalSpacing.s12 +
                math.max(
                  (mq.viewPadding.bottom - mq.viewInsets.bottom).clamp(
                    0.0,
                    double.infinity,
                  ),
                  shellAllowance,
                ),
          ),
          child: MinimalPageMeasure.hold(
            Container(
              padding: const EdgeInsets.only(top: MinimalSpacing.s12),
              decoration: BoxDecoration(border: Border(top: t.rule)),
              child: footer,
            ),
            maxWidth: maxWidth,
            inset: 2 * MinimalChromeMetrics.gutter,
          ),
        ),
      );
    } else {
      footerBar = RawToasterKeepClear(
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            MinimalChromeMetrics.gutter,
            MinimalSpacing.s12,
            MinimalChromeMetrics.gutter,
            MinimalSpacing.s12,
          ),
          decoration: BoxDecoration(
            color: t.background,
            border: Border(top: t.rule),
          ),
          child: Padding(
            // The true device inset, less whatever an open keyboard already
            // covers; on a nav root, the shell's bar under it.
            padding: EdgeInsets.only(
              bottom: math.max(
                (mq.viewPadding.bottom - mq.viewInsets.bottom).clamp(
                  0.0,
                  double.infinity,
                ),
                shellAllowance,
              ),
            ),
            child: MinimalPageMeasure.hold(
              footer,
              maxWidth: maxWidth,
              inset: 2 * MinimalChromeMetrics.gutter,
            ),
          ),
        ),
      );
    }

    if (inSheet && !fullBleed) {
      return _SheetScreen(
        bar: bar,
        scroll: scroll,
        padding: (padding ?? _sheetPadding).resolve(Directionality.of(context)),
        footer: footerBar,
        body: body,
      );
    }

    // Ambient inset reaches the body only when no footer consumes it. The
    // shell's allowance and a floating control's are measured from the
    // display edge and already span the device inset, so they REPLACE the
    // ambient inset rather than stacking on it.
    // A footer consumes both: it stands over the shell's bar itself.
    final bodyInset = footer == null ? mq.padding.bottom : 0.0;
    final floatAllowance = floating != null
        ? foot + MinimalChromeMetrics.floatingAllowance
        : footer != null
        ? 0.0
        : shellAllowance;
    final bottomReserve = math.max(bodyInset, floatAllowance);

    final barHeight = bar == null ? 0.0 : MinimalChromeMetrics.barHeight;
    final basePad = (padding ?? MinimalInsets.screen).resolve(
      Directionality.of(context),
    );
    final measured = MinimalPageMeasure.hold(
      body,
      maxWidth: maxWidth,
      inset: scrolled ? basePad.horizontal : 0,
    );
    final pageBody = fullBleed
        ? MediaQuery(
            data: mq.copyWith(
              padding: mq.padding.copyWith(top: mq.padding.top + barHeight),
            ),
            child: measured,
          )
        : measured;
    // A loading or error state that IS the page has nothing to scroll: it
    // takes the height under the bar, so it stands in the middle of the
    // glass rather than at the top of an unbounded scroll view.
    final Widget content;
    if (scrolled) {
      content = MediaQuery.removePadding(
        context: context,
        removeBottom: true,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: basePad.copyWith(bottom: basePad.bottom + bottomReserve),
          child: pageBody,
        ),
      );
    } else {
      content = Padding(
        // Whatever the reserve is not already published below as the
        // allowance an inner scrollable consumes itself.
        padding: EdgeInsets.only(bottom: bottomReserve - floatAllowance),
        child: MediaQuery(
          data: mq.copyWith(
            padding: mq.padding.copyWith(bottom: floatAllowance),
          ),
          child: pageBody,
        ),
      );
    }

    // The page under its bar is one keyline region: what stands on it
    // starts on the gutter and ends on it (ui_core's keyline check).
    final region = content;

    final Widget frame;
    if (fullBleed) {
      frame = Stack(
        children: [
          Positioned.fill(child: region),
          if (bar != null)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: ColoredBox(
                color: t.background,
                child: Padding(
                  padding: EdgeInsets.only(top: mq.padding.top),
                  child: bar,
                ),
              ),
            ),
        ],
      );
    } else {
      frame = SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?bar,
            // Following, the body takes what it needs up to what the pane
            // leaves the footer under it.
            if (follows) ...[
              Flexible(child: region),
              ?footerBar,
            ] else
              Expanded(child: region),
          ],
        ),
      );
    }

    final page = _PageFrame(
      color: t.background,
      child: DefaultTextStyle(
        style: minimalMaterialBody(t),
        child: Stack(
          children: [
            Positioned.fill(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: frame),
                  if (!follows) ?footerBar,
                ],
              ),
            ),
            if (floating != null)
              PositionedDirectional(
                end: MinimalChromeMetrics.gutter,
                bottom: foot + MinimalChromeMetrics.floatingGap,
                child: floating!,
              ),
          ],
        ),
      ),
    );
    final measure = maxWidth;
    return measure == null
        ? page
        : MinimalPageMeasure(maxWidth: measure, child: page);
  }

  static const EdgeInsets _sheetPadding = EdgeInsets.fromLTRB(
    MinimalChromeMetrics.sheetPad,
    MinimalSpacing.s4,
    MinimalChromeMetrics.sheetPad,
    MinimalChromeMetrics.sheetPad,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('scroll', value: scroll, ifFalse: 'scroll: false'))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('fullBleed', value: fullBleed, ifTrue: 'fullBleed'))
      ..add(DoubleProperty('maxWidth', maxWidth, defaultValue: null));
  }
}

/// The page above its background: it stays clear of the keyboard, and a tap on
/// the status bar scrolls it to the top.
class _PageFrame extends StatelessWidget {
  const _PageFrame({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => ScrollNotificationObserver(
    child: ColoredBox(
      color: color,
      child: RawStatusBarScrollToTop(
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: MediaQuery.removeViewInsets(
            context: context,
            removeBottom: true,
            child: child,
          ),
        ),
      ),
    ),
  );
}

/// A page in a sheet, as tall as its content.
class _SheetScreen extends StatelessWidget {
  const _SheetScreen({
    required this.bar,
    required this.scroll,
    required this.padding,
    required this.footer,
    required this.body,
  });

  final Widget? bar;
  final bool scroll;
  final EdgeInsets padding;
  final Widget? footer;
  final Widget body;

  @override
  Widget build(BuildContext context) => DefaultTextStyle(
    style: minimalMaterialBody(context.minimalTheme),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (bar != null) ...[
          const SizedBox.square(dimension: MinimalSpacing.s4),
          bar!,
        ],
        Flexible(
          child: scroll
              ? SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: padding,
                  child: body,
                )
              : Padding(padding: padding, child: body),
        ),
        ?footer,
      ],
    ),
  );
}
