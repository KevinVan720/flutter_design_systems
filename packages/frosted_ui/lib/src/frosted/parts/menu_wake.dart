import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Whether a key or the pointer was used last, so that a menu knows how it was
/// opened. For Frosted's own components.
abstract final class FrostedLastInput {
  static bool _keyed = false;
  static bool _watching = false;

  /// The number of keys pressed since [watch].
  static final ValueListenable<int> keys = _keys;
  static final _KeyCount _keys = _KeyCount();

  /// Whether the last input was a key.
  static bool get keyed => _keyed;

  /// Begins to listen. Call it when a control with a menu is built.
  static void watch() {
    HardwareKeyboard.instance
      ..removeHandler(_key)
      ..addHandler(_key);
    if (_watching) return;
    _watching = true;
    GestureBinding.instance.pointerRouter.addGlobalRoute(_pointer);
  }

  static bool _key(KeyEvent event) {
    if (event is KeyDownEvent) {
      _keyed = true;
      _keys.count();
    }
    return false;
  }

  static void _pointer(PointerEvent event) {
    if (event is PointerDownEvent || event is PointerHoverEvent) {
      _keyed = false;
    }
  }
}

/// The number of pressed keys. It isn't a [ChangeNotifier], because it lives as
/// long as the app and a test for leaks would report it.
class _KeyCount implements ValueListenable<int> {
  final List<VoidCallback> _listeners = [];
  int _value = 0;

  @override
  int get value => _value;

  void count() {
    _value++;
    for (final listener in List.of(_listeners)) {
      if (_listeners.contains(listener)) listener();
    }
  }

  @override
  void addListener(VoidCallback listener) => _listeners.add(listener);

  @override
  void removeListener(VoidCallback listener) => _listeners.remove(listener);
}

/// A menu that shows none of its rows as focused until a key is pressed or the
/// pointer moves, unless a key opened it. The first press of the down key then
/// shows the first row. For Frosted's own components.
class FrostedMenuWake extends StatefulWidget {
  /// A menu with [child].
  const FrostedMenuWake({required this.child, super.key});

  /// The rows.
  final Widget child;

  /// Whether the rows of the menu round [context] may show the focus; null
  /// outside of one.
  static bool? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Awake>()?.awake;

  @override
  State<FrostedMenuWake> createState() => _FrostedMenuWakeState();
}

class _FrostedMenuWakeState extends State<FrostedMenuWake> {
  late bool _awake = FrostedLastInput.keyed;
  // The key count when a key woke the menu: that key lights, not moves.
  int? _wokenBy;

  @override
  void initState() {
    super.initState();
    FrostedLastInput.keys.addListener(_wake);
  }

  @override
  void dispose() {
    FrostedLastInput.keys.removeListener(_wake);
    super.dispose();
  }

  void _wake() {
    if (_awake || !mounted) return;
    _wokenBy = FrostedLastInput.keys.value;
    setState(() => _awake = true);
  }

  void _point() {
    _wokenBy = null;
    _wake();
    _wokenBy = null;
  }

  // Read before ui_core's arrows, which stand above the menu's rows.
  KeyEventResult _key(FocusNode node, KeyEvent event) =>
      event is KeyDownEvent &&
          event.logicalKey == LogicalKeyboardKey.arrowDown &&
          _wokenBy == FrostedLastInput.keys.value
      ? KeyEventResult.handled
      : KeyEventResult.ignored;

  // A MouseRegion, not a Listener: the web delivers its hover as surely as
  // a row's own.
  @override
  Widget build(BuildContext context) => MouseRegion(
    opaque: false,
    // Not a finger's hover: the web sends one as a finger lifts, and no
    // exit follows it.
    onHover: (e) {
      if (e.kind != PointerDeviceKind.touch) _point();
    },
    child: Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _key,
      child: _Awake(awake: _awake, child: widget.child),
    ),
  );
}

class _Awake extends InheritedWidget {
  const _Awake({required this.awake, required super.child});

  final bool awake;

  @override
  bool updateShouldNotify(_Awake old) => awake != old.awake;
}
