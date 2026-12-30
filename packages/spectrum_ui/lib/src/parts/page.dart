import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The greatest width of the content of a page, unless the page sets its own.
///
/// {@category Navigation}
const double spectrumPageWidth = 1200;

/// The space at the sides of a page: 16 in a window below 600, else 32.
double spectrumPageMargin(BuildContext context) =>
    MediaQuery.sizeOf(context).width < 600 ? 16 : 32;

/// The content of a page below a [SpectrumSliverAppBar]. It is in the middle,
/// not wider than [maxWidth], and has space around it.
///
/// ```dart
/// CustomScrollView(
///   slivers: [
///     const SpectrumSliverAppBar(title: 'Tasks'),
///     SpectrumSliverPage(sliver: SliverList.list(children: tasks)),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class SpectrumSliverPage extends SingleChildRenderObjectWidget {
  /// The content [sliver].
  const SpectrumSliverPage({
    super.key,
    required Widget sliver,
    this.maxWidth = spectrumPageWidth,
    this.padding,
  }) : super(child: sliver);

  /// The greatest width of the content, without the space at its sides. Give
  /// the bar above it the same.
  ///
  /// 760 is good for a form or settings; [double.infinity] uses the whole page.
  final double maxWidth;

  /// The space around the content. When null, it is 16 or 32 at the sides, by
  /// the width of the window, and 32 at the bottom.
  final EdgeInsetsGeometry? padding;

  EdgeInsets _room(BuildContext context) {
    final given = padding;
    if (given != null) return given.resolve(Directionality.of(context));
    final safe = MediaQuery.paddingOf(context);
    final margin = spectrumPageMargin(context);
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
        DoubleProperty('maxWidth', maxWidth, defaultValue: spectrumPageWidth),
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
