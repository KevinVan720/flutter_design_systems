import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';
import 'app_bar.dart' show OneSliverAppBar, oneWideWidth;

/// A page of an app: its bar, what is on it, and what floats at its foot.
///
/// In a wide window the content doesn't run over the whole width: it stays
/// [maxWidth] wide in the middle of the room there is, and the buttons of the
/// bar keep to its sides. [cards] is as wide as a page of cards and charts gets,
/// [forms] is for what is read or filled in line by line. The whole window still
/// scrolls.
///
/// The foot fades into the page. The content ends clear of [foot].
///
/// ```dart
/// OnePage(
///   maxWidth: OnePage.forms,
///   appBar: const OneSliverAppBar(title: Text('Settings')),
///   foot: OneSearchField(
///     floats: true,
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
class OnePage extends StatefulWidget {
  /// A page that scrolls [slivers] under [appBar].
  const OnePage({
    super.key,
    this.appBar,
    required List<Widget> this.slivers,
    this.foot,
    this.maxWidth = cards,
    this.padding,
    this.controller,
  }) : child = null;

  /// A page round a scroll view of your own. It sees to its content's width by
  /// itself; the bar on it knows [maxWidth].
  const OnePage.custom({
    super.key,
    required Widget this.child,
    this.foot,
    this.maxWidth = cards,
  }) : appBar = null,
       slivers = null,
       padding = null,
       controller = null;

  /// How wide a page of cards and charts gets.
  static const double cards = 1200;

  /// How wide a form, a list of settings or a text gets.
  static const double forms = 640;

  /// The page's bar: a [OneSliverAppBar].
  final Widget? appBar;

  /// What is on the page, from the top.
  final List<Widget>? slivers;

  /// The scroll view of [OnePage.custom].
  final Widget? child;

  /// What floats in the middle of the page's foot.
  final Widget? foot;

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
  State<OnePage> createState() => _OnePageState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('foot', value: foot != null, ifTrue: 'with a foot'))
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

class _OnePageState extends State<OnePage> {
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
              sliver: SliverMainAxisGroup(slivers: widget.slivers!),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final foot = widget.foot;
    final color = OneTheme.of(context).colors.page;
    final under = math.max(22.0, media.padding.bottom);
    // Over a bar with an app's places the page fades already.
    final fades = foot != null || media.padding.bottom < 60;
    final fade = foot == null ? 104.0 : under + _height + 30;
    return Stack(
      fit: StackFit.expand,
      children: [
        MediaQuery(
          data: foot == null
              ? media
              : media.copyWith(
                  padding: media.padding.copyWith(bottom: under + _height + 16),
                ),
          child: _PageWidth(
            width: widget.maxWidth,
            child: widget.child ?? Builder(builder: _scrolls),
          ),
        ),
        if (fades)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: fade,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      color.withValues(alpha: 0),
                      color.withValues(alpha: 0.92),
                    ],
                    stops: const [0, 0.92],
                  ),
                ),
              ),
            ),
          ),
        if (foot != null)
          RawAboveKeyboard(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, under),
                child: _Measured(
                  onChanged: _measured,
                  child: RawToasterKeepClear(child: foot),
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
