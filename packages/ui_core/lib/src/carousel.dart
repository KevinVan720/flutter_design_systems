/// A carousel: slides that the user swipes through, with buttons and dots that
/// you draw.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'focus_shown.dart';
import 'internal/announce.dart';
import 'internal/key_owner.dart';
import 'internal/own_place.dart';
import 'localizations.dart';
import 'motion.dart';

/// Changes the slide of a [RawCarousel] from outside, and tells which one
/// shows. You create it and dispose it.
///
/// Use it for one carousel at a time. It tells its listeners when [page]
/// changes; to follow a swipe as it moves, listen to [position].
///
/// ```dart
/// Column(
///   children: [
///     Expanded(
///       child: RawCarousel(
///         controller: controller,
///         itemCount: 3,
///         itemBuilder: (context, index) =>
///             Center(child: Text('Slide $index')),
///       ),
///     ),
///     ListenableBuilder(
///       listenable: controller,
///       builder: (context, _) => Row(
///         mainAxisAlignment: MainAxisAlignment.center,
///         children: [
///           RawButton(
///             onPressed: controller.page > 0 ? controller.previousPage : null,
///             semanticLabel: 'Previous',
///             builder: (context, states, _) => const Text('<'),
///           ),
///           for (var i = 0; i < 3; i++)
///             RawButton(
///               onPressed: () => controller.animateToPage(i),
///               semanticLabel: 'Slide ${i + 1}',
///               builder: (context, states, _) =>
///                   Text(i == controller.page ? '●' : '○'),
///             ),
///           RawButton(
///             onPressed: controller.page < 2 ? controller.nextPage : null,
///             semanticLabel: 'Next',
///             builder: (context, states, _) => const Text('>'),
///           ),
///         ],
///       ),
///     ),
///   ],
/// )
/// ```
///
/// {@category Controls}
class RawCarouselController extends ChangeNotifier {
  /// A controller that starts at [initialPage].
  RawCarouselController({this.initialPage = 0})
    : assert(initialPage >= 0),
      _page = initialPage,
      _position = ValueNotifier<double>(initialPage.toDouble());

  /// The slide shown first.
  final int initialPage;

  /// The slide shown, from 0. During a swipe it changes half way.
  int get page => _page;
  int _page;

  /// Where the slides are while they move: 1.5 is half way from slide 1 to
  /// slide 2.
  ValueListenable<double> get position => _position;
  final ValueNotifier<double> _position;

  final List<_RawCarouselState> _carousels = [];

  /// Whether a carousel uses it. Without one, the methods that change the slide
  /// do nothing.
  bool get hasClients => _carousels.isNotEmpty;

  _RawCarouselState? get _carousel {
    assert(ChangeNotifier.debugAssertNotDisposed(this));
    assert(
      _carousels.length < 2,
      'A RawCarouselController drives one RawCarousel at a time; '
      '${_carousels.length} have this one.',
    );
    return _carousels.isEmpty ? null : _carousels.first;
  }

  /// Moves to [page], or to the nearest one that exists. Null for [motion] uses
  /// [RawCarousel.motion].
  ///
  /// The future completes when the slides stop, also when a swipe interrupts
  /// them.
  Future<void> animateToPage(int page, {RawMotion? motion}) =>
      _carousel?._goTo(page, motion: motion) ?? Future<void>.value();

  /// Shows [page] at once.
  void jumpToPage(int page) {
    final carousel = _carousel;
    if (carousel != null) {
      unawaited(carousel._goTo(page, motion: RawMotion.none));
    }
  }

  /// Moves to the next slide. After the last one it goes to the first if the
  /// carousel loops, and otherwise does nothing.
  Future<void> nextPage({RawMotion? motion}) =>
      _carousel?._turn(1, motion: motion) ?? Future<void>.value();

  /// Moves to the previous slide. Before the first one it goes to the last if
  /// the carousel loops, and otherwise does nothing.
  Future<void> previousPage({RawMotion? motion}) =>
      _carousel?._turn(-1, motion: motion) ?? Future<void>.value();

