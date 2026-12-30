import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/glow.dart';
import '../theme/motion.dart';
import 'app_bar.dart' show OneSliverAppBar, oneWideWidth;
import 'button.dart' show OneFootButtons;
import 'common.dart';
import 'text_field.dart' show OneTextField;
import 'toolbar.dart' show OneToolbar;

/// A page of an app: its bar, what is on it, and what floats at its foot.
///
/// In a wide window the content doesn't run over the whole width: it stays
/// [maxWidth] wide in the middle of the room there is, and the buttons of the
/// bar keep to its sides. [cards] is as wide as a page of cards and charts gets,
/// [forms] is for what is read or filled in line by line. The whole window still
/// scrolls.
///
/// The foot fades into the page. The content ends clear of [foot], and both
/// stand over a phone's keyboard.
///
/// ```dart
/// OneScreen(
///   maxWidth: OneScreen.forms,
///   appBar: const OneSliverAppBar(title: Text('Settings')),
///   foot: OneSearchField(
///     isFloating: true,
///     hintText: 'Search settings',
///     onChanged: find,
///   ),
///   slivers: [
///     OneSliverListGroup(itemCount: rows.length, itemBuilder: row),
///   ],
/// )
/// ```
///
/// {@category App}
class OneScreen extends StatefulWidget {
  /// A page that scrolls [slivers] under [appBar].
  const OneScreen({
    super.key,
    this.appBar,
    required List<Widget> this.slivers,
    this.foot,
    this.glow,
    this.maxWidth = cards,
    this.padding,
    this.controller,
  }) : child = null;

  /// A page round a scroll view of your own. It sees to its content's width by
  /// itself; the bar on it knows [maxWidth].
  const OneScreen.custom({
    super.key,
    required Widget this.child,
    this.foot,
    this.glow,
    this.maxWidth = cards,
  }) : appBar = null,
       slivers = null,
       padding = null,
       controller = null;

  /// How wide a page of cards and charts gets.
  static const double cards = 1200;

  /// How wide a form, a list of settings or a text gets.
  static const double forms = 760;

  /// The page's bar: a [OneSliverAppBar].
  final Widget? appBar;

  /// What is on the page, from the top.
  final List<Widget>? slivers;

  /// The scroll view of [OneScreen.custom].
  final Widget? child;

  /// What floats in the middle of the page's foot: a search field, a field to
  /// write in ([OneTextField.isFloating]), a floating [OneToolbar] or
  /// [OneFootButtons]. One of them at a time, and none over a phone's bar of
  /// places: there a search field belongs on a page of its own.
  final Widget? foot;

  /// The soft colour behind the page; null for a plain one.
  final OneGlow? glow;

  /// How wide the content gets, without the room beside it;
  /// [double.infinity] for the whole width.
  final double maxWidth;

  /// The room round the content; when null 10 at a phone's sides, 20 in a wide
  /// window, and 24 under it.
  final EdgeInsetsGeometry? padding;

  /// Its scrolling; its own when null.
  final ScrollController? controller;

  /// How wide the content of the page at [context] gets; [cards] on none.
  static double maxWidthOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PageWidth>()?.width ?? cards;

  @override
  State<OneScreen> createState() => _OnePageState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('foot', value: foot != null, ifTrue: 'with a foot'))
      ..add(DiagnosticsProperty<OneGlow>('glow', glow, defaultValue: null))
      ..add(DoubleProperty('maxWidth', maxWidth, defaultValue: cards))
      ..add(DiagnosticsProperty('padding', padding, defaultValue: null));
  }
}

class _PageWidth extends InheritedWidget {
  const _PageWidth({required this.width, required super.child});

  final double width;

  @override
  bool updateShouldNotify(_PageWidth old) => width != old.width;
}

class _OnePageState extends State<OneScreen> {
  double _height = 52;

