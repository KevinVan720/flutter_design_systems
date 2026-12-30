import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/effects.dart';
import '../theme/theme.dart';
import 'dressed.dart';
import 'relief.dart';
import 'resting.dart';
import 'stress.dart';
import 'surface.dart';

export 'stress.dart' show kPolariscopeHover, kPolariscopePress;

/// How the theme at [context], or [effects] when given, shows the plastic.
MouldOptics opticsOf(BuildContext context, [PolariscopeEffects? effects]) {
  final theme = PolariscopeTheme.of(context);
  final e = effects ?? theme.effects;
  return MouldOptics(
    lightField: theme.colors.isLight,
    orders: e.orders,
    press: e.press,
    silhouette: e.silhouette,
    devicePixelRatio: MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
    dye: theme.dye.color,
    key: theme.colors.key,
    onKey: theme.colors.onKey,
    danger: theme.colors.danger,
    onDanger: theme.colors.onDanger,
    bands: e.bands,
    bandCap: bandCapOf(theme.colors),
  );
}

/// The component that each pointer presses. Only the innermost one under a
/// pointer gets the press.
final Map<int, Object> _taken = <int, Object>{};

/// The last movement of the mouse, and the component that got it: the innermost
/// one under the mouse.
PointerEvent? _hoverEvent;
Object? _hoverOwner;

/// A piece of plastic whose colours show under a pointer and which has a tint
/// with the keyboard focus.
///
/// Only the innermost piece under a pointer gets the press. With [pressed] null
/// the piece shows a press wherever a pointer touches it. Else it shows one
/// while [pressed] is true.
class Moulding extends StatefulWidget {
  /// A piece with the shape [mould].
  const Moulding({
    super.key,
    required this.mould,
    this.pressed,
    this.focused = false,
    this.marked = false,
    this.typing = false,
    this.focusBox,
    this.enabled = true,
    this.relieve = true,
    this.core,
    this.followsPointer = false,
    this.inset = 0,
    this.insets,
    this.inside,
    this.hovered = false,
    this.hoverAt,
    this.hoverLoads = true,
    this.kind,
    this.effects,
    this.child,
  });

  /// Whether the pointer is over something that belongs to the piece but lies
  /// outside it, such as the label of a checkbox.
  final bool hovered;

  /// Where the colours show then, in the piece's own coordinates; its middle
  /// when null.
  final Offset? hoverAt;

  /// Whether the colours show under a mouse that is over it. Set it to false
  /// for names side by side, such as tabs, where they could look like a
  /// selection.
  final bool hoverLoads;

  /// The space between the edge of the box and the plastic. The pointer counts
  /// in the whole box.
  final double inset;

  /// The space on each side, when the sides differ; [inset] on every side when
  /// null.
  final EdgeInsets? insets;

  /// What is printed on the plastic, below [child].
  final Widget? inside;

  /// Whether it is pressed by a pointer that went down somewhere else, such as
  /// a row that is dragged.
  final bool followsPointer;

  /// The shape and the colour.
  final Mould mould;

  /// Whether it is pressed; when null, it finds that out itself.
  final bool? pressed;

  /// Whether it has the focus. The tint shows only for a focus that came from
  /// the keyboard, or with [typing].
  final bool focused;

  /// Whether Enter chooses this row although the keyboard focus isn't on it. It
  /// then has a fainter tint.
  final bool marked;

  /// Whether text is typed into it. Its focus then always shows.
  final bool typing;

  /// The area that has the focus, for one item of a larger piece; the whole
  /// piece when null.
  final Rect? focusBox;

  /// Whether it answers to a pointer.
  final bool enabled;

  /// Whether the plastic around the letters and icons in it stays clear, so
  /// that they are easy to read.
  final bool relieve;

  /// How far a press spreads, in logical pixels; by the size of the piece when
  /// null.
  final double? core;

  /// The kind of component for [PolariscopeThemeData.merges]: the type of the
  /// widget.
  final Object? kind;

  /// The effects from the component's own style; the theme's when null.
  final PolariscopeEffects? effects;

  /// The content.
  final Widget? child;

