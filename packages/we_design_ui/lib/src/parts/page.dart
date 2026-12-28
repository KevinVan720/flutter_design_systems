import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'sliver_app_bar.dart';

/// How wide what a page holds is at most, unless it says otherwise.
///
/// {@category Navigation}
const double wePageWidth = 1200;

/// Whether the window is as narrow as a phone's. Not exported.
bool weIsPhone(BuildContext context) => MediaQuery.sizeOf(context).width < 640;

/// The room at both sides of a page: none on a phone, where rows and cards go
/// from edge to edge, 24 in a wider window. Not exported.
double wePageMargin(BuildContext context) => weIsPhone(context) ? 0 : 24;

/// What a page holds under its [WeSliverAppBar]: a column in the middle of
/// the page, no wider than the bar's name and buttons stand apart.
///
/// On a phone it has no margins: a [WeListGroup] or a [WeCard] goes from edge
/// to edge and has its own 16 inside; words and controls that stand on the page
/// itself need a [Padding] of 16. In a wider window the margins are 24. There is
/// room at its foot.
///
/// ```dart
/// CustomScrollView(
///   slivers: [
///     const WeSliverAppBar(title: 'Tasks'),
///     WeSliverPage(sliver: SliverList.list(children: tasks)),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class WeSliverPage extends SingleChildRenderObjectWidget {
  /// A column that holds [sliver].
  const WeSliverPage({
    super.key,
    required Widget sliver,
    this.maxWidth = wePageWidth,
    this.padding,
  }) : super(child: sliver);

  /// How wide the column is at most, without its margins; give the bar over it
  /// the same. A form and a page of settings read well at 760;
  /// [double.infinity] takes the whole page.
  final double maxWidth;

  /// The room round it, in place of the page's margins and the room at its
  /// foot.
  final EdgeInsetsGeometry? padding;

  EdgeInsets _room(BuildContext context) {
    final given = padding;
    if (given != null) return given.resolve(Directionality.of(context));
    final safe = MediaQuery.paddingOf(context);
    final margin = wePageMargin(context);
    return EdgeInsets.fromLTRB(
      safe.left + margin,
      0,
      safe.right + margin,
      safe.bottom + 32,
    );
  }

  @override
  RenderSliverEdgeInsetsPadding createRenderObject(BuildContext context) =>
      _RenderPage(maxWidth, _room(context));

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderSliverEdgeInsetsPadding renderObject,
  ) => (renderObject as _RenderPage).set(maxWidth, _room(context));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('maxWidth', maxWidth, defaultValue: wePageWidth))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      );
  }
}

class _RenderPage extends RenderSliverEdgeInsetsPadding {
  _RenderPage(this._maxWidth, this._room);

  double _maxWidth;
  EdgeInsets _room;

  void set(double maxWidth, EdgeInsets room) {
    if (maxWidth == _maxWidth && room == _room) return;
    _maxWidth = maxWidth;
    _room = room;
    markNeedsLayout();
  }

  @override
  EdgeInsets get resolvedPadding {
    final side = math.max(
      0.0,
      (constraints.crossAxisExtent - _room.horizontal - _maxWidth) / 2,
    );
    return _room.copyWith(left: _room.left + side, right: _room.right + side);
  }
}
