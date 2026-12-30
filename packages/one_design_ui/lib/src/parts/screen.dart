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

/// A page of an app: its bar, its content, and what is above its bottom. On a
/// wide window the content is in the middle, [maxWidth] wide: [cards] for a
/// page of cards and charts, and [forms] for text, settings and forms.
///
/// The content ends above [foot], and both stay above the keyboard of a phone.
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
  /// A page that scrolls [slivers] below [appBar].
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

  /// A page around a scroll view of your own, which has to set the width of its
  /// content by itself. [maxWidth] is for its bar.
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

  /// The width for a page of cards and charts.
  static const double cards = 1200;

  /// The width for a form, a list of settings or a text.
  static const double forms = 760;

  /// The bar of the page, a [OneSliverAppBar].
  final Widget? appBar;

  /// The content of the page, from the top.
  final List<Widget>? slivers;

  /// The scroll view of [OneScreen.custom].
  final Widget? child;

  /// What is above the bottom of the page, in the middle: a search field, a
  /// field for a message ([OneTextField.isFloating]), a [OneToolbar] or
  /// [OneFootButtons]. Use only one of them, and none on a page with the
  /// navigation bar of a phone.
  final Widget? foot;

  /// The soft colour behind the page; null for none.
  final OneGlow? glow;

  /// The largest width of the content, without the space beside it;
  /// [double.infinity] for the whole width.
  final double maxWidth;

  /// The space around the content. Null is 10 at the sides on a phone, 20 on a
  /// wide window, and 24 at the bottom.
  final EdgeInsetsGeometry? padding;

  /// The scroll controller; null creates one.
  final ScrollController? controller;

  /// The largest width of the content of the page at [context]; [cards] outside
  /// of a page.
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
