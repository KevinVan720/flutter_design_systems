/// Where the app's navigation bars are, so that popovers and sheets don't cover
/// them. Inside ui_core; not exported.
library;

import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// The space at the top and the bottom of a toaster's area that navigation bars
/// take.
class KeptClear extends ChangeNotifier {
  /// The render box of the toaster.
  RenderBox? box;

  /// The height of the header at the top.
  double get top => _top;

  /// The height of the navigation bar at the bottom.
  double get bottom => _bottom;

  double _top = 0;
  double _bottom = 0;
  bool _telling = false;
  bool _disposed = false;

  /// Sets the heights, and tells the listeners if they changed.
  void update({required double top, required double bottom}) {
    if (top == _top && bottom == _bottom) return;
    _top = top;
    _bottom = bottom;
    if (SchedulerBinding.instance.schedulerPhase !=
        SchedulerPhase.persistentCallbacks) {
      notifyListeners();
      return;
    }
    // Measured as a frame is built: its listeners rebuild after it.
    if (_telling) return;
    _telling = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _telling = false;
      if (!_disposed) notifyListeners();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  bool _laidOut(RenderBox? box) => box != null && box.attached && box.hasSize;

  /// The area without the bars, in the coordinates of [to]; null if there are
  /// no bars.
  Rect? freeIn(RenderBox to) {
    final box = this.box;
    if (_top <= 0 && _bottom <= 0) return null;
    if (!_laidOut(box) || !_laidOut(to)) return null;
    final size = box!.size;
    final a = to.globalToLocal(box.localToGlobal(Offset(0, _top)));
    final b = to.globalToLocal(
      box.localToGlobal(Offset(size.width, size.height - _bottom)),
    );
    return Rect.fromPoints(a, b);
  }

  /// How much the navigation bar covers of the bottom of [to].
  double floorIn(RenderBox to) {
    final box = this.box;
    if (_bottom <= 0 || !_laidOut(box) || !_laidOut(to)) return 0;
    final top = to
        .globalToLocal(box!.localToGlobal(Offset(0, box.size.height - _bottom)))
        .dy;
    return math.max(0, to.size.height - math.max(0, top));
  }
}

/// Marks the app's navigation, which sheets and popovers don't cover.
class KeptNavigationBar extends InheritedWidget {
  /// Marks the bars in [child] as the app's navigation.
  const KeptNavigationBar({super.key, required super.child});

  /// Whether [context] is in one.
  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<KeptNavigationBar>() != null;

  @override
  bool updateShouldNotify(KeptNavigationBar oldWidget) => false;
}

/// A navigation bar that moves over the page, and how far it lifts what is at
/// the bottom of the page.
class BarOverPage extends ChangeNotifier {
  /// Follows [visibility], the animation of the bar over [page].
  BarOverPage(this.visibility, this.page, {required this._barHasRoom}) {
    visibility.addListener(_moved);
  }

  /// How much of the bar shows, from 0 to 1.
  final Animation<double> visibility;

  /// Returns the render box of the page; null if there is none yet.
  final RenderBox? Function() page;

  /// The height of the bar; 0 if there is none.
  double barHeight = 0;

  /// Whether the page leaves space for the bar. False while the bar moves.
  bool get barHasRoom => _barHasRoom;
  bool _barHasRoom;
  set barHasRoom(bool value) {
    if (value == _barHasRoom) return;
    _barHasRoom = value;
    notifyListeners();
  }

  void _moved() {
    if (!_barHasRoom) notifyListeners();
  }

  /// How far to lift [part], if it is at the bottom of the page. [route] is the
  /// page's route.
  double liftOf(RenderBox part, ModalRoute<Object?>? route) {
    if (_barHasRoom || barHeight == 0) return 0;
    final body = page();
    final routed = route?.subtreeContext?.findRenderObject();
    RenderObject? box = part.parent;
    while (box != null && box != body && box != routed) {
      box = box.parent;
    }
    if (box is! RenderBox || !box.hasSize) return 0;
    final foot = MatrixUtils.transformPoint(
      part.getTransformTo(box),
      Offset(0, part.size.height),
    ).dy;
    if ((box.size.height - foot).abs() >= barHeight) return 0;
    return math.max(0, barHeight * visibility.value);
  }

  @override
  void dispose() {
    visibility.removeListener(_moved);
    super.dispose();
  }
}

/// Passes a [BarOverPage] to the page below.
class BarOverPageScope extends InheritedWidget {
  /// Passes [over] to [child].
  const BarOverPageScope({super.key, required this.over, required super.child});

  /// The bar.
  final BarOverPage over;

  /// The nearest one, or null. It doesn't rebuild [context].
  static BarOverPage? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<BarOverPageScope>()?.over;

  @override
  bool updateShouldNotify(BarOverPageScope oldWidget) => false;
}

/// Passes a [KeptClear] to what opens below.
class KeptClearScope extends InheritedWidget {
  /// Passes [area] to [child].
  const KeptClearScope({super.key, required this.area, required super.child});

  /// The area of the toaster.
  final KeptClear area;

  /// The nearest one, or null. It doesn't rebuild [context].
  static KeptClear? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<KeptClearScope>()?.area;

  @override
  bool updateShouldNotify(KeptClearScope oldWidget) =>
      !identical(area, oldWidget.area);
}

/// Builds a sheet above the app's navigation bar.
class KeptFloorBuilder extends StatelessWidget {
  /// Builds the sheet of [route] with [builder].
  const KeptFloorBuilder({
    super.key,
    required this.route,
    required this.builder,
  });

  /// The route of the sheet.
  final ModalRoute<Object?> route;

  /// Builds the sheet; `floor` is how far it is above the bottom of the screen.
  final Widget Function(BuildContext context, double floor) builder;

  /// [data] with the bottom padding made smaller by [floor].
  static MediaQueryData standingOn(MediaQueryData data, double floor) {
    if (floor <= 0) return data;
    double less(double inset) => math.max(0, inset - floor);
    return data.copyWith(
      padding: data.padding.copyWith(bottom: less(data.padding.bottom)),
      viewPadding: data.viewPadding.copyWith(
        bottom: less(data.viewPadding.bottom),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final area = KeptClearScope.maybeOf(context);
    if (area == null) return builder(context, 0);
    return ListenableBuilder(
      listenable: area,
      builder: (context, _) {
        final overlay = route.navigator?.overlay?.context.findRenderObject();
        return builder(
          context,
          overlay is RenderBox ? area.floorIn(overlay) : 0,
        );
      },
    );
  }
}
