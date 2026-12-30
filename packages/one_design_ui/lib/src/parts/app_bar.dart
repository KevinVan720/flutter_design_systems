import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart' show SchedulerPhase;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/glow.dart';
import '../face/surface.dart';
import '../icons/icons.dart';
import '../theme/feel.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'bar_reach.dart';
import 'button.dart';
import 'common.dart';
import 'screen.dart' show OneScreen;
import 'stretch.dart';

/// The width from which One UI lays an app out for a tablet or a desktop: a
/// list of places at the side in place of a bar at the foot.
///
/// {@category Navigation}
const double oneWideWidth = 760;

/// The top of a page: a way back, the page's name and its actions, without a
/// bar under them.
///
/// It stands still over a page that an app lays out by itself. For a page that
/// scrolls take a [OneSliverAppBar], which has the empty part with the large
/// name.
///
/// ```dart
/// OneAppBar(
///   title: const Text('Task details'),
///   actions: [
///     OneIconButton.plain(
///       icon: const OneIcon(OneIcons.more),
///       semanticLabel: 'More',
///       onPressed: more,
///     ),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class OneAppBar extends StatelessWidget {
  /// A top with [title].
  const OneAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
    this.isOverPage = false,
    this.maxWidth,
    this.style,
  });

  /// The page's name.
  final Widget? title;

  /// What stands before it, in place of the button back.
  final Widget? leading;

  /// Buttons at its end; two or more share one round face.
  final List<Widget> actions;

  /// Whether a page that can be left gets a button back.
  final bool automaticallyImplyLeading;

  /// Whether the page has scrolled under it: its buttons get a face then, and
  /// the name goes.
  final bool isOverPage;

  /// How wide the page's content is at most: in a wide window the name and the
  /// buttons keep to its sides. The [OneScreen]'s when null, or [OneScreen.cards] on
  /// none.
  final double? maxWidth;

  /// Its look over [OneThemeData.appBarStyle]: the name's words, the
  /// feel and the padding; a face only where one is given.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) => _Bar(
    bar: this,
    isOver: isOverPage,
    title: isOverPage ? null : (name) => name,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('actions', actions.length, defaultValue: 0))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.bar, required this.isOver, required this.title});

  final OneAppBar bar;

  /// Whether the page is under its buttons.
  final bool isOver;

  /// Shows the page's name as far as the page has scrolled; null for none.
  final Widget Function(Widget name)? title;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, [
      bar.style,
      OneTheme.of(context).appBarStyle,
    ], const {});
    final wide = MediaQuery.sizeOf(context).width >= oneWideWidth;
    final style = part.text(
      part.theme.textTheme.headline,
      part.ink(part.colors.ink),
    );
    final line =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
    final back =
        bar.leading ??
        (bar.automaticallyImplyLeading &&
                (ModalRoute.canPopOf(context) ?? false)
            ? OneIconButton.plain(
                icon: const OneIcon(OneIcons.back, weight: 1.65),
                semanticLabel: RawWidgetsLocalizations.of(context)
                    .backButtonTooltip,
                onPressed: () => Navigator.maybePop(context),
              )
            : null);
    final name = bar.title;
    final face = part.look.backgroundColor;
    final row = SizedBox(
      height: math.max(48, line),
      child: Row(
        children: [
          if (back != null)
            _Shared(part: part, isOver: isOver, children: [back]),
          Expanded(
            child: name == null || title == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: back == null ? 16 : 0.5,
                      end: 8,
                    ),
                    child: title!(
                      Semantics(
                        header: true,
                        child: oneWords(name, style: style, maxLines: 1),
                      ),
                    ),
                  ),
          ),
          if (bar.actions.isNotEmpty)
            _Shared(part: part, isOver: isOver, children: bar.actions),
        ],
      ),
    );
    return ColoredBox(
      color: face ?? part.colors.page.withValues(alpha: 0),
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, box) {
            // In a wide window it keeps to the sides of what is on the page.
            final most = bar.maxWidth ?? OneScreen.maxWidthOf(context);
            final aside = math.max(0.0, (box.maxWidth - most) / 2 - 12);
            final own = wide
                ? const EdgeInsets.fromLTRB(12, 14, 12, 14)
                : const EdgeInsets.fromLTRB(12, 6, 12, 6);
            return Padding(
              padding:
                  part.padding(own) + EdgeInsets.symmetric(horizontal: aside),
              child: row,
            );
          },
        ),
      ),
    );
  }
}