  // Told by the carousel: the slide shown, and where the slides are.
  void _show(int page) {
    if (page == _page) return;
    _page = page;
    notifyListeners();
  }

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  @override
  String toString() => '${describeIdentity(this)}(page: $_page)';
}

/// What [RawCarousel.layoutBuilder] gets for the buttons and the dots.
///
/// {@category Controls}
@immutable
class RawCarouselDetails {
  /// Made by the carousel.
  const RawCarouselDetails({
    required this.page,
    required this.count,
    required this.position,
    required this.previous,
    required this.next,
    required this.goToPage,
    required this.playing,
    required this.togglePlay,
    required this.focused,
  });

  /// The slide shown, from 0.
  final int page;

  /// The number of slides.
  final int count;

  /// Where the slides are while they move, for dots that follow a swipe: 1.5 is
  /// half way from slide 1 to slide 2.
  ///
  /// With [RawCarousel.loop], a value above the last slide is on the way to the
  /// first: 2.5 of 3 is half way there.
  final ValueListenable<double> position;

  /// Goes to the previous slide; null when there is none.
  final VoidCallback? previous;

  /// Goes to the next slide; null when there is none.
  final VoidCallback? next;

  /// Goes to a slide, for a press on its dot.
  final ValueChanged<int> goToPage;

  /// Whether autoplay is on, also while the pointer or the focus on the
  /// carousel pauses it.
  final bool playing;

  /// Turns autoplay on or off; null without a [RawCarousel.autoplayInterval].
  final VoidCallback? togglePlay;

  /// Whether the slides have the keyboard focus, for a focus ring.
  final bool focused;
}

