import 'package:flutter/widgets.dart';

/// Where the pointer is over a part, for the light of every piece in it: a
/// row's box is lit by a pointer on the row's words.
///
/// The parts of this package bring their own. A part of an app's own puts one
/// round its face, inside its `RawButton`:
///
/// ```dart
/// RawButton(
///   onPressed: open,
///   builder: (context, states, _) => AuroraTouch(
///     child: AuroraSurface(face: face, states: states, child: words),
///   ),
/// )
/// ```
///
/// {@category Light}
class AuroraTouch extends StatefulWidget {
  /// Follows the pointer over [child].
  const AuroraTouch({super.key, required this.child});

  /// The part's face.
  final Widget child;

  /// The pointer over the part round [context], or null outside one.
  static AuroraPointer? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TouchScope>()?.pointer;

  @override
  State<AuroraTouch> createState() => _AuroraTouchState();
}

/// A pointer over a part, in the view's coordinates.
///
/// {@category Light}
class AuroraPointer extends ChangeNotifier {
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

class _AuroraTouchState extends State<AuroraTouch> {
  final AuroraPointer _pointer = AuroraPointer();

  @override
  void dispose() {
    _pointer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerHover: (e) => _pointer._move(e.position),
    onPointerDown: (e) => _pointer._move(e.position, down: true),
    onPointerMove: (e) => _pointer._move(e.position),
    onPointerUp: (e) => _pointer._move(e.position, down: false),
    onPointerCancel: (e) => _pointer._move(e.position, down: false),
    child: _TouchScope(pointer: _pointer, child: widget.child),
  );
}

class _TouchScope extends InheritedWidget {
  const _TouchScope({required this.pointer, required super.child});

  final AuroraPointer pointer;

  @override
  bool updateShouldNotify(_TouchScope old) => pointer != old.pointer;
}
