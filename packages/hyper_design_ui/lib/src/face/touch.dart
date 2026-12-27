import 'package:flutter/widgets.dart';

/// Where the pointer is over a part, for a card that tilts toward it.
///
/// The parts of this package bring their own. A part of an app's own puts one
/// round its face, inside its `RawButton`:
///
/// ```dart
/// RawButton(
///   onPressed: open,
///   builder: (context, states, _) => HyperTouch(
///     child: HyperSurface(face: face, states: states, child: words),
///   ),
/// )
/// ```
///
/// {@category Surfaces}
class HyperTouch extends StatefulWidget {
  /// Follows the pointer over [child].
  const HyperTouch({super.key, required this.child});

  /// The part's face.
  final Widget child;

  /// The pointer over the part round [context], or null outside one.
  static HyperPointer? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TouchScope>()?.pointer;

  @override
  State<HyperTouch> createState() => _HyperTouchState();
}

/// A pointer over a part, in the view's coordinates.
///
/// {@category Surfaces}
class HyperPointer extends ChangeNotifier {
  /// Where it is, or was last; null until one has been over the part.
  Offset? get position => _position;
  Offset? _position;

  /// Whether it is down.
  bool get isDown => _down;
  bool _down = false;

  void _move(Offset position, {bool? down}) {
    final next = down ?? _down;
    if (position == _position && next == _down) return;
    _position = position;
    _down = next;
    notifyListeners();
  }
}

class _HyperTouchState extends State<HyperTouch> {
  final HyperPointer _pointer = HyperPointer();

  @override
  void dispose() {
    _pointer.dispose();
    super.dispose();
  }

  // A part that a press takes away (a row picked up, a card closed) still
  // hears the rest of that press.
  void _follow(PointerEvent event, {bool? down}) {
    if (mounted) _pointer._move(event.position, down: down);
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerHover: _follow,
    onPointerDown: (event) => _follow(event, down: true),
    onPointerMove: _follow,
    onPointerUp: (event) => _follow(event, down: false),
    onPointerCancel: (event) => _follow(event, down: false),
    child: _TouchScope(pointer: _pointer, child: widget.child),
  );
}

class _TouchScope extends InheritedWidget {
  const _TouchScope({required this.pointer, required super.child});

  final HyperPointer pointer;

  @override
  bool updateShouldNotify(_TouchScope old) => pointer != old.pointer;
}