  /// How much of the focus tint is over the piece around [context], from 0 to
  /// 1. It is 0 when only one item has the focus.
  static double focusOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_FocusTint>()?.amount ?? 0;

  /// The colour behind the text of the focused item: [ground] with the focus
  /// tint over it.
  static Color focusedItemGround(BuildContext context, Color ground) =>
      polariscopeTintedFace(
        ground,
        opticsOf(context),
        context.dependOnInheritedWidgetOfExactType<_FocusTint>()?.item ?? 0,
        item: true,
      );

  @override
  State<Moulding> createState() => _MouldingState();
}

class _FocusTint extends InheritedWidget {
  const _FocusTint({
    required this.amount,
    required this.item,
    required this.part,
    required this.box,
    required super.child,
  });

  /// How much of the tint is over the whole piece.
  final double amount;

  /// How much of the tint is over one item.
  final double item;

  /// The state of the piece.
  final _MouldingState part;

  /// The area of the focused item; null when the whole piece has the focus.
  final Rect? box;

  @override
  bool updateShouldNotify(_FocusTint oldWidget) =>
      amount != oldWidget.amount ||
      item != oldWidget.item ||
      box != oldWidget.box;
}

/// Builds something printed inside a piece, with how much of the focus tint is
/// over it.
class MouldPrintTint extends StatefulWidget {
  /// Builds it with [builder].
  const MouldPrintTint({super.key, required this.builder});

  /// Builds it. The tint is from 0 to 1.
  final Widget Function(BuildContext context, double tint) builder;

  @override
  State<MouldPrintTint> createState() => _MouldPrintTintState();
}

class _MouldPrintTintState extends State<MouldPrintTint> {
  bool _inBox = false;
  _MouldingState? _part;

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_FocusTint>();
    _part = scope?.part;
    if (scope == null) return widget.builder(context, 0);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
    return widget.builder(context, scope.amount + (_inBox ? scope.item : 0));
  }

  void _check() {
    final part = _part;
    if (!mounted || part == null || !part.mounted) return;
    final scope = context.getInheritedWidgetOfExactType<_FocusTint>();
    final box = scope?.box;
    final mine = context.findRenderObject() as RenderBox?;
    final whole = part.context.findRenderObject() as RenderBox?;
    var inBox = false;
    var inked = false;
    if (mine != null &&
        whole != null &&
        mine.attached &&
        whole.attached &&
        mine.hasSize &&
        whole.hasSize) {
      final at = MatrixUtils.transformRect(
        mine.getTransformTo(whole),
        Offset.zero & mine.size,
      );
      if (box != null) {
        inBox = box.contains(at.center);
        inked = inBox;
      } else {
        // Under the whole part's tint: a print over most of the part (a
        // chosen chip, a printed row) holds its words.
        final area = whole.size.width * whole.size.height;
        inked = area > 0 && at.width * at.height >= area / 2;
      }
    }
    part._inked(this, inked);
    if (inBox != _inBox) setState(() => _inBox = inBox);
  }

  @override
  void dispose() {
    final part = _part;
    if (part != null && part.mounted) part._inked(this, false, later: true);
    super.dispose();
  }
}

