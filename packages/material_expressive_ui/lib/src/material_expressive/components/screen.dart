/// The scaffold of a page.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../internal/tokens/behavior.g.dart';
import '../motion.dart';
import '../spacing.dart';
import '../theme.dart';
import 'app_bar.dart';
import '../parts/part_style.dart';
import '../component_themes.dart';

/// Whether scrolling closes the on-screen keyboard, which it does on iOS and
/// macOS.
ScrollViewKeyboardDismissBehavior _keyboardDismiss(BuildContext context) =>
    switch (RawPlatformScope.of(context)) {
      TargetPlatform.iOS ||
      TargetPlatform.macOS => ScrollViewKeyboardDismissBehavior.onDrag,
      _ => ScrollViewKeyboardDismissBehavior.manual,
    };

/// A page: the bar at its top, its content, which scrolls by itself, and what
/// is at its bottom.
///
/// Without a [topBar] it gets a small one with [title] and a back button. Give
/// it a [footer] or a [floating] button, but not both. On a phone the page ends
/// above the keyboard while it is open.
///
/// ```dart
/// ExpressiveScaffold(title: Text('Trips'), body: Column(children: sections))
/// ```
class ExpressiveScaffold extends StatefulWidget {
  /// A page with [body].
  const ExpressiveScaffold({
    required this.body,
    this.title,
    this.topBar,
    this.bottomNav,
    this.footer,
    this.floating,
    this.scroll = true,
    this.padding,
    this.fullBleed = false,
    this.style,
    super.key,
  }) : assert(
         footer == null || floating == null,
         'footer and floating both claim the bottom edge — pick one',
       );

  /// The page's content.
  final Widget body;

  /// The title of the bar that the page gets without a [topBar].
  final Widget? title;

  /// The bar at the top, usually an [ExpressiveAppBar]. When null, the page
  /// gets one by itself; use [ExpressiveAppBar.none] for no bar.
  final Widget? topBar;

  /// A bar at the bottom, on a page outside an `ExpressiveAppShell`, which has
  /// its own.
  final Widget? bottomNav;

  /// Something that stays at the bottom, such as buttons. From 600 wide it is
  /// only as wide as its content.
  final Widget? footer;

  /// Something over the content in the bottom corner, such as an
  /// `ExpressiveFloatingActionButton`. The content can scroll past it.
  final Widget? floating;

  /// Whether [body] scrolls. Set it to false for one that scrolls by itself.
  final bool scroll;

  /// The space around the content when it scrolls; [defaultPadding] when null.
  final EdgeInsetsGeometry? padding;

  /// Whether [body] begins behind the status bar and the bar, as for a picture.
  /// The bar gets its background when the page scrolls.
  final bool fullBleed;

  /// Its style. The theme has none for it.
  ///
  /// Uses only `backgroundColor` and `padding`.
  final ExpressiveComponentThemeData? style;

  /// The usual space around the content.
  static const EdgeInsets defaultPadding = EdgeInsets.symmetric(
    horizontal: ExpressiveChromeMetrics.margin,
    vertical: ExpressiveSpacing.s8,
  );

