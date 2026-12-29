import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show kPrimaryButton, kTouchSlop;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:stint_core/stint_core.dart' show StintIsland;

/// What the app tells the page that draws a phone round it (site/tool/phone.js
/// and keyboard.js), as it changes.
abstract interface class PhonePage {
  /// The ink of the status bar: light over a dark app, dark over a light one,
  /// null where the app asks for none.
  void bars(Brightness? ink);

  /// Whether a piece of the app's own stands round the phone's island, so that
  /// the signs beside it make room.
  void island(bool grown);

  /// The text field that has the focus, or null.
  void field(PhoneField? field);

  /// Whether the keyboard comes up or goes, told before it moves.
  void up(bool up);

  /// How far the keyboard has come up, from 0 to [StudyPhone.keyboardHeight].
  /// It is called inside the frame that lays the app out over it, so that both
  /// move together.
  void rise(double height);
}

/// What the keyboard follows of a text field: the [keys] it needs (text,
/// email, url, number, decimal, phone or signs), the name of its return key's
/// [action] (return, search, send, done, next, go, join) and whether the next
/// letter is a capital.
typedef PhoneField = ({String keys, String action, bool capital});

/// The phone that the Stint page draws round the app in a wide window: whether
/// it is there, and what it does to the app.
///
/// The app runs in the phone's [view], which has its safe areas, its corners
/// and its keyboard, and the mouse counts as a finger: it presses, drags and swipes,
/// and never hovers. Its cursor still says what can be pressed. The page draws the
/// phone and the keys and sends the keys pressed ([type]). Nothing here needs the
/// web, so the tests run anywhere.
class StudyPhone extends ChangeNotifier {
  /// A phone as the address asks for it: phone (1, 0) and keyboard (1 where it
  /// is up, none where the reader has one of their own and this one stays away).
  StudyPhone(Map<String, String> p, this.page)
    : _on = p['phone'] == '1',
      _keys = p['keyboard'] != 'none',
      _up = p['phone'] == '1' && p['keyboard'] == '1' {
    final dispatcher = WidgetsBinding.instance.platformDispatcher;
    final handle = dispatcher.onPointerDataPacket;
    _pointers = handle;
    dispatcher.onPointerDataPacket = (packet) {
      handle?.call(_finger.of(packet, on: _on));
      _point();
    };
  }

  /// The status bar's height, with the island in it.
  static const safeTop = 62.0;

  /// The room the home bar keeps free.
  static const safeFoot = 34.0;

  /// The radius of the screen's corners.
  static const corner = 62.0;

  /// The keyboard's height, the home bar's room included.
  static const keyboardHeight = 328.0;

  /// Where the island stands.
  static const island = Rect.fromLTWH(138, 14, 126, 37);

  /// The page that draws the phone.
  final PhonePage page;

  /// The window the app is drawn in: the browser's, with the phone's safe areas
  /// and keyboard while the phone is on. An app reads them from here or from
  /// the MediaQuery made of it, and hears of a change as it does on a phone.
  late final ui.FlutterView view = _PhoneView(
    WidgetsBinding.instance.platformDispatcher.implicitView!,
    this,
  );

  bool _on, _keys, _up;
  final _finger = _Finger();
  var _cursors = MouseCursorManager(SystemMouseCursors.basic);
  late final ui.PointerDataPacketCallback? _pointers;
  void Function(String key)? _typed;
  var _held = false;
  var _risen = 0.0;

  /// How far the keyboard has come up.
  void _rise(double height) {
    _risen = height;
    _resized();
    page.rise(height);
  }

  /// Shows the cursor of what the mouse is over. Flutter does so for a mouse it
  /// knows of, and it knows of none while the mouse is a finger. A press keeps
  /// the cursor it began with.
  void _point() {
    final mouse = _finger.mouse;
    if (!_on || mouse == null || _finger.down) return;
    final under = HitTestResult();
    if (mouse.change != ui.PointerChange.remove) {
      RendererBinding.instance.hitTestInView(
        under,
        Offset(mouse.physicalX, mouse.physicalY) / view.devicePixelRatio,
        mouse.viewId,
      );
    }
    _cursors.handleDeviceCursorUpdate(mouse.device, null, [
      for (final HitTestEntry(:target) in under.path)
        if (target case final MouseTrackerAnnotation part) part.cursor,
    ]);
  }

  void _resized() =>
      WidgetsBinding.instance.platformDispatcher.onMetricsChanged?.call();

  /// Whether the app is shown on the phone.
  bool get on => _on;

  /// Whether the keyboard is up, or on its way. A text field that takes the
  /// focus brings it up, one that lets go takes it down, and the page's switch
  /// does either.
  bool get up => _up;

