import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/fading.dart';
import '../face/ground.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A question or a small form over the page: a card just over the foot of a
/// phone's screen, and beside what opened it in a wide window. Its buttons are
/// words with a short line between two of them.
///
/// Open it with [showOneDialog].
///
/// {@category Overlays}
class OneDialog extends StatelessWidget {
  /// A dialog named [title].
  const OneDialog({
    super.key,
    required this.title,
    this.content,
    this.actions = const [],
    this.style,
  });

  /// What it asks.
  final Widget title;

  /// What it says about it, or the form.
  final Widget? content;

  /// Its buttons, the main one last.
  final List<Widget> actions;

  /// Its look over [OneThemeData.dialogStyle]: the levers, the face, the
  /// title's words, the corner, the padding and the largest size.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, [
      style,
      OneTheme.of(context).dialogStyle,
    ], const {});
    final c = part.colors;
    final type = part.theme.textTheme;
    final widest = part.look.maximumSize?.width;
    final room = part.padding(const EdgeInsets.fromLTRB(24, 24, 24, 24));
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: widest ?? (_isWide(context) ? 362 : 480),
      ),
      child: OneGround(
        kind: OneGroundKind.sheet,
        child: part.surface(
          OneFace(fill: c.float, through: OneFace.dialogThrough),
          child: RawScrollingBody(
            padding: EdgeInsets.zero,
            minChildHeight: oneFieldRoom(context),
            childMayScroll: true,
            top: SizedBox(
              width: double.infinity,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  room.left,
                  room.top,
                  room.right,
                  0,
                ),
                child: Semantics(
                  header: true,
                  child: DefaultTextStyle(
                    style: part.text(type.title, part.ink(c.ink)),
                    child: title,
                  ),
                ),
              ),
            ),
            bottom: actions.isEmpty
                ? null
                : Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 15),
                    child: oneFoot(actions),
                  ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                room.left,
                content == null ? 0 : 11.5,
                room.right,
                actions.isEmpty ? room.bottom : 0,
              ),
              child: SizedBox(
                width: double.infinity,
                child: content == null
                    ? null
                    : DefaultTextStyle(
                        style: type.reading.copyWith(color: c.ink),
                        child: content!,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('actions', actions.length))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

// Whether a dialog stands beside what opened it, and not at the window's foot.
bool _isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= 600;

/// Opens the [OneDialog] that [builder] builds over a dimmed page, and
/// gives what it is closed with.
///
/// In a wide window it stands beside [from], a place in the window: when null,
/// what was pressed just now, or the middle.
///
/// An [isAlert] dialog asks for an answer: a tap beside it does not close it
/// unless [barrierDismissible] says so.
///
/// ```dart
/// final sure = await showOneDialog<bool>(
///   context: context,
///   isAlert: true,
///   builder: (context) => OneDialog(
///     title: const Text('Delete this workspace?'),
///     content: const Text('All its recorded hours go with it.'),
///     actions: [
///       OneButton(
///         onPressed: () => Navigator.pop(context, false),
///         child: const Text('Cancel'),
///       ),
///       OneButton.primary(
///         isDestructiveAction: true,
///         onPressed: () => Navigator.pop(context, true),
///         child: const Text('Delete'),
///       ),
///     ],
///   ),
/// );
/// ```
///
/// {@category Overlays}
Future<T?> showOneDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool? barrierDismissible,
  bool isAlert = false,
  String? semanticLabel,
  Rect? from,
}) {
  final theme = OneTheme.of(context);
  final place = from ?? OnePressedPlace.now;
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawModalDialogRoute<T>(
      motion: OneMotion.dialog,
      isAlert: isAlert,
      semanticLabel: semanticLabel,
      barrierDismissible: barrierDismissible,
      barrierBuilder: (context, animation) =>
          _Dark(animation: animation, color: theme.colors.scrim),
      builder: (context, details) => OneTheme(
        data: theme,
        child: _Place(
          animation: details.animation,
          from: place,
          child: Builder(builder: builder),
        ),
      ),
    ),
  );
}

// How much of its time a dialog's route has had: the route runs on a spring
// that rests after as long as its motion says.
class _Time extends Curve {
  const _Time();

  // A spring is within a thousandth of its end after this many of its steps.
  static const _rest = 9.2334;