  @override
  State<ExpressiveScaffold> createState() => _ExpressiveScreenState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('scroll', scroll, defaultValue: true))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry?>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('fullBleed', value: fullBleed, ifTrue: 'fullBleed'))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _ExpressiveScreenState extends State<ExpressiveScaffold>
    with SingleTickerProviderStateMixin {
  final ScrollController _scroll = ScrollController();
  late final AnimationController _snap = AnimationController.unbounded(
    vsync: this,
  )..addListener(_snapTick);

  /// Keeps the page when something at its bottom comes or goes.
  final GlobalKey _page = GlobalKey(debugLabel: 'ExpressiveScaffold page');

  /// How far the page has scrolled.
  double _contentOffset = 0;

  /// Whether the bar is moving to its place.
  bool _settling = false;

  @override
  void dispose() {
    _snap.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _snapTick() {
    if (_scroll.hasClients) _scroll.position.jumpTo(_snap.value);
  }

  /// The bar of this page.
  Widget? _resolveBar(BuildContext context) {
    final authored = widget.topBar;
    if (authored != null) {
      return identical(authored, ExpressiveAppBar.none) ? null : authored;
    }
    final title = widget.title;
    return switch (RawRoutePresentation.of(context)) {
      RawRoutePresentation.root =>
        title == null
            ? null
            : ExpressiveAppBar(title: title, large: true, collapsing: true),
      RawRoutePresentation.pushed => ExpressiveAppBar(title: title),
      RawRoutePresentation.sheet => ExpressiveAppBar(title: title),
    };
  }

  /// Opens or closes a bar that has stopped in between.
  void _settle(double range) {
    if (!_scroll.hasClients || range <= 0) return;
    final pixels = _scroll.position.pixels;
    final fraction = pixels / range;
    if (fraction < _settleThreshold || fraction >= 1) return;
    final target = fraction < 0.5 ? 0.0 : range;
    _settling = true;
    _snap.value = pixels;
    _snap
        .animateWith(
          rawSpringSimulation(
            ExpressiveMotion.of(context)
                .spring(ExpressiveAppBarBehavior.topSnapMotion),
            from: pixels,
            to: target,
          ),
        )
        .whenCompleteOrCancel(() => _settling = false);
  }

  bool _onScroll(ScrollNotification n, {required double? range}) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    // A fling ends while the page is laid out when its content gets short in the
    // middle of it: no build may be asked for then, so it is heard after the
    // frame.
    final scheduler = SchedulerBinding.instance;
    if (scheduler.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      scheduler.addPostFrameCallback((_) {
        if (mounted) _onScroll(n, range: range);
      });
      return false;
    }
    if (n is ScrollStartNotification && n.dragDetails != null) {
      _snap.stop();
      _settling = false;
    }
    if (range != null) {
      if (n is ScrollEndNotification && !_settling) _settle(range);
      return false;
    }
    final offset = -math.max(0.0, n.metrics.pixels - n.metrics.minScrollExtent);
    if (offset != _contentOffset) setState(() => _contentOffset = offset);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    // The page stands over a phone's keyboard, and what is in it hears of none.
    final media = MediaQuery.of(context).removeViewInsets(removeBottom: true);
    final bar = _resolveBar(context);
    final sheet = ExpressiveAppBar.inSheet(context);
    final shellAllowance = RawShellInsets.of(context);
    assert(
      shellAllowance == 0 ||
          (widget.footer == null &&
              widget.bottomNav == null &&
              widget.floating == null),
      'a branch root never owns the bottom edge — the shell\'s bar stands '
      'there; move the footer/bottomNav/floating chrome to a pushed, sheet '
      'or shell-free page',
    );

    final docked = widget.footer != null || widget.bottomNav != null;
    final bodyInset = docked ? 0.0 : media.padding.bottom;
    final floatAllowance = widget.floating != null
        ? ExpressiveChromeMetrics.fabClearance + ExpressiveChromeMetrics.margin
        : 0.0;
    final bottomReserve = math.max(bodyInset + floatAllowance, shellAllowance);
    // Its padding, else a style's, else the screen's 16dp by 8dp.
    final padding =
        (widget.padding ??
                ExpressivePartStyle(
                  const ExpressiveComponentThemeData(),
                  widget.style,
                ).padding ??
                ExpressiveScaffold.defaultPadding)
            .resolve(Directionality.of(context));
    final scrollPadding = padding.copyWith(
      bottom: padding.bottom + bottomReserve,
    );

    final collapsing =
        widget.scroll &&
        !widget.fullBleed &&
        bar is ExpressiveAppBar &&
        bar.isFlexible &&
        bar.collapsing;

    Widget content;
    if (collapsing) {
      final range = bar.collapseRangeOf(context);
      final header = _BarHeader(
        bar: bar,
        topInset: ExpressiveAppBar.topInsetOf(context),
        collapsed: bar.collapsedHeightOf(context),
        range: range,
      );
      content = NotificationListener<ScrollNotification>(
        onNotification: (n) => _onScroll(n, range: range),
        child: MediaQuery(
          data: media.removePadding(removeTop: true, removeBottom: true),
          child: CustomScrollView(
            primary: true,
            keyboardDismissBehavior: _keyboardDismiss(context),
            slivers: <Widget>[
              SliverPersistentHeader(pinned: true, delegate: header),
              SliverPadding(
                padding: scrollPadding.copyWith(left: 0, right: 0),
                sliver: SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: scrollPadding.left,
                      right: scrollPadding.right,
                    ),
                    child: widget.body,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      // A full-bleed body owns the top edge and reads what stands there as
      // its top padding: the bar's full height when one rides over it, else
      // the status bar. Any other body starts below the bar (or the status
      // bar's padding) and reads none.
      final barHeight =
          ExpressiveAppBar.topInsetOf(context) +
          (bar is ExpressiveAppBar
              ? bar.collapsedHeightOf(context) + bar.collapseRangeOf(context)
              : 0.0);
      final bodyTop = !widget.fullBleed
          ? 0.0
          : bar != null
          ? barHeight
          : media.padding.top;
      final bodyMedia = media.removePadding(
        removeTop: true,
        removeBottom: true,
      );
      Widget body;
      if (widget.scroll) {
        body = MediaQuery(
          data: bodyMedia.copyWith(
            padding: bodyMedia.padding.copyWith(top: bodyTop),
          ),
          child: SingleChildScrollView(
            primary: true,
            keyboardDismissBehavior: _keyboardDismiss(context),
            padding: scrollPadding,
            child: widget.body,
          ),
        );
      } else {
        // The body reserves the bottom itself (its own scrollable reads the
        // reserve as bottom padding).
        body = MediaQuery(
          data: bodyMedia.copyWith(
            padding: bodyMedia.padding.copyWith(
              top: bodyTop,
              bottom: bottomReserve,
            ),
          ),
          child: widget.body,
        );
      }
      body = NotificationListener<ScrollNotification>(
        onNotification: (n) => _onScroll(n, range: null),
        child: body,
      );
      final scroll = ExpressiveAppBarScroll(
        contentOffset: _contentOffset,
        overlay: widget.fullBleed,
      );
      if (bar == null) {
        content = widget.fullBleed
            ? body
            : Padding(
                padding: EdgeInsets.only(top: media.padding.top),
                child: body,
              );
        if (sheet) content = body;
      } else if (widget.fullBleed) {
        content = Stack(
          children: <Widget>[
            Positioned.fill(child: body),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: ExpressiveAppBarScrollScope(scroll: scroll, child: bar),
            ),
          ],
        );
      } else {
        content = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ExpressiveAppBarScrollScope(scroll: scroll, child: bar),
            Expanded(child: body),
          ],
        );
      }
    }

    content = KeyedSubtree(key: _page, child: content);
    final footer = widget.footer;
    final bottomNav = widget.bottomNav;
    if (footer != null || bottomNav != null) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(child: content),
          // Snackbars stand above the docked chrome.
          RawToasterKeepClear(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (footer != null)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      ExpressiveChromeMetrics.margin,
                      ExpressiveSpacing.s8,
                      ExpressiveChromeMetrics.margin,
                      ExpressiveSpacing.s8 + media.padding.bottom,
                    ),
                    // From a rail's window the keys stand at the column's
                    // start, as wide as they are: a key across a desk's
                    // window ends far from the form it saves.
                    child:
                        media.size.width <
                            ExpressiveChromeMetrics.railMinWindowWidth
                        ? footer
                        : Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: IntrinsicWidth(child: footer),
                          ),
                  ),
                if (bottomNav != null)
                  MediaQuery(
                    data: media.copyWith(
                      padding: media.padding.copyWith(top: 0),
                    ),
                    child: bottomNav,
                  ),
              ],
            ),
          ),
        ],
      );
    }

    final floating = widget.floating;
    if (floating != null) {
      content = Stack(
        children: <Widget>[
          Positioned.fill(child: content),
          PositionedDirectional(
            // The safe area on the end side: the left one, right to left.
            end:
                ExpressiveChromeMetrics.fabMargin +
                (Directionality.of(context) == TextDirection.rtl
                    ? media.padding.left
                    : media.padding.right),
            bottom: ExpressiveChromeMetrics.fabMargin + media.padding.bottom,
            // Snackbars step over the button, as Material's Scaffold
            // raises a snackbar above its floating action button.
            child: RawToasterKeepClear(child: floating),
          ),
        ],
      );
    }

    final page = RawStatusBarScrollToTop(
      child: ColoredBox(
        color: sheet
            ? t.colors.surface.withValues(alpha: 0)
            : ExpressivePartStyle(
                    const ExpressiveComponentThemeData(),
                    widget.style,
                  ).background ??
                  t.colors.surface,
        child: RawAboveKeyboard(child: content),
      ),
    );
    if (!widget.scroll) return page;
    // What the page scrolls by is what a tap on the status bar leads to its top.
    return PrimaryScrollController(
      controller: _scroll,
      automaticallyInheritForPlatforms: const {},
      child: page,
    );
  }
}

