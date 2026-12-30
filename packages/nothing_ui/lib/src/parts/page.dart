import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'sliver_app_bar.dart';

/// The largest width of a page's content.
///
/// {@category Navigation}
const double nothingPageWidth = 1200;

/// The space at both sides of a page: 12 on a phone, 32 on a wider window.
double nothingPageMargin(BuildContext context) =>
    MediaQuery.sizeOf(context).width < 600 ? 12 : 32;

/// The content of a page below its [NothingSliverAppBar]: a column in the
/// middle, with the page's margins and space at the bottom.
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
  /// A column with [sliver].
  const NothingSliverPage({
    super.key,
    required Widget sliver,
    this.maxWidth = nothingPageWidth,
    this.padding,
  }) : super(child: sliver);

  /// The largest width of the column, without its margins. Give the same to the
  /// bar above it. Use 760 for a form or settings, and [double.infinity] for
  /// the whole page.
  final double maxWidth;

  /// The space around it; null takes the page's margins and the space at its
  /// bottom.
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
