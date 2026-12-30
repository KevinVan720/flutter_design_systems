import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'sliver_app_bar.dart';

/// The greatest width of the content of a page, unless you set another.
///
/// {@category Navigation}
const double wePageWidth = 1200;

/// Whether the window is as narrow as a phone.
bool weIsPhone(BuildContext context) => MediaQuery.sizeOf(context).width < 640;

/// The space at both sides of a page: 0 on a phone, 24 in a wider window.
double wePageMargin(BuildContext context) => weIsPhone(context) ? 0 : 24;

/// The content of a page below a [WeSliverAppBar], in the middle and not wider
/// than [maxWidth].
///
/// On a phone it has no space at the sides, so that a [WeListGroup] or a
/// [WeCard] is as wide as the page. Put other content into a [Padding] of 16.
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
  /// The content [sliver].
  const WeSliverPage({
    super.key,
    required Widget sliver,
    this.maxWidth = wePageWidth,
    this.padding,
  }) : super(child: sliver);

  /// The greatest width of the content, without the space at its sides. Give
  /// the bar above it the same.
  ///
  /// 760 is good for a form or settings; [double.infinity] uses the whole page.
  final double maxWidth;

  /// The space around the content. When null, there is 32 at the bottom, and at
  /// the sides none on a phone and 24 in a wider window.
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