/// How near a bar is to its place when it stays there.
const _settleThreshold = 0.01;

/// A bar that gets smaller when the page scrolls.
class _BarHeader extends SliverPersistentHeaderDelegate {
  _BarHeader({
    required this.bar,
    required this.topInset,
    required this.collapsed,
    required this.range,
  });

  final ExpressiveAppBar bar;
  final double topInset;
  final double collapsed;
  final double range;

  @override
  double get minExtent => topInset + collapsed;

  @override
  double get maxExtent => topInset + collapsed + range;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => MediaQuery(
    // The scroll view took the top padding; the bar stands under the
    // status bar, as the header's extent counts it.
    data: MediaQuery.of(
      context,
    ).copyWith(padding: MediaQuery.paddingOf(context).copyWith(top: topInset)),
    child: ExpressiveAppBarScrollScope(
      scroll: ExpressiveAppBarScroll(
        heightOffset: -math.min(shrinkOffset, range),
        contentOffset: -shrinkOffset,
      ),
      // The pinned header lays out at maxExtent − shrinkOffset; the bar
      // sums its own parts, which differ from that in the last bit.
      child: SizedBox(
        height: math.max(minExtent, maxExtent - shrinkOffset),
        child: bar,
      ),
    ),
  );

  @override
  bool shouldRebuild(_BarHeader oldDelegate) =>
      bar != oldDelegate.bar ||
      topInset != oldDelegate.topInset ||
      collapsed != oldDelegate.collapsed ||
      range != oldDelegate.range;
}