// The round face the buttons at one end of a page's top share: there once the
// page is under them.
class _Shared extends StatelessWidget {
  const _Shared({
    required this.part,
    required this.isOver,
    required this.children,
  });

  final OnePart part;
  final bool isOver;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => OneFloatingPiece(
    part: part,
    shows: isOver,
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: children.length == 1 ? 0 : 6),
      child: OneBarScope(
        alone: children.length == 1,
        child: Row(mainAxisSize: MainAxisSize.min, children: children),
      ),
    ),
  );
}

/// What lies over a page: the bar with an app's places, the buttons at the top.
/// Not exported.
class OneFloatingPiece extends StatelessWidget {
  /// A piece under [child], when it [shows].
  const OneFloatingPiece({
    super.key,
    required this.part,
    this.shows = true,
    this.radius = 100,
    this.through = OneFace.buttonThrough,
    required this.child,
  });

  /// The part it belongs to.
  final OnePart part;

  /// Whether it has its face.
  final bool shows;

  /// Its corner.
  final double radius;

  /// How much shows through it.
  final double through;

  /// What is on it.
  final Widget child;

  @override
  Widget build(BuildContext context) => OneSurface(
    feel: part.feel,
    face: part.rimmed(
      OneFace(
        fill: part.colors.bar,
        radius: part.feel.corners == 0 ? 0 : radius,
        opacity: shows ? 1 : 0,
        through: through,
        lift: shows ? OneLift.low : OneLift.none,
      ),
    ),
    child: child,
  );
}

/// The top of a page that scrolls. At rest the page's name stands large in the
/// middle of an empty part over the page, which brings what one presses down to
/// the thumb. As the page goes up the name fades, the small one takes its
/// place, and then only the buttons stay, on round faces.
///
/// It is the first sliver of a [CustomScrollView]. A page that was opened from
/// another begins with the small name. How high the empty part is, down to
/// none, says [OneFeel.headroom].
///
/// ```dart
/// CustomScrollView(
///   slivers: [
///     const OneSliverAppBar(
///       title: Text('Today'),
///       subtitle: Text('4 tasks left'),
///     ),
///     SliverList.list(children: tasks),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class OneSliverAppBar extends StatefulWidget {
  /// A top with [title], which is large at first.
  const OneSliverAppBar({
    super.key,
    required this.title,
    this.largeTitle,
    this.subtitle,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
    this.isLarge,
    this.maxWidth,
    this.style,
  });

  /// The page's name.
  final Widget title;

  /// What stands large in its place in the empty part; [title] when null.
  final Widget? largeTitle;

  /// A line under the large name.
  final Widget? subtitle;

  /// What stands before the small name, in place of the button back.
  final Widget? leading;

  /// Buttons at its end.
  final List<Widget> actions;

  /// Whether a page that can be left gets a button back.
  final bool automaticallyImplyLeading;

  /// Whether the page has the empty part with the large name; when null, one
  /// that was not opened from another.
  final bool? isLarge;

  /// As [OneAppBar.maxWidth].
  final double? maxWidth;

  /// Its look over [OneThemeData.appBarStyle]: the feel, the small name's
  /// words and the padding.
  final OneStyle? style;

  @override
  State<OneSliverAppBar> createState() => _OneSliverAppBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('actions', actions.length, defaultValue: 0))
      ..add(
        FlagProperty(
          'isLarge',
          value: isLarge,
          ifTrue: 'large',
          ifFalse: 'small',
        ),
      )
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