class _MouldingState extends State<Moulding>
    with SingleTickerProviderStateMixin {
  late final PolariscopeStress _stress = PolariscopeStress(vsync: this)
    ..addListener(_pressed);

  /// How strongly the piece is pressed, from 0 while a pointer is only over it
  /// to 1 when pressed.
  final ValueNotifier<double> _press = ValueNotifier<double>(0);

  /// Connects the text over the plastic with the plastic.
  final PlasticLink _link = PlasticLink();

  void _pressed() {
    final loads = _stress.loads;
    final force = loads.isEmpty ? 0.0 : loads.first.force;
    _press.value =
        ((force - kPolariscopeHover) / (kPolariscopePress - kPolariscopeHover))
            .clamp(0.0, 1.0);
  }

  late final RawFocusShown _shown = RawFocusShown((_) => _tint());

  // The focus tint: whole while focus shows, a share of it on a marked row.
  void _tint() {
    final quiet = widget.marked && widget.enabled && !_over;
    _stress.setFocus(
      _showsFocus || quiet,
      box: widget.focusBox,
      share: _showsFocus ? 1 : kPolariscopeMark,
    );
  }

  bool get _showsFocus => widget.typing ? widget.focused : _shown.value;
  final Object _id = Object();
  int? _pointer;
  Offset? _down;

  /// Where the pointer that presses it is on the screen.
  Offset? _held;
  Object? _heldId;
  final Set<Object> _inkedPrints = <Object>{};

  /// Called by something printed inside, with whether it is in the area of the
  /// focused item. With [later] true, the piece hears of it after the frame.
  void _inked(Object print, bool inBox, {bool later = false}) {
    if (inBox) {
      _inkedPrints.add(print);
    } else {
      _inkedPrints.remove(print);
    }
    if (!later) {
      _stress.focusInked = _inkedPrints.isNotEmpty;
    } else if (_stress.focusInked != _inkedPrints.isNotEmpty) {
      WidgetsBinding.instance
        ..addPostFrameCallback((_) {
          if (mounted) _stress.focusInked = _inkedPrints.isNotEmpty;
        })
        ..ensureVisualUpdate();
    }
  }

  static const Object _key = #key;

  // The pointer's load: light while a mouse rests on the plastic, risen to a
  // press's where it presses, and back.
  static const Object _point = #point;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stress.motion = PolariscopeTheme.of(context).motion;
    _stress.reduceMotion = rawReduceMotionOf(context);
  }

  static const Object _carried = #carried;

  @override
  void initState() {
    super.initState();
    _stress.beforePaint = _place;
    _shown.onFocusChange(widget.focused);
    if (widget.marked) _tint();
    if (widget.followsPointer) {
      GestureBinding.instance.pointerRouter.addGlobalRoute(_onCarried);
    }
  }

  // Places the held pointer's load where the pointer is over the part as it
  // paints: a list scrolled under the finger, a sheet or a lifted row carried
  // by it, has moved since the pointer's event.
  void _place() {
    final at = _held;
    final id = _heldId;
    if (at == null || id == null || !mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return;
    final local = _local(box.globalToLocal(at));
    _stress.place(id, local);
  }

  // A pointer that went down elsewhere and carries the part: the load goes
  // where it is, every move, and relaxes when it lifts.
  void _onCarried(PointerEvent e) {
    if (!mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return;
    if (e is PointerMoveEvent || e is PointerDownEvent) {
      final at = _local(box.globalToLocal(e.position));
      _held = e.position;
      _heldId = _carried;
      if (_stress.holds(_carried)) {
        _stress.move(_carried, at);
      } else {
        _stress
          ..press(_carried, at, force: kPolariscopePress, core: _pointCore)
          ..release(_point);
      }
    } else if (e is PointerUpEvent || e is PointerCancelEvent) {
      _held = null;
      _stress.release(_carried);
    }
  }

  @override
  void didUpdateWidget(Moulding old) {
    super.didUpdateWidget(old);
    if (widget.focused != old.focused) {
      _shown.onFocusChange(widget.focused);
    }
    if (widget.focusBox != old.focusBox ||
        widget.typing != old.typing ||
        widget.marked != old.marked ||
        widget.enabled != old.enabled) {
      _tint();
    }
    if (widget.hovered != old.hovered ||
        widget.hoverAt != old.hoverAt ||
        widget.hoverLoads != old.hoverLoads) {
      _rest();
    }
    if (widget.pressed != old.pressed) {
      _syncPress();
      // Turned plate mid-press (a ruler, a dial, once a drag is under way):
      // the load goes where the pointer is, and follows it.
      if (widget.pressed == null && _pointer != null && widget.enabled) {
        _pointPress(_down ?? _centre);
      }
    }
    if (!widget.enabled && old.enabled) _stress.releaseAll();
    // A card picked up and put down follows the pointer only while it is held.
    if (widget.followsPointer != old.followsPointer) {
      final router = GestureBinding.instance.pointerRouter;
      if (widget.followsPointer) {
        router.addGlobalRoute(_onCarried);
      } else {
        router.removeGlobalRoute(_onCarried);
        if (_heldId == _carried) _held = null;
        _stress.release(_carried);
      }
    }
  }

  @override
  void dispose() {
    if (widget.followsPointer) {
      GestureBinding.instance.pointerRouter.removeGlobalRoute(_onCarried);
    }
    _taken.removeWhere((_, owner) => owner == _id);
    _shown.dispose();
    _stress.dispose();
    _press.dispose();
    super.dispose();
  }

  EdgeInsets get _insets => widget.insets ?? EdgeInsets.all(widget.inset);

  Size get _size {
    final s = (context.findRenderObject() as RenderBox?)?.size ?? Size.zero;
    final i = _insets;
    return Size(
      math.max(0, s.width - i.horizontal),
      math.max(0, s.height - i.vertical),
    );
  }

  Offset get _centre => _size.center(Offset.zero);

  /// A place in the box in the coordinates of the plastic. A place outside is
  /// moved to the nearest edge.
  Offset _local(Offset inBox) {
    final s = _size;
    final p = inBox - _insets.topLeft;
    return Offset(p.dx.clamp(0.0, s.width), p.dy.clamp(0.0, s.height));
  }

  double get _core {
    final given = widget.core;
    if (given != null) return given;
    final s = _size;
    final m = math.min(s.width, s.height);
    final c = math.max(9.0, math.min(20.0, m * 0.42));
    return s.width * s.height > 60000 ? c * 1.25 : c;
  }

  // The pointer's load at a press's force: the resting load's field, risen.
  void _pointPress(Offset at) {
    _stress.press(_point, at, force: kPolariscopePress, core: _pointCore);
  }

  void _syncPress() {
    final pressed = widget.pressed;
    if (pressed == null) return;
    if (pressed && widget.enabled) {
      final down = _down;
      if (down != null) {
        _pointPress(down);
      } else {
        // A press the part gives without a pointer (the keys): the same
        // field at the centre.
        _stress.press(
          _key,
          widget.focusBox?.center ?? _centre,
          force: kPolariscopePress,
          core: _pointCore,
        );
        _stress.release(_point);
      }
    } else {
      _stress.release(_key);
      _rest();
    }
  }

  void _onDown(PointerDownEvent e) {
    if (!mounted || !widget.enabled || _taken.containsKey(e.pointer)) return;
    _taken[e.pointer] = _id;
    _pointer = e.pointer;
    _down = _local(e.localPosition);
    _held = e.position;
    _heldId = _point;
    if (widget.pressed == null) {
      _pointPress(_down!);
    } else if (widget.pressed!) {
      _syncPress();
    }
  }

  void _onMove(PointerMoveEvent e) {
    if (!mounted || e.pointer != _pointer) return;
    _held = e.position;
    // Where the box is now: a move's own local position keeps the box's
    // place at the press, and a list scrolled under the finger, or a sheet
    // carried by it, has moved since.
    final box = context.findRenderObject() as RenderBox?;
    final at = _local(
      box != null && box.attached
          ? box.globalToLocal(e.position)
          : e.localPosition,
    );
    _down = at;
    if (e.kind == PointerDeviceKind.mouse) _mouseAt = at;
    // A drag carries the pointer's load with it, every frame.
    _stress.move(_point, at);
  }

  void _onUp(PointerEvent e) {
    if (!mounted || e.pointer != _pointer) return;
    _held = null;
    _taken.remove(e.pointer);
    _pointer = null;
    _down = null;
    // Back to the resting load while the mouse stays; a touch lets go.
    if (widget.pressed == null || !widget.pressed!) _rest();
  }

  // The pointer's load's core, resting or pressing: a little narrower than
  // the part's own, and on a plate no wider than a fingertip's (14).
  double get _pointCore =>
      0.85 *
      (widget.pressed == null && widget.core == null
          ? math.min(_core, 14.0)
          : _core);

  // Whether a press holds the pointer's load: a plate under a pointer, a key
  // pressed by one.
  bool get _pressing =>
      _pointer != null && (widget.pressed ?? true) && widget.enabled;

  // Whether the mouse is over the plastic itself, and where.
  bool _over = false;
  Offset? _mouseAt;

  // The pointer's load when no press holds it: light under a mouse on the
  // plastic; where the control hears the mouse and the plastic does not, at
  // [Moulding.hoverAt] or the centre; else none.
  void _rest() {
    if (!mounted) return;
    if (widget.marked) _tint();
    if (_pressing) return;
    final at = _over
        ? _mouseAt
        : (widget.hovered ? (widget.hoverAt ?? _centre) : null);
    if (at != null &&
        widget.hoverLoads &&
        widget.enabled &&
        !_stress.holds(_carried)) {
      _stress.press(_point, at, force: kPolariscopeHover, core: _pointCore);
    } else {
      _stress.release(_point);
    }
  }

  void _onHover(PointerHoverEvent e) {
    if (!mounted || e.kind != PointerDeviceKind.mouse) return;
    final event = e.original ?? e;
    if (identical(event, _hoverEvent) && _hoverOwner != _id) {
      // An inner part took it.
      _over = false;
      _mouseAt = null;
      _rest();
      return;
    }
    _hoverEvent = event;
    _hoverOwner = _id;
    _over = true;
    _mouseAt = _local(e.localPosition);
    _rest();
  }

  void _onExit(PointerExitEvent e) {
    if (!mounted) return;
    _over = false;
    _mouseAt = null;
    _rest();
  }

  @override
  Widget build(BuildContext context) {
    final optics = opticsOf(context, widget.effects);
    // What the part's own style gives the piece this moulding is.
    final piece = DressedPiece.of(context);
    final given = widget.mould;
    final mould = piece?.bands == null && piece?.corner == null
        ? given
        : given.dressed(
            bands: given.bands ?? piece?.bands,
            radius: piece?.corner ?? given.radius,
          );
    final bands = mould.bands ?? widget.effects?.bands;
    // Labels keep a halo of the plastic behind them: under the focus tint
    // of the whole part, the tinted face. A tint over one item's box
    // leaves the other items' halos alone; the focused item relieves its
    // own words to its box (focusedItemGround). A selection print inside
    // pulls back by the whole part's tint.
    Widget? scoped(Widget? content, {required bool relieve}) {
      if (content == null) return null;
      return ListenableBuilder(
        listenable: _stress,
        builder: (context, _) {
          final focus = mould.annealed ? 0.0 : _stress.focus;
          final whole = widget.focusBox == null ? focus : 0.0;
          return _FocusTint(
            amount: whole,
            item: focus - whole,
            part: this,
            box: _stress.focusBox,
            child: relieve
                ? Relief(
                    ground: polariscopeTintedFace(mould.ground, optics, whole),
                    child: content,
                  )
                : content,
          );
        },
      );
    }

    final child = scoped(widget.child, relieve: widget.relieve);
    final apart =
        widget.inset > 0 || widget.insets != null || widget.inside != null;
    final inside = apart ? scoped(widget.inside, relieve: false) : child;
    Widget body = PolariscopeSurface(
      mould: mould,
      optics: optics,
      stress: _stress,
      link: apart ? _link : null,
      kind: widget.kind,
      child: inside,
    );
    if (apart) {
      body = Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: Padding(padding: _insets, child: body),
          ),
          if (child != null) PlasticScope(link: _link, child: child),
        ],
      );
    }
    return Listener(
      onPointerDown: _onDown,
      onPointerMove: _onMove,
      onPointerUp: _onUp,
      onPointerCancel: _onUp,
      behavior: HitTestBehavior.translucent,
      child: MouseRegion(
        onHover: _onHover,
        onExit: _onExit,
        // A part is solid: a press on it is never a press on what lies
        // behind (an overlay's barrier, a page). An opaque: false region
        // reports its subtree as missed, so a tap inside a popover read as
        // outside it.
        child: ReliefPress(
          level: _press,
          banded: bands == null ? null : bands.strength > 0,
          child: DressedPiece.taken(context, body),
        ),
      ),
    );
  }
}