  void _raise(bool up) {
    final next = up && _on && _keys;
    if (next == _up) return;
    _up = next;
    page.up(next);
  }

  /// Whether the browser's focus is on the page's keys, as when they are
  /// reached with Tab: the field then stays the one they type in.
  bool get held => _held;
  set held(bool value) {
    if (value == _held) return;
    _held = value;
    notifyListeners();
  }

  /// Takes phone and keyboard from the page's settings.
  void apply(Map<String, String> p) {
    final on = p.containsKey('phone') ? p['phone'] == '1' : _on;
    final keyboard = p['keyboard'];
    final keys = keyboard == null ? _keys : keyboard != 'none';
    // The app comes to the phone with the keyboard down.
    final up = _on && (keyboard == null ? _up : keyboard == '1');
    if (on == _on && keys == _keys && up == _up) return;
    if (on && !_on) {
      if (_finger.leave() case final gone?) _pointers?.call(gone);
      // Flutter has shown others since.
      _cursors = MouseCursorManager(SystemMouseCursors.basic);
    }
    _on = on;
    _keys = keys;
    _raise(up);
    _resized();
    notifyListeners();
  }

  /// Types [key], pressed on the page's keyboard, into the field: a character,
  /// or delete or return.
  void type(String key) => _typed?.call(key);
}

/// The browser's window as the phone's.
class _PhoneView implements ui.FlutterView {
  _PhoneView(this._window, this._phone);

  final ui.FlutterView _window;
  final StudyPhone _phone;

  ui.ViewPadding _room({double top = 0, double foot = 0}) =>
      _Room(top * devicePixelRatio, foot * devicePixelRatio);

  @override
  ui.ViewPadding get viewPadding => _phone.on
      ? _room(top: StudyPhone.safeTop, foot: StudyPhone.safeFoot)
      : _window.viewPadding;

  @override
  ui.ViewPadding get viewInsets =>
      _phone.on ? _room(foot: _phone._risen) : _window.viewInsets;

  @override
  ui.ViewPadding get padding => _phone.on
      ? _room(
          top: StudyPhone.safeTop,
          foot: math.max(0, StudyPhone.safeFoot - _phone._risen),
        )
      : _window.padding;

  @override
  int get viewId => _window.viewId;

  @override
  ui.PlatformDispatcher get platformDispatcher => _window.platformDispatcher;

  @override
  ui.Display get display => _window.display;

  @override
  double get devicePixelRatio => _window.devicePixelRatio;

  @override
  ui.ViewConstraints get physicalConstraints => _window.physicalConstraints;

  @override
  Size get physicalSize => _window.physicalSize;

  @override
  ui.ViewPadding get systemGestureInsets => _window.systemGestureInsets;

  @override
  ui.GestureSettings get gestureSettings => _window.gestureSettings;

  @override
  List<ui.DisplayFeature> get displayFeatures => _window.displayFeatures;

  @override
  ui.DisplayCornerRadii? get displayCornerRadii {
    if (!_phone.on) return _window.displayCornerRadii;
    final corner = StudyPhone.corner * devicePixelRatio;
    return ui.DisplayCornerRadii(
      topLeft: corner,
      topRight: corner,
      bottomRight: corner,
      bottomLeft: corner,
    );
  }

  @override
  void render(ui.Scene scene, {Size? size}) =>
      _window.render(scene, size: size);

  @override
  void updateSemantics(ui.SemanticsUpdate update) =>
      _window.updateSemantics(update);
}

class _Room implements ui.ViewPadding {
  const _Room(this.top, this.bottom);

  @override
  final double top, bottom;

  @override
  double get left => 0;

  @override
  double get right => 0;
}

/// Hands Flutter the mouse as a finger: it is there only while it presses.
/// Wheels and real fingers pass as they are.
class _Finger {
  /// The mouse as it last hovered over the app, before it was a finger.
  ui.PointerData? _hover;

  /// Where the mouse is.
  ui.PointerData? mouse;

  /// Whether it presses.
  bool down = false;

  ui.PointerDataPacket of(ui.PointerDataPacket packet, {required bool on}) {
    for (final d in packet.data) {
      if (d.kind == ui.PointerDeviceKind.mouse) mouse = d;
    }
    // A press that began on the phone ends as a finger's.
    if (!on && !down) {
      for (final d in packet.data) {
        if (d.kind == ui.PointerDeviceKind.mouse) {
          _hover = d.change == ui.PointerChange.remove ? null : d;
        }
      }
      return packet;
    }
    return ui.PointerDataPacket(
      data: [
        for (final d in packet.data)
          if (d.kind != ui.PointerDeviceKind.mouse ||
              (d.signalKind ?? ui.PointerSignalKind.none) !=
                  ui.PointerSignalKind.none)
            d
          else
            ..._touches(d),
      ],
    );
  }

