import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'app_bar.dart';
import 'common.dart' show HyperTabRun;

/// The content of a page below its [HyperSliverAppBar]: a column in the middle,
/// with the page's margins and space at the bottom.
///
/// ```dart
/// CustomScrollView(
///   slivers: [
///     const HyperSliverAppBar(title: Text('Tasks')),
///     HyperSliverPage(sliver: SliverList.list(children: tasks)),
///   ],
/// )
/// ```
///
/// {@category Navigation}
class HyperSliverPage extends StatelessWidget {
  /// A column with [sliver].
  const HyperSliverPage({
    super.key,
    required this.sliver,
    this.maxWidth = hyperPageWidth,
    this.padding,
  });

  /// The content of the column.
  final Widget sliver;

  /// The largest width of the column, without its margins. Give the same to the
  /// bar above it. Use 640 for a form, and [double.infinity] for the whole
  /// page.
  final double maxWidth;

  /// The space around it; null takes the page's margins and the space at its
  /// bottom.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => _Page(
    maxWidth: maxWidth,
    room: _room(context),
    child: HyperTabRun(child: sliver),
  );

  EdgeInsets _room(BuildContext context) {
    final given = padding;
    if (given != null) return given.resolve(Directionality.of(context));
    final media = MediaQuery.paddingOf(context);
    final margin = hyperPageMargin(context);
    return EdgeInsets.fromLTRB(
      media.left + margin,
      0,
      media.right + margin,
      media.bottom + 16,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('maxWidth', maxWidth, defaultValue: hyperPageWidth))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      );
  }
}

class _Page extends SingleChildRenderObjectWidget {
  const _Page({required this.maxWidth, required this.room, super.child});

  final double maxWidth;
  final EdgeInsets room;

  @override
  _RenderPage createRenderObject(BuildContext context) =>
      _RenderPage(maxWidth, room);

  @override
  void updateRenderObject(BuildContext context, _RenderPage renderObject) =>
      renderObject._set(maxWidth, room);
}

class _RenderPage extends RenderSliverEdgeInsetsPadding {
  _RenderPage(this._maxWidth, this._room);

  double _maxWidth;
  EdgeInsets _room;

  void _set(double maxWidth, EdgeInsets room) {
    if (maxWidth == _maxWidth && room == _room) return;
    _maxWidth = maxWidth;
    _room = room;
    markNeedsLayout();
  }

  @override
  EdgeInsets get resolvedPadding {
    final width = constraints.crossAxisExtent - _room.horizontal;
    final side = math.max(0.0, (width - _maxWidth) / 2);
    return _room.copyWith(left: _room.left + side, right: _room.right + side);
  }
}
