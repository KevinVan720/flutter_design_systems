import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'sliver_app_bar.dart';

/// How wide what a page holds is at most, unless it says otherwise.
///
/// {@category Navigation}
const double nothingPageWidth = 1200;

/// The room at both sides of a page: 12 on a phone, 32 in a wider window. Not
/// exported.
double nothingPageMargin(BuildContext context) =>
    MediaQuery.sizeOf(context).width < 600 ? 12 : 32;

/// What a page holds under its [NothingSliverAppBar]: a column in the middle of
/// the page, no wider than the bar's name and buttons stand apart.
///
/// It has the page's margins, 12 on a phone and 32 in a wider window, and room
/// at its foot.
///
/// ```dart
/// CustomScrollView(
///   slivers: [
///     const NothingSliverAppBar(title: 'Tasks'),
///     NothingSliverPage(sliver: SliverList.list(children: tasks)),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class NothingSliverPage extends SingleChildRenderObjectWidget {
  /// A column that holds [sliver].
  const NothingSliverPage({
    super.key,
    required Widget sliver,
    this.maxWidth = nothingPageWidth,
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
    final margin = nothingPageMargin(context);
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
      ..add(
        DoubleProperty('maxWidth', maxWidth, defaultValue: nothingPageWidth),
      )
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