class _OneSliverAppBarState extends State<OneSliverAppBar> {
  ScrollPosition? _page;
  // How far the page has gone.
  final ValueNotifier<double> _gone = ValueNotifier(0);
  // How high the empty part is, as it was laid out: before that, as the design has
  // it.
  double _room = 0;
  bool _isLaid = false;
  bool _isLarge = false;
  bool _isOver = false;
  Timer? _rests;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final page = Scrollable.maybeOf(context)?.position;
    if (page == _page) return;
    _leave();
    _page = page
      ?..addListener(_scrolled)
      ..isScrollingNotifier.addListener(_moves);
    // A page may open where it was left. It may have got too short for that place
    // meanwhile, which shows as it is laid out.
    if (page != null && page.hasPixels) _gone.value = page.pixels;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scrolled();
    });
  }

  void _leave() {
    _page?.removeListener(_scrolled);
    _page?.isScrollingNotifier.removeListener(_moves);
  }

  @override
  void dispose() {
    _leave();
    _rests?.cancel();
    _gone.dispose();
    super.dispose();
  }

  void _laid(double room) {
    _isLaid = true;
    if (room == _room) return;
    _room = room;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {});
      _scrolled();
    });
  }

  // How far the page goes until its buttons stand over it.
  double get _overFrom => _room + 12;

  void _scrolled() {
    final page = _page;
    if (page == null || !page.hasPixels) return;
    final over = page.pixels > _overFrom;
    void change() {
      if (!mounted) return;
      _gone.value = page.pixels;
      if (over != _isOver) setState(() => _isOver = over);
    }

    // The page may be moved while it is laid out.
    if (WidgetsBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => change());
    } else {
      change();
    }
  }

  // Let go half way, the empty part opens or closes.
  void _moves() {
    _rests?.cancel();
    final page = _page;
    if (page == null || page.isScrollingNotifier.value || _room < 2) return;
    if (page.pixels <= 1 || page.pixels >= _room - 1) return;
    _rests = Timer(const Duration(milliseconds: 130), () {
      if (!mounted || !page.hasContentDimensions) return;
      final at = page.pixels;
      if (page.isScrollingNotifier.value ||
          at <= 1 ||
          at >= _room - 1 ||
          page.maxScrollExtent < _room) {
        return;
      }
      final to = at < _room / 2 ? 0.0 : _room;
      if (RawMotionScope.of(context) == RawMotionMode.full) {
        page.animateTo(
          to,
          duration: const Duration(milliseconds: 280),
          curve: OneMotion.curve,
        );
      } else {
        page.jumpTo(to);
      }
    });
  }

  // How much of the small name shows, and how far it has gone up with the page.
  ({double shows, double up}) _small(double gone) {
    final past = (1 - (gone - _room - 4) / 34).clamp(0.0, 1.0);
    final comes = _room < 2
        ? (_isLarge ? 0.0 : 1.0)
        : ((gone - _room * 0.62) / (_room * 0.3)).clamp(0.0, 1.0);
    return (
      shows: math.min(past, comes),
      up: (gone - _room).clamp(0.0, 40.0) * 0.6,
    );
  }

  Widget _name(Widget name) => _SmallName(gone: _gone, at: _small, child: name);

  @override
  Widget build(BuildContext context) {
    final layers = [widget.style, OneTheme.of(context).appBarStyle];
    final part = OnePart(context, layers, const {});
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= oneWideWidth;
    final canLeave =
        widget.leading != null ||
        (widget.automaticallyImplyLeading &&
            (ModalRoute.canPopOf(context) ?? false));
    final share = part.feel.headroom!;
    final large = _isLarge = (widget.isLarge ?? !canLeave) && share > 0;
    final tall = !large
        ? 0.0
        : wide
        ? math.min(size.height * 0.294, 130) * share / 0.294
        : size.height * share;
    if (!_isLaid) {
      _room = tall;
      _isOver = _gone.value > _overFrom;
    }
    final top = _TopOfPage(
      tall: tall,
      wide: wide,
      above: MediaQuery.paddingOf(context).top,
      page: OneGroundScope.of(context).at(0),
      stretch: OneStretch.maybeOf(context),
      onLaid: _laid,
      large: large ? _large(context) : null,
      // In a layer of its own: the page scrolls under it, and a button pressed
      // on it leaves the page as it was painted.
      bar: RepaintBoundary(
        child: _Bar(
          bar: OneAppBar(
            title: widget.title,
            leading: widget.leading,
            actions: widget.actions,
            automaticallyImplyLeading: widget.automaticallyImplyLeading,
            maxWidth: widget.maxWidth,
            style: widget.style,
          ),
          isOver: _isOver,
          title: _name,
        ),
      ),
    );
    return OneTabRun(child: top);
  }

  Widget _large(BuildContext context) {
    final theme = OneTheme.of(context);
    final type = theme.textTheme;
    final under = widget.subtitle;
    final ink = OnePart(context, [
      widget.style,
      OneTheme.of(context).appBarStyle,
    ], const {}).look.foregroundColor;
    return ValueListenableBuilder(
      valueListenable: _gone,
      builder: (context, gone, child) => Opacity(
        opacity: _room < 2 ? 1 : (1 - gone / (_room * 0.5)).clamp(0.0, 1.0),
        child: child,
      ),
      child: SafeArea(
        top: false,
        bottom: false,
        child: _Head(
          maxWidth: widget.maxWidth ?? OneScreen.maxWidthOf(context),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              Semantics(
                header: true,
                child: DefaultTextStyle(
                  style: type.largeTitle.copyWith(color: ink),
                  textAlign: TextAlign.center,
                  child: widget.largeTitle ?? widget.title,
                ),
              ),
              if (under != null)
                DefaultTextStyle(
                  style: oneWeight(
                    type.label,
                    550,
                  ).copyWith(color: theme.colors.inkSoft),
                  textAlign: TextAlign.center,
                  child: under,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// The small name, [at] says how, for as far as the page has [gone]. It is built
// again only as it moves: the bar is laid out with it then, and painted.
class _SmallName extends StatefulWidget {
  const _SmallName({required this.gone, required this.at, required this.child});

  final ValueListenable<double> gone;
  final ({double shows, double up}) Function(double gone) at;
  final Widget child;

  @override
  State<_SmallName> createState() => _SmallNameState();
}

class _SmallNameState extends State<_SmallName> {
  ({double shows, double up})? _now;

  void _moved() {
    if (widget.at(widget.gone.value) != _now) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    widget.gone.addListener(_moved);
  }

  @override
  void didUpdateWidget(_SmallName old) {
    super.didUpdateWidget(old);
    if (old.gone == widget.gone) return;
    old.gone.removeListener(_moved);
    widget.gone.addListener(_moved);
  }

  @override
  void dispose() {
    widget.gone.removeListener(_moved);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (:shows, :up) = _now = widget.at(widget.gone.value);
    return Opacity(
      opacity: shows,
      child: Transform.translate(offset: Offset(0, -up), child: widget.child),
    );
  }
}

// The large name, no wider than what is on the page.
class _Head extends StatelessWidget {
  const _Head({required this.maxWidth, required this.child});

  final double maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: child,
      ),
    ),
  );
}

enum _Slot { bar, large }

// The top of a page: the empty part with the large name, which goes with the
// page, and the buttons under it, which stay once they are at the top.
class _TopOfPage extends SlottedMultiChildRenderObjectWidget<_Slot, RenderBox> {
  const _TopOfPage({
    required this.tall,
    required this.wide,
    required this.above,
    required this.page,
    required this.stretch,
    required this.onLaid,
    required this.bar,
    required this.large,
  });

  final double tall;
  final bool wide;

  /// How high the window's own bar is.
  final double above;
  final Color page;
  final ValueListenable<double>? stretch;
  final ValueChanged<double> onLaid;
  final Widget bar;
  final Widget? large;

  @override
  Iterable<_Slot> get slots => _Slot.values;

  @override
  Widget? childForSlot(_Slot slot) => switch (slot) {
    _Slot.bar => bar,
    _Slot.large => large,
  };

  @override
  _RenderTopOfPage createRenderObject(BuildContext context) =>
      _RenderTopOfPage().._set(this);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderTopOfPage renderObject,
  ) => renderObject._set(this);
}

class _RenderTopOfPage extends RenderSliver
    with
        RenderSliverHelpers,
        SlottedContainerRenderObjectMixin<_Slot, RenderBox> {
  double _tall = 0;
  bool _wide = false;
  Color _page = const Color(0x00000000);
  double _above = 0;
  ValueListenable<double>? _stretch;
  late ValueChanged<double> _onLaid;

  double _room = 0;
  RenderBarReach? _reach;

  void _set(_TopOfPage w) {
    _onLaid = w.onLaid;
    if (w.stretch != _stretch) {
      if (attached) _stretch?.removeListener(markNeedsPaint);
      _stretch = w.stretch;
      if (attached) _stretch?.addListener(markNeedsPaint);
    }
    if (w.page != _page || w.above != _above) {
      _page = w.page;
      _above = w.above;
      markNeedsPaint();
    }
    if (w.tall == _tall && w.wide == _wide) return;
    _tall = w.tall;
    _wide = w.wide;
    markNeedsLayout();
  }

  RenderBox get _bar => childForSlot(_Slot.bar)!;
  RenderBox? get _large => childForSlot(_Slot.large);

  // The buttons are painted last and hit first.
  @override
  Iterable<RenderBox> get children => [?_large, ?childForSlot(_Slot.bar)];

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _stretch?.addListener(markNeedsPaint);
    _reach = RenderBarReach.of(this);
  }

  @override
  void detach() {
    _stretch?.removeListener(markNeedsPaint);
    if (_reach?.bar == childForSlot(_Slot.bar)) _reach?.bar = null;
    _reach = null;
    super.detach();
  }

  @override
  void setupParentData(RenderObject child) {
    if (child.parentData is! SliverPhysicalParentData) {
      child.parentData = SliverPhysicalParentData();
    }
  }

  static SliverPhysicalParentData _data(RenderBox child) =>
      child.parentData! as SliverPhysicalParentData;

  @override
  void performLayout() {
    final box = constraints.asBoxConstraints();
    final bar = _bar..layout(box, parentUsesSize: true);
    _reach?.bar = bar;
    final large = _large?..layout(box, parentUsesSize: true);
    final name = large?.size.height ?? 0;
    // Large text makes the empty part higher.
    _room = large == null ? 0 : math.max(_tall, name + (_wide ? 40 : 56));
    final gone = constraints.scrollOffset;
    final height = bar.size.height;
    final room = math.max(
      0.0,
      constraints.remainingPaintExtent - constraints.overlap,
    );
    // Where an app lets a list be pulled past its end the buttons go with it.
    final pulled = math.max(0.0, -constraints.overlap);
    final top = math.max(0.0, _room - gone) + pulled;
    final foot = top + height;
    final whole = _room + height;
    geometry = SliverGeometry(
      scrollExtent: whole,
      paintOrigin: constraints.overlap,
      paintExtent: foot.clamp(0.0, room),
      layoutExtent: (whole - gone).clamp(0.0, math.min(foot, room)),
      maxPaintExtent: whole + pulled,
      maxScrollObstructionExtent: height,
      cacheExtent: calculateCacheOffset(constraints, from: 0, to: whole),
      hasVisualOverflow: true,
    );
    _data(bar).paintOffset = Offset(0, top);
    if (large != null) {
      final at = _wide ? _room * 0.5 - 8 : _room * 0.56 - 20;
      _data(large).paintOffset = Offset(
        0,
        math.max(0.0, math.min(at, _room - name - 8)) - gone * 0.65 + pulled,
      );
    }
    _onLaid(_room);
  }

  @override
  double childMainAxisPosition(RenderBox child) => _data(child).paintOffset.dy;

  @override
  double? childScrollOffset(RenderObject child) => child == _large ? 0 : _room;

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      _data(child).applyPaintTransform(transform);

  @override
  bool hitTestChildren(
    SliverHitTestResult result, {
    required double mainAxisPosition,
    required double crossAxisPosition,
  }) {
    for (final child in [_bar, ?_large]) {
      if (hitTestBoxChild(
        BoxHitTestResult.wrap(result),
        child,
        mainAxisPosition: mainAxisPosition,
        crossAxisPosition: crossAxisPosition,
      )) {
        return true;
      }
    }
    return false;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!geometry!.visible) return;
    // The page stretches at its ends; its top doesn't.
    final by = _stretch?.value ?? 0;
    if (by.abs() < 0.0002) {
      _paintAll(context, offset);
      return;
    }
    final size = 1 / (1 + by.abs());
    final end = by > 0 ? 0.0 : constraints.viewportMainAxisExtent;
    context.pushTransform(
      needsCompositing,
      offset,
      Matrix4.translationValues(0, end, 0)
        ..scaleByDouble(1, size, 1, 1)
        ..translateByDouble(0, -end, 0, 1),
      _paintAll,
    );
  }

  void _paintAll(PaintingContext context, Offset offset) {
    // What goes under the buttons fades into the page.
    final fades = ((constraints.scrollOffset - _room) / 24).clamp(0.0, 1.0);
    if (fades > 0) {
      // To a third of the buttons' height; without a status bar over them, on.
      final box =
          offset & Size(constraints.crossAxisExtent, math.max(44, _above + 23));
      onePaintWayOut(context.canvas, box, _page, fades);
    }
    for (final child in children) {
      context.paintChild(child, offset + _data(child).paintOffset);
    }
  }
}