/// Slides that the user swipes through, or changes with the arrow keys, Home
/// and End. Give it a limited height.
///
/// [layoutBuilder] adds buttons and dots. For rounded corners, clip the
/// `viewport` it gets.
///
/// With an [autoplayInterval] the slides change by themselves. This pauses
/// while the pointer or the focus is on the carousel, and is off at first when
/// the user has Reduce Motion on.
///
/// ```dart
/// RawCarousel(
///   itemCount: 3,
///   itemBuilder: (context, index) => Text('Slide $index'),
/// )
/// ```
///
/// {@category Controls}
class RawCarousel extends StatefulWidget {
  /// A carousel of [itemCount] slides.
  const RawCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.layoutBuilder,
    this.controller,
    this.initialPage = 0,
    this.viewportFraction = 1,
    this.loop = false,
    this.autoplayInterval,
    this.onPageChanged,
    this.focusable = true,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.slideLabel,
    this.motion = _turnMotion,
    this.clipBehavior = Clip.hardEdge,
    this.mouseCursor,
    this.slidePadding = EdgeInsets.zero,
  }) : assert(itemCount >= 0),
       assert(initialPage >= 0),
       assert(
         controller == null || initialPage == 0,
         'Give the controller its initialPage: '
         'RawCarouselController(initialPage: ...).',
       ),
       assert(viewportFraction > 0);

  /// The mouse cursor over the slides; a [WidgetStateMouseCursor] can differ by
  /// state. Null doesn't change it.
  final MouseCursor? mouseCursor;

  /// The number of slides.
  final int itemCount;

  /// Builds a slide.
  final IndexedWidgetBuilder itemBuilder;

  /// Lays out the slides (`viewport`) with buttons and dots; null shows only
  /// the slides.
  final Widget Function(
    BuildContext context,
    Widget viewport,
    RawCarouselDetails controls,
  )?
  layoutBuilder;

  /// The controller, which you dispose. The carousel starts at its page, so
  /// leave [initialPage] at 0.
  final RawCarouselController? controller;

  /// The slide shown first, when there is no [controller].
  final int initialPage;

  /// The width of a slide as a share of the carousel. Below 1, the slides
  /// beside it show too.
  final double viewportFraction;

  /// Whether the first slide follows the last one.
  final bool loop;

  /// How long each slide shows before the next one comes; null for no autoplay.
  /// After the last slide it goes to the first, also without [loop].
  final Duration? autoplayInterval;

  /// Called with the new slide when it changes.
  final ValueChanged<int>? onPageChanged;

  /// Whether Tab reaches the slides, so that the arrow keys change them.
  final bool focusable;

  /// The focus node.
  ///
  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Whether the slides take the focus when they first appear. Needs
  /// [focusable].
  final bool autofocus;

  /// The name for a screen reader; null uses
  /// [RawWidgetsLocalizations.carouselLabel].
  final String? semanticLabel;

  /// The name of a slide for a screen reader; null uses
  /// [RawWidgetsLocalizations.carouselSlideLabel]. `index` starts at 0.
  final String Function(int index, int count)? slideLabel;

  /// How the slides move when a button, a key or autoplay changes them, not
  /// after a swipe. With Reduce Motion they change at once.
  final RawMotion motion;

  static const RawMotion _turnMotion = RawMotion.timed(
    duration: Duration(milliseconds: 350),
    curve: Curves.easeInOutCubic,
  );

  /// How the slides are cut at the edge of the carousel. Use [Clip.none] when
  /// they should show past it.
  final Clip clipBehavior;

  /// The space round each slide, such as for its shadow.
  final EdgeInsetsGeometry slidePadding;

  @override
  State<RawCarousel> createState() => _RawCarouselState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
    properties
      ..add(IntProperty('itemCount', itemCount))
      ..add(
        ObjectFlagProperty<IndexedWidgetBuilder>.has(
          'itemBuilder',
          itemBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(
            BuildContext context,
            Widget viewport,
            RawCarouselDetails controls,
          )
        >.has('layoutBuilder', layoutBuilder),
      )
      ..add(
        DiagnosticsProperty<RawCarouselController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('initialPage', initialPage, defaultValue: 0))
      ..add(
        DoubleProperty('viewportFraction', viewportFraction, defaultValue: 1),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'slidePadding',
          slidePadding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(
        FlagProperty('loop', value: loop, ifTrue: 'loop', defaultValue: false),
      )
      ..add(
        DiagnosticsProperty<Duration>(
          'autoplayInterval',
          autoplayInterval,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onPageChanged',
          onPageChanged,
        ),
      )
      ..add(
        FlagProperty(
          'focusable',
          value: focusable,
          ifFalse: 'focusable: false',
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(int index, int count)>.has(
          'slideLabel',
          slideLabel,
        ),
      )
      ..add(
        DiagnosticsProperty<RawMotion>(
          'motion',
          motion,
          defaultValue: _turnMotion,
        ),
      )
      ..add(
        EnumProperty<Clip>(
          'clipBehavior',
          clipBehavior,
          defaultValue: Clip.hardEdge,
        ),
      );
  }
}

class _RawCarouselState extends State<RawCarousel> {
  String _slideLabel(int index, int count) =>
      (widget.slideLabel ??
      RawWidgetsLocalizations.of(context).carouselSlideLabel)(index, count);

  // A carousel that loops runs on pages without end: its first slide stands on
  // the page [_origin], this many rounds in so it can go back as far.
  static const _rounds = 10000;
  late int _origin = _rounds * widget.itemCount;

  bool get _looping => widget.loop && widget.itemCount > 1;

  int _pageFor(int slide) => _looping ? _origin + slide : slide;

  int _slideOf(int page) =>
      _looping ? (page - _origin) % widget.itemCount : page;

  // Whether it comes back to the page it was left on.
  late final bool _keepsPlace = keepsOwnPlace(context);

  late final PageController _pages = PageController(
    initialPage: _pageFor(_page),
    viewportFraction: widget.viewportFraction,
    keepPage: _keepsPlace,
  )..addListener(_moved);
  // The slide shown: the one its PageStorageKey remembers, the controller's,
  // or initialPage, to start.
  late int _page = _remembered ?? widget.controller?.page ?? widget.initialPage;
  late final ValueNotifier<double> _position = ValueNotifier(_page.toDouble());
  FocusNode? _ownSlides;
  FocusNode get _slides =>
      widget.focusNode ??
      (_ownSlides ??= FocusNode(debugLabel: 'RawCarousel slides'));
  bool _slidesFocused = false;
  bool _playing = true;
  bool _playChosen = false;
  bool _hovered = false;
  bool _dragging = false;
  // The page at rest as the drag under way began.
  double? _dragFrom;
  bool _focusWithin = false;
  // The slides' focus, shown as a browser's :focus-visible shows it. Made
  // with the carousel, not at its first focus: it hears which input came
  // last from then on, the key that brings the focus too.
  bool _focused = false;
  late final RawFocusShown _focus;
  Timer? _timer;

  bool get _still => rawReduceMotionOf(context);

  bool get _running =>
      widget.autoplayInterval != null &&
      _playing &&
      !_hovered &&
      !_dragging &&
      !_focusWithin &&
      widget.itemCount > 1;

  @override
  void initState() {
    super.initState();
    _focus = RawFocusShown((on) => setState(() => _focused = on));
    widget.controller?._carousels.add(this);
    if (_remembered != null) {
      // After this frame, as the controller's own listeners may build in it.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.controller?._position.value = _position.value;
        widget.controller?._show(_page);
      });
    }
  }

  // The slide the PageView comes back to, where it keeps a place of its own.
  late final int? _remembered = () {
    if (!_keepsPlace || widget.itemCount == 0) return null;
    final page = PageStorage.maybeOf(context)?.readState(context);
    if (page is! double) return null;
    return _slideOf(page.round()).clamp(0, widget.itemCount - 1);
  }();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _followStill();
    _schedule();
  }

  bool? _wasStill;

  // Reduce Motion: no autoplay unless the reader presses play.
  void _followStill() {
    final still = _still;
    if (still == _wasStill) return;
    _wasStill = still;
    if (!_playChosen) _playing = !still;
    _schedule();
  }

  @override
  void didUpdateWidget(RawCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final controller = widget.controller;
    if (oldWidget.controller != controller) {
      oldWidget.controller?._carousels.remove(this);
      controller?._carousels.add(this);
      // A controller in another's place: show its page, after this frame,
      // as its own listeners may build in it.
      if (controller != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || widget.controller != controller) return;
          controller._position.value = _position.value;
          if (controller.page != _page) {
            _goTo(controller.page, motion: RawMotion.none);
          }
        });
      }
    }
    if (oldWidget.loop != widget.loop ||
        oldWidget.itemCount != widget.itemCount) {
      final n = widget.itemCount;
      final page = n == 0 ? 0 : _page.clamp(0, n - 1);
      final gone = page != _page;
      final looped = oldWidget.loop && oldWidget.itemCount > 1;
      // Where it loops, the page it is on is the slide shown from now on: that
      // slide stays, with its state, and a swipe or a turn goes on.
      if (_looping) _origin = _at - page;
      // On pages without end it has to be far in to go back, and a page it
      // comes back to is read as one of the first origin's.
      final jumps = _looping
          ? !looped || _keepsPlace && !_dragging
          : looped || gone;
      if (jumps) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !_pages.hasClients) return;
          if (_looping) _origin = _rounds * widget.itemCount;
          _pages.jumpToPage(_pageFor(_page));
        });
      }
      if (gone) {
        // The slide shown went: another one is.
        _page = page;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || n == 0 || _page != page) return;
          rawAnnounce(context, _slideLabel(page, n));
          widget.controller?._show(page);
          widget.onPageChanged?.call(page);
        });
      }
    }
    _schedule();
  }

  @override
  void dispose() {
    widget.controller?._carousels.remove(this);
    _timer?.cancel();
    _focus.dispose();
    _pages.dispose();
    _position.dispose();
    _ownSlides?.dispose();
    super.dispose();
  }

  void _schedule() {
    _timer?.cancel();
    _timer = null;
    final every = widget.autoplayInterval;
    if (every == null || !_running) return;
    _timer = Timer.periodic(every, (_) => _turn(1, wrap: true, autoplay: true));
  }

  void _update(VoidCallback change) {
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      // Told during layout: with one slide left, nothing is there to swipe,
      // and the PageView lets go of the finger.
      change();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(_schedule);
      });
      return;
    }
    setState(change);
    _schedule();
  }

  void _moved() {
    if (!_pages.hasClients || !_pages.position.haveDimensions) return;
    final p = _pages.page;
    if (p == null) return;
    _position.value = _looping ? (p - _origin) % widget.itemCount : p;
    widget.controller?._position.value = _position.value;
  }

  // The page shown, or the one it is nearest while it moves.
  int get _at => _pages.hasClients && _pages.position.haveDimensions
      ? _pages.page!.round()
      : _pageFor(_page);

  // Whether the turn under way is autoplay's, which a screen reader is not
  // told, as a live region turns off while a carousel rotates. A turn from a
  // key, a control, a swipe or the app is told.
  bool _autoplayTurn = false;

  // Turns to [page] on [motion] (null: the carousel's); the future ends when
  // the turn does.
  Future<void> _show(int page, {RawMotion? motion, bool autoplay = false}) {
    if (!_pages.hasClients) return Future<void>.value();
    _autoplayTurn = autoplay;
    switch (motion ?? widget.motion) {
      case _ when _still:
      case RawNoMotion():
      case RawTimedMotion(duration: Duration.zero):
        _pages.jumpToPage(page);
        return Future<void>.value();
      case RawTimedMotion(:final duration, :final curve):
        return _pages.animateToPage(page, duration: duration, curve: curve);
      case final RawSpringMotion spring:
        return _springTo(page, spring.spring);
    }
  }

  // Turns to [page] on [spring], keeping a turn's momentum: page by page as
  // a PageView lays them, so the target is the page's pixels.
  Future<void> _springTo(int page, SpringDescription spring) {
    final position = _pages.position;
    final at = _pages.page;
    if (position is! ScrollPositionWithSingleContext || at == null) {
      _pages.jumpToPage(page);
      return Future<void>.value();
    }
    final pixels =
        position.pixels +
        (page - at) * position.viewportDimension * widget.viewportFraction;
    final turn = _turning = _SpringTurn(
      position,
      rawSpringSimulation(
        spring,
        from: position.pixels,
        to: pixels,
        velocity: _turning?.velocity ?? 0,
      ),
      position.context.vsync,
      false,
    );
    position.beginActivity(turn);
    return turn.ended;
  }

  // The last spring turn, so a turn retargeted mid-way keeps its momentum
  // (none once it has settled or a swipe took over).
  _SpringTurn? _turning;

  // Whether a turn past the last slide waits for the next frame.
  bool _awaitsSlides = false;

  Future<void> _goTo(int slide, {RawMotion? motion}) {
    final n = widget.itemCount;
    if (slide >= n && !_awaitsSlides) {
      // The app may have added the slide just now: ask again once it is built.
      _awaitsSlides = true;
      return WidgetsBinding.instance.endOfFrame.then((_) async {
        if (mounted) await _goTo(slide, motion: motion);
      });
    }
    _awaitsSlides = false;
    if (n == 0) return Future<void>.value();
    final to = slide.clamp(0, n - 1);
    if (!_looping) return _show(to, motion: motion);
    // Round the nearer way.
    final at = _at;
    var by = to - _slideOf(at);
    if (by > n / 2) by -= n;
    if (by < -n / 2) by += n;
    return _show(at + by, motion: motion);
  }

  Future<void> _turn(
    int by, {
    bool wrap = false,
    RawMotion? motion,
    bool autoplay = false,
  }) {
    if (_looping) return _show(_at + by, motion: motion, autoplay: autoplay);
    final n = widget.itemCount;
    var to = _page + by;
    if (to < 0 || to >= n) {
      if (!(widget.loop || wrap) || n == 0) return Future<void>.value();
      to = to % n;
    }
    return _show(to, motion: motion, autoplay: autoplay);
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (isShortcutHeld || isTextFocused) return KeyEventResult.ignored;
    final n = widget.itemCount;
    final step = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    final (int, bool)? target = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowRight => (_page + step, true),
      LogicalKeyboardKey.arrowLeft => (_page - step, true),
      LogicalKeyboardKey.home => (0, false),
      LogicalKeyboardKey.end => (n - 1, false),
      _ => null,
    };
    if (target == null) return KeyEventResult.ignored;
    final (to, isStep) = target;
    final from = _page;
    final slide = widget.loop && n > 0 ? to % n : to;
    final turn = isStep ? _turn(to - from) : _goTo(to);
    // Past the last slide, or there already, nothing turns, and a control in
    // the slide keeps the focus. Else it goes with its slide: the focus stays
    // here, not on what had it before, outside.
    if (slide != from && slide >= 0 && slide < n) {
      if (!node.hasPrimaryFocus) node.requestFocus();
      if (!widget.focusable) unawaited(turn.whenComplete(_passFocusOn));
    }
    return KeyEventResult.handled;
  }

  // Slides that are not focusable show no focus: once they stand still, it goes
  // to the first control of the slide shown. Without one it waits here, for the
  // next key.
  void _passFocusOn() {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (!mounted ||
            widget.focusable ||
            !_slides.hasPrimaryFocus ||
            !_pages.hasClients ||
            _pages.position.isScrollingNotifier.value) {
          return;
        }
        final shown = _slideKey(_at);
        bool isShown(FocusNode node) {
          var found = false;
          node.context?.visitAncestorElements((element) {
            found = element.widget.key == shown;
            return !found && element != context;
          });
          return found;
        }

        _slides.traversalDescendants.where(isShown).firstOrNull?.requestFocus();
      })
      ..ensureVisualUpdate();
  }

  // The key of the slide on [page], of this carousel.
  Key _slideKey(int page) => ValueKey((this, page));

  @override
  Widget build(BuildContext context) {
    final n = widget.itemCount;
    // The room round a slide along the way it turns, both sides.
    final room = widget.slidePadding
        .resolve(Directionality.maybeOf(context))
        .horizontal;
    final viewport = Focus(
      focusNode: _slides,
      autofocus: widget.autofocus && widget.focusable,
      skipTraversal: !widget.focusable,
      includeSemantics: false,
      onKeyEvent: _key,
      onFocusChange: (on) {
        setState(() => _slidesFocused = on);
        _focus.onFocusChange(on);
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n is ScrollStartNotification && n.dragDetails != null) {
            _autoplayTurn = false;
            _dragFrom = _pages.page?.roundToDouble();
            _update(() => _dragging = true);
          } else if (n is ScrollEndNotification && _dragging) {
            _dragFrom = null;
            _update(() => _dragging = false);
          }
          return false;
        },
        child: PageView.builder(
          controller: _pages,
          itemCount: _looping ? null : n,
          clipBehavior: widget.clipBehavior,
          // Room round a slide: a swipe turns at half the slide.
          pageSnapping: room == 0,
          physics: room == 0
              ? null
              : _SlidePhysics(
                  fraction: widget.viewportFraction,
                  room: room,
                  from: () => _dragFrom,
                ).applyTo(
                  ScrollConfiguration.of(context).getScrollPhysics(context),
                ),
          onPageChanged: (page) {
            final p = _slideOf(page);
            // The same slide on another page: the slides were paired anew.
            if (p == _page) return;
            if (!_autoplayTurn) rawAnnounce(context, _slideLabel(p, n));
            setState(() => _page = p);
            widget.controller?._show(p);
            widget.onPageChanged?.call(p);
          },
          itemBuilder: (context, page) {
            final i = _slideOf(page);
            final slide = widget.itemBuilder(context, i);
            return Semantics(
              key: _slideKey(page),
              container: true,
              label: _slideLabel(i, n),
              child: room == 0 && widget.slidePadding == EdgeInsets.zero
                  ? slide
                  : Padding(padding: widget.slidePadding, child: slide),
            );
          },
        ),
      ),
    );
    final controls = RawCarouselDetails(
      page: _page,
      count: n,
      position: _position,
      previous: widget.loop || _page > 0 ? () => unawaited(_turn(-1)) : null,
      next: widget.loop || _page < n - 1 ? () => unawaited(_turn(1)) : null,
      goToPage: (slide) => unawaited(_goTo(slide)),
      playing: _playing && widget.autoplayInterval != null,
      togglePlay: widget.autoplayInterval == null
          ? null
          : () => _update(() {
              _playChosen = true;
              _playing = !_playing;
            }),
      focused: _focused && widget.focusable,
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label:
          widget.semanticLabel ??
          RawWidgetsLocalizations.of(context).carouselLabel,
      // The named carousel is the tab stop a screen reader hears, and says
      // when the keyboard is on its slides.
      focusable: widget.focusable,
      focused: widget.focusable ? _slidesFocused : null,
      onFocus: widget.focusable ? _slides.requestFocus : null,
      child: MouseRegion(
        cursor: switch (widget.mouseCursor) {
          null => MouseCursor.defer,
          final cursor => WidgetStateProperty.resolveAs<MouseCursor>(cursor, {
            if (_hovered) WidgetState.hovered,
          }),
        },
        onEnter: (_) => _update(() => _hovered = true),
        onExit: (_) => _update(() => _hovered = false),
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onFocusChange: (on) => _update(() => _focusWithin = on),
          child:
              widget.layoutBuilder?.call(context, viewport, controls) ??
              viewport,
        ),
      ),
    );
  }
}