  void _measured(double height) {
    if ((height - _height).abs() < 0.5) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _height = height);
    });
  }

  Widget _scrolls(BuildContext context) {
    final media = MediaQuery.of(context);
    final wide = media.size.width >= oneWideWidth;
    final room =
        (widget.padding ??
                EdgeInsets.fromLTRB(wide ? 20 : 10, 0, wide ? 20 : 10, 24))
            .resolve(Directionality.of(context));
    return CustomScrollView(
      controller: widget.controller,
      slivers: [
        ?widget.appBar,
        SliverLayoutBuilder(
          builder: (context, view) {
            final free =
                view.crossAxisExtent - room.horizontal - widget.maxWidth;
            final aside = math.max(0.0, free / 2);
            return SliverPadding(
              padding:
                  room +
                  EdgeInsets.fromLTRB(aside, 0, aside, media.padding.bottom),
              sliver: OneTabRun(
                child: SliverMainAxisGroup(slivers: widget.slivers!),
              ),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = Builder(builder: _page);
    return RawStatusBarScrollToTop(
      child: widget.glow == null
          ? page
          : OneGlowGround(glow: widget.glow, child: page),
    );
  }

  Widget _page(BuildContext context) {
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    // What stands over the keyboard: all but the ground, which keeps its size.
    final over = media.removeViewInsets(removeBottom: true);
    final foot = widget.foot;
    final side = media.size.width >= oneWideWidth ? 20.0 : 10.0;
    final under = math.max(22.0, media.padding.bottom);
    // Over a bar with an app's places the page fades already, and a wide window
    // with nothing at its foot shows all of it.
    final fades =
        foot != null ||
        media.padding.bottom + keyboard < 60 && media.size.width < oneWideWidth;
    final fade = foot == null ? 104.0 : under + _height + 90;
    // The page, the colour it fades into and its foot are each in a layer of
    // their own: a key typed at the foot leaves the page as it was painted.
    return Stack(
      fit: StackFit.expand,
      children: [
        RawAboveKeyboard(
          child: MediaQuery(
            data: foot == null
                ? over
                : over.copyWith(
                    padding: over.padding.copyWith(
                      bottom: under + _height + 16,
                    ),
                  ),
            child: _PageWidth(
              width: widget.maxWidth,
              child: RepaintBoundary(
                child: widget.child ?? Builder(builder: _scrolls),
              ),
            ),
          ),
        ),
        if (fades)
          Positioned(
            left: 0,
            right: 0,
            // With what floats there it goes up over a keyboard; by itself the
            // keyboard covers it.
            bottom: foot == null ? 0 : keyboard,
            height: fade,
            child: IgnorePointer(
              child: RepaintBoundary(
                child: DecoratedBox(
                  decoration: OneFootFade(
                    OneGroundScope.of(context),
                    share: (fade / media.size.height).clamp(0.0, 1.0),
                    under: foot == null ? 0 : keyboard / media.size.height,
                  ),
                ),
              ),
            ),
          ),
        if (foot != null)
          RawAboveKeyboard(
            child: Align(
              alignment: Alignment.bottomCenter,
              // Where an app has a bar of places too, it goes down as that one
              // leaves, and up as it comes.
              child: OneSprung(
                value: under,
                motion: OneMotion.fold,
                builder: (context, under, child) => Padding(
                  padding: EdgeInsets.fromLTRB(
                    side,
                    0,
                    side,
                    math.max(0, under),
                  ),
                  child: child,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: widget.maxWidth),
                  child: _Measured(
                    onChanged: _measured,
                    child: OneKeepsClear(
                      child: RepaintBoundary(child: OneAtFoot(child: foot)),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// Tells how high [child] was laid out.
class _Measured extends SingleChildRenderObjectWidget {
  const _Measured({required this.onChanged, required super.child});

  final ValueChanged<double> onChanged;

  @override
  _RenderMeasured createRenderObject(BuildContext context) =>
      _RenderMeasured(onChanged);

  @override
  void updateRenderObject(BuildContext context, _RenderMeasured renderObject) =>
      renderObject.onChanged = onChanged;
}

class _RenderMeasured extends RenderProxyBox {
  _RenderMeasured(this.onChanged);

  ValueChanged<double> onChanged;

  @override
  void performLayout() {
    super.performLayout();
    onChanged(size.height);
  }
}