  /// Takes the mouse out of the app, so that nothing stays lit under it.
  ui.PointerDataPacket? leave() {
    final last = _hover;
    _hover = null;
    if (last == null) return null;
    return ui.PointerDataPacket(
      data: [_copy(last, ui.PointerChange.remove, last.kind, 0)],
    );
  }

  List<ui.PointerData> _touches(ui.PointerData d) {
    ui.PointerData finger(ui.PointerChange change, [int buttons = 0]) =>
        _copy(d, change, ui.PointerDeviceKind.touch, buttons);
    switch (d.change) {
      case ui.PointerChange.down when d.buttons & kPrimaryButton != 0:
        down = true;
        return [
          finger(ui.PointerChange.add),
          finger(ui.PointerChange.down, kPrimaryButton),
        ];
      case ui.PointerChange.move when down:
        return [finger(ui.PointerChange.move, kPrimaryButton)];
      case ui.PointerChange.up || ui.PointerChange.cancel when down:
        down = false;
        return [finger(d.change), finger(ui.PointerChange.remove)];
      default:
        return const [];
    }
  }

  static ui.PointerData _copy(
    ui.PointerData d,
    ui.PointerChange change,
    ui.PointerDeviceKind kind,
    int buttons,
  ) => ui.PointerData(
    viewId: d.viewId,
    timeStamp: d.timeStamp,
    change: change,
    kind: kind,
    device: d.device,
    pointerIdentifier: d.pointerIdentifier,
    physicalX: d.physicalX,
    physicalY: d.physicalY,
    physicalDeltaX: change == ui.PointerChange.move ? d.physicalDeltaX : 0,
    physicalDeltaY: change == ui.PointerChange.move ? d.physicalDeltaY : 0,
    buttons: buttons,
    pressure: buttons == 0 ? 0 : 1,
    pressureMax: 1,
  );
}

/// The app on the [phone], or as it is while there is none: the tree is the
/// same, so that the app keeps its state as the phone comes and goes.
///
/// It stands in the phone's [StudyPhone.view], and hears of the phone's island
/// ([StintIsland]). The platform isn't its to say: the page's device does.
class PhoneFrame extends StatefulWidget {
  /// Shows [child] on [phone].
  const PhoneFrame({super.key, required this.phone, required this.child});

  /// The phone.
  final StudyPhone phone;

  /// The app.
  final Widget child;

  @override
  State<PhoneFrame> createState() => _PhoneFrameState();
}