  @override
  double transformInternal(double t) {
    var least = 0.0, most = _rest;
    for (var i = 0; i < 24; i++) {
      final half = (least + most) / 2;
      final way = 1 - (1 + half) * math.exp(-half);
      if (way < t) {
        least = half;
      } else {
        most = half;
      }
    }
    return most / _rest;
  }
}

CurvedAnimation _timeOf(Animation<double> route) => CurvedAnimation(
  parent: route,
  curve: const _Time(),
  reverseCurve: const FlippedCurve(_Time()),
);

// The dark over the page behind a dialog, which comes and goes evenly.
class _Dark extends StatefulWidget {
  const _Dark({required this.animation, required this.color});

  final Animation<double> animation;
  final Color color;

  @override
  State<_Dark> createState() => _DarkState();
}

class _DarkState extends State<_Dark> {
  late CurvedAnimation _time = _timeOf(widget.animation);

  @override
  void didUpdateWidget(_Dark old) {
    super.didUpdateWidget(old);
    if (old.animation == widget.animation) return;
    _time.dispose();
    _time = _timeOf(widget.animation);
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _time,
    builder: (context, _) => ColoredBox(
      color: widget.color.withValues(alpha: widget.color.a * _time.value),
      child: const SizedBox.expand(),
    ),
  );
}

// Where a dialog stands, and how it comes there: it rises a little as it shows.
class _Place extends StatefulWidget {
  const _Place({
    required this.animation,
    required this.from,
    required this.child,
  });

  final Animation<double> animation;
  final Rect? from;
  final Widget child;

  @override
  State<_Place> createState() => _PlaceState();
}

class _PlaceState extends State<_Place> {
  late CurvedAnimation _time, _way;

  @override
  void initState() {
    super.initState();
    _follow();
  }

  void _follow() {
    _time = _timeOf(widget.animation);
    // The dialog is gone long before the page behind it is light again.
    _way = CurvedAnimation(
      parent: _time,
      curve: OneMotion.dialogCurve,
      reverseCurve: const Interval(0.62, 1),
    );
  }

  void _leave() {
    _way.dispose();
    _time.dispose();
  }

  @override
  void didUpdateWidget(_Place old) {
    super.didUpdateWidget(old);
    if (old.animation == widget.animation) return;
    _leave();
    _follow();
  }

  @override
  void dispose() {
    _leave();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = _isWide(context);
    final moves = RawMotionScope.of(context) == RawMotionMode.full;
    final dialog = AnimatedBuilder(
      animation: _way,
      builder: (context, dialog) => Transform.translate(
        offset: Offset(0, moves ? 28 * (1 - _way.value) : 0),
        child: dialog,
      ),
      child: OneFading(opacity: OneShown(_way, _shown), child: widget.child),
    );
    return RawAboveKeyboard(
      child: SafeArea(
        minimum: wide
            ? const EdgeInsets.all(16)
            : const EdgeInsets.fromLTRB(10, 38, 10, 22),
        child: wide
            ? Builder(
                builder: (context) => CustomSingleChildLayout(
                  delegate: OneBeside(widget.from),
                  child: dialog,
                ),
              )
            : Align(alignment: Alignment.bottomCenter, child: dialog),
      ),
    );
  }
}

// All there before it stands, and gone before it is down again.
double _shown(double t) => (t - 0.1) / 0.65;

/// Puts a card under [from], over it where there is no room under it, and in
/// the middle of the window without one. Not exported.
class OneBeside extends SingleChildLayoutDelegate {
  /// Beside [from], a place in the window.
  const OneBeside(this.from, {this.margin = const Offset(16, 16)});

  /// What opened the card.
  final Rect? from;

  /// Where the room the card has begins in the window.
  final Offset margin;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final middle = Offset(
      (size.width - childSize.width) / 2,
      (size.height - childSize.height) / 2,
    );
    final place = from?.shift(-margin);
    if (place == null) return middle;
    final x = place.width > childSize.width + 60
        ? place.right - childSize.width - 10
        : place.center.dx - childSize.width / 2;
    var y = place.bottom + 10;
    if (y + childSize.height > size.height) {
      y = place.top - childSize.height - 10;
    }
    if (y < 0) y = middle.dy;
    return Offset(
      x.clamp(0.0, math.max(0.0, size.width - childSize.width)),
      y.clamp(0.0, math.max(0.0, size.height - childSize.height)),
    );
  }

  @override
  bool shouldRelayout(OneBeside old) => from != old.from;
}