// A spring turn, and when it ends: landed, taken over by another turn or a
// swipe, or gone with the carousel.
// A PageView's page physics for slides with room round them: a slow swipe
// turns once it passes half the slide (the page less its room), not half the
// page; a fling turns as a page's does.
class _SlidePhysics extends ScrollPhysics {
  const _SlidePhysics({
    required this.fraction,
    required this.room,
    required this.from,
    super.parent,
  });

  final double fraction;
  final double room;
  final double? Function() from;

  @override
  _SlidePhysics applyTo(ScrollPhysics? ancestor) => _SlidePhysics(
    fraction: fraction,
    room: room,
    from: from,
    parent: buildParent(ancestor),
  );

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final tolerance = toleranceFor(position);
    final extent = position.viewportDimension * fraction;
    if (extent <= 0) return super.createBallisticSimulation(position, velocity);
    final page = position.pixels / extent;
    final double target;
    if (velocity.abs() > tolerance.velocity) {
      target = (page + 0.5 * velocity.sign).roundToDouble();
    } else {
      final start = from() ?? page.roundToDouble();
      final by = page - start;
      final half = ((extent - room) / 2 / extent).clamp(0.0, 0.5);
      target = start + by.sign * (by.abs() + 1 - half).floorToDouble();
    }
    final pixels = (target * extent).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (pixels == position.pixels) return null;
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      pixels,
      velocity,
      tolerance: tolerance,
    );
  }

  @override
  bool get allowImplicitScrolling => false;
}

class _SpringTurn extends BallisticScrollActivity {
  _SpringTurn(
    ScrollPositionWithSingleContext super.delegate,
    super.simulation,
    super.vsync,
    super.shouldIgnorePointer,
  ) : _position = delegate,
      _viewport = delegate.viewportDimension;

  final ScrollPosition _position;
  final double _viewport;

  // A slide added on the way, which the PageView counts as it comes by, ends
  // no turn. In another size the pages stand elsewhere: the physics takes over.
  @override
  void applyNewDimensions() {
    if (_position.viewportDimension != _viewport) super.applyNewDimensions();
  }

  final Completer<void> _ended = Completer<void>();

  Future<void> get ended => _ended.future;

  @override
  void dispose() {
    if (!_ended.isCompleted) _ended.complete();
    super.dispose();
  }
}