class _PhoneFrameState extends State<PhoneFrame>
    with SingleTickerProviderStateMixin {
  /// How long the keyboard takes to come up or go.
  static const _glide = Duration(milliseconds: 383);

  /// How long a field may be without the focus before the keyboard goes: the
  /// time another field takes to have it.
  static const _patience = Duration(milliseconds: 50);

  /// How long after a field took the focus the app may still be moving for the
  /// keyboard.
  static const _unrest = Duration(milliseconds: 500);

  final _screen = GlobalKey();
  late final _rise = AnimationController(
    vsync: this,
    duration: _glide,
    // MediaQuery says whether to glide: the page's own setting counts too.
    animationBehavior: AnimationBehavior.preserve,
  )..addListener(_rose);

  EditableTextState? _field;
  FocusNode? _node;
  Offset? _pressed;
  TextEditingController? _text;
  PhoneField? _told;
  Brightness? _ink;
  var _inkTold = false;
  var _fingers = 0;
  Timer? _going;
  Timer? _moving;

  StudyPhone get _phone => widget.phone;

  @override
  void initState() {
    super.initState();
    _phone
      .._typed = _type
      ..addListener(_phoneChanged);
    FocusManager.instance.addListener(_focusMoved);
    WidgetsBinding.instance.pointerRouter.addGlobalRoute(_pointer);
    if (_phone.up) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_phone.up) return;
        _phone.page.up(true);
        _rise.value = 1;
      });
    }
    WidgetsBinding.instance.addPersistentFrameCallback((_) {
      _readBars();
      // What is under the mouse may be another part now.
      if (mounted) _phone._point();
    });
  }

  @override
  void dispose() {
    _phone
      .._typed = null
      ..removeListener(_phoneChanged);
    FocusManager.instance.removeListener(_focusMoved);
    WidgetsBinding.instance.pointerRouter.removeGlobalRoute(_pointer);
    _going?.cancel();
    _moving?.cancel();
    _text?.removeListener(_tellField);
    _rise.dispose();
    super.dispose();
  }

  void _phoneChanged() {
    setState(() {});
    // The page forgot the last phone's news with it.
    _inkTold = false;
    _told = null;
    _tellField();
    _focusMoved();
    _move();
  }

  // The field.

  /// The field that has the focus and can be typed in.
  static EditableTextState? _focused() {
    final context = FocusManager.instance.primaryFocus?.context;
    if (context == null || !context.mounted) return null;
    final field = context.findAncestorStateOfType<EditableTextState>();
    return field == null ||
            field.widget.readOnly ||
            field.widget.focusNode != FocusManager.instance.primaryFocus
        ? null
        : field;
  }

  void _pointer(PointerEvent event) {
    if (event is PointerDownEvent) {
      _fingers++;
      _pressed = !_phone.up && _onField(event) ? event.position : null;
    }
    if (event is PointerUpEvent || event is PointerCancelEvent) {
      _fingers = math.max(0, _fingers - 1);
      if (_fingers == 0) _focusMoved();
      // Switched off, the keyboard is back with a press on its field.
      if (_pressed case final from?
          when event is PointerUpEvent &&
              (event.position - from).distance < kTouchSlop) {
        _phone._raise(true);
        _move();
      }
      _pressed = null;
    }
  }

  /// Whether [press] is on the field that has the focus, the room round its
  /// words included.
  bool _onField(PointerDownEvent press) {
    final field = _field;
    if (field == null || !field.mounted) return false;
    final under = HitTestResult();
    RendererBinding.instance.hitTestInView(under, press.position, press.viewId);
    final hit = {for (final HitTestEntry(:target) in under.path) target};
    for (
      var part = field.context.findRenderObject();
      part != null;
      part = part.parent
    ) {
      if (part is RenderTapRegion &&
          part.groupId == EditableText &&
          hit.contains(part)) {
        return true;
      }
    }
    return false;
  }

  /// A field that has the focus is taken at once. One that lost it is let go a
  /// moment later and never under a finger: a press beside the field takes its
  /// focus as it goes down, and the button it is on must not move away with the
  /// keyboard, nor the keyboard go for the time it takes to press another field.
  void _focusMoved() {
    final field = _focused();
    if (field != null) {
      _going?.cancel();
      _going = null;
      if (field != _field) _take(field);
    } else if (_field != null && _fingers == 0 && !_phone.held) {
      final dropped = _dropped;
      _going ??= Timer(_patience, () {
        _going = null;
        if (!mounted || _fingers > 0 || _phone.held) return;
        if (_focused() != null) return;
        if (dropped && (_field?.mounted ?? false)) {
          _field!.widget.focusNode.requestFocus();
        } else {
          _take(null);
        }
      });
    }
  }

  /// Whether the browser, and not the visitor, took the focus from the field.
  /// For a screen reader each field is an element of the page. An app that lays
  /// itself out anew as the keyboard comes moves that element, and the browser
  /// then takes the focus from it. The field has it back after [_patience],
  /// once the element has been told that it lost it.
  bool get _dropped =>
      SemanticsBinding.instance.semanticsEnabled &&
      (_moving?.isActive ?? false) &&
      _phone.up &&
      FocusManager.instance.primaryFocus is FocusScopeNode;

  void _take(EditableTextState? field) {
    _moving?.cancel();
    _moving = field == null ? null : Timer(_unrest, () {});
    _text?.removeListener(_tellField);
    _field = field;
    _text = field?.widget.controller?..addListener(_tellField);
    _tellField();
    // An app that lays itself out anew may build the same field again.
    final node = field?.widget.focusNode;
    if (node != _node) {
      _node = node;
      _phone._raise(node != null);
    }
    _move();
  }

  void _tellField() {
    final field = _field;
    final next = field == null || !field.mounted
        ? null
        : (
            keys: _keys(field.widget.keyboardType),
            action: _action(field.widget),
            capital: _capital(
              field.widget.textCapitalization,
              field.textEditingValue,
            ),
          );
    if (next == _told) return;
    _told = next;
    if (_phone.on) _phone.page.field(next);
  }

  static String _keys(TextInputType type) => switch (type) {
    TextInputType.emailAddress => 'email',
    TextInputType.url => 'url',
    TextInputType.phone => 'phone',
    TextInputType.datetime => 'signs',
    _ when type.index == TextInputType.number.index =>
      type.decimal ?? false ? 'decimal' : 'number',
    _ => 'text',
  };

  static TextInputAction _returns(EditableText field) =>
      field.textInputAction ??
      (field.maxLines == 1 ? TextInputAction.done : TextInputAction.newline);

  static String _action(EditableText field) => switch (_returns(field)) {
    TextInputAction.search => 'search',
    TextInputAction.send => 'send',
    TextInputAction.next => 'next',
    TextInputAction.go => 'go',
    TextInputAction.join => 'join',
    TextInputAction.done => 'done',
    _ => 'return',
  };

  static bool _capital(TextCapitalization mode, TextEditingValue value) {
    final end = value.selection.isValid
        ? value.selection.start
        : value.text.length;
    final before = value.text.substring(0, end);
    return switch (mode) {
      TextCapitalization.none => false,
      TextCapitalization.characters => true,
      TextCapitalization.words =>
        before.isEmpty || RegExp(r'\s$').hasMatch(before),
      TextCapitalization.sentences =>
        before.trim().isEmpty || RegExp(r'([.!?؟]\s+|\n)$').hasMatch(before),
    };
  }

  /// Types as the phone's own keyboard would: the field's formatters and its
  /// onChanged hear it, and return is the field's own action.
  void _type(String key) {
    final field = _field;
    if (field == null || !field.mounted) return;
    final value = field.textEditingValue;
    final at = value.selection.isValid
        ? value.selection
        : TextSelection.collapsed(offset: value.text.length);
    void put(int start, String text) => field.userUpdateTextEditingValue(
      TextEditingValue(
        text: value.text.replaceRange(start, at.end, text),
        selection: TextSelection.collapsed(offset: start + text.length),
      ),
      SelectionChangedCause.keyboard,
    );
    switch (key) {
      case 'delete':
        final before = value.text.substring(0, at.start).characters;
        if (!at.isCollapsed) {
          put(at.start, '');
        } else if (before.isNotEmpty) {
          put(at.start - before.last.length, '');
        }
      case 'return':
        final action = _returns(field.widget);
        if (action == TextInputAction.newline && field.widget.maxLines != 1) {
          put(at.start, '\n');
        } else {
          field.performAction(action);
          // Reached from the page's keys, the field has no focus to lose.
          if (_phone.held && _focused() == null) _take(null);
        }
      default:
        put(at.start, key);
    }
  }

  // The keyboard.

  void _move() {
    final to = _phone.up ? 1.0 : 0.0;
    if (_rise.value == to && !_rise.isAnimating) return;
    if (!_phone.on || MediaQuery.disableAnimationsOf(context)) {
      _rise.value = to;
    } else {
      _rise.animateTo(to, curve: const _Settle()).ignore();
    }
  }

  void _rose() => _phone._rise(_rise.value * StudyPhone.keyboardHeight);

  // The bars.

  /// The colour the app asks for the status bar in, read where Flutter reads
  /// it for the system (RenderView): at the middle of the top.
  void _readBars() {
    if (!mounted || !_phone.on) return;
    final screen = _screen.currentContext?.findRenderObject();
    if (screen is! _RenderScreen || !screen.hasSize) return;
    final style = screen.styleAt(
      Offset(screen.size.width / 2, StudyPhone.safeTop / 2),
    );
    final ink = switch (style?.statusBarBrightness) {
      Brightness.dark => Brightness.light,
      Brightness.light => Brightness.dark,
      null => style?.statusBarIconBrightness,
    };
    if (_inkTold && ink == _ink) return;
    _inkTold = true;
    _ink = ink;
    _phone.page.bars(ink);
  }

  @override
  Widget build(BuildContext context) => StintIsland(
    place: _phone.on ? StudyPhone.island : null,
    onGrown: _phone.page.island,
    child: _Screen(key: _screen, child: widget.child),
  );
}

/// How the keyboard comes and goes: a spring that starts at once and settles
/// without swinging over.
class _Settle extends Curve {
  const _Settle();

  @override
  double transformInternal(double t) {
    double rest(double t) => (1 + 9 * t) * math.exp(-9 * t);
    // The last thousandth, so that the curve ends where it should.
    return 1 - rest(t) + rest(1) * t;
  }
}

class _Screen extends SingleChildRenderObjectWidget {
  const _Screen({super.key, super.child});

  @override
  _RenderScreen createRenderObject(BuildContext context) => _RenderScreen();
}

/// The app in a layer of its own, in which the style of the status bar can be
/// looked up.
class _RenderScreen extends RenderProxyBox {
  @override
  bool get isRepaintBoundary => true;

  SystemUiOverlayStyle? styleAt(Offset point) => switch (layer) {
    final OffsetLayer screen => screen.find<SystemUiOverlayStyle>(
      screen.offset + point,
    ),
    _ => null,
  };
}
