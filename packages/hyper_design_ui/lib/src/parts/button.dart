import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

enum _Kind { neutral, primary, text }

/// How large a [HyperButton] is.
///
/// {@category Actions}
enum HyperButtonSize {
  /// 50 high: the buttons at the foot of a page, a form or a dialog.
  large(50, 20, 58, 16, 20),

  /// A pill, 36 high: a button at the top of a page.
  medium(36, 19, 82, 18, 20),

  /// A pill, 32 high: a button in a row.
  small(32, 14, 0, 16, 18);

  const HyperButtonSize(
    this.height,
    this._room,
    this._least,
    this._radius,
    this._icon,
  );

  /// How high it is at the standard density.
  final double height;

  final double _room, _least, _radius, _icon;
}

/// A button: a grey face with its words in the middle.
///
/// [HyperButton.primary] is the page's main action, in the accent.
/// [HyperButton.text] is words in the accent without a face. While [loading]
/// is true a ring turns in it, the button keeps its width and its focus, and a
/// press does nothing.
///
/// ```dart
/// HyperButton.primary(
///   icon: const HyperIcon(HyperIcons.add),
///   onPressed: addTask,
///   child: const Text('New task'),
/// )
/// ```
///
/// {@category Actions}
class HyperButton extends StatelessWidget {
  /// A grey button.
  const HyperButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.size = HyperButtonSize.large,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.neutral;

  /// The main action, in the accent.
  const HyperButton.primary({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.size = HyperButtonSize.large,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.primary;

  /// Words alone, with a face under a pointer, a press or the keyboard.
  const HyperButton.text({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.size = HyperButtonSize.large,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.text;

  final _Kind _kind;

  /// Called on a press; null turns the button off.
  final VoidCallback? onPressed;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// The words.
  final Widget child;

  /// An icon before them.
  final Widget? icon;

  /// Whether it destroys something: red words, or a red face on the main
  /// action.
  final bool isDestructiveAction;

  /// Whether its work goes on.
  final bool loading;

  /// How large it is.
  final HyperButtonSize size;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What a screen reader reads instead of the text.
  final String? semanticLabel;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [HyperThemeData.buttonStyle]: the feel, the face, the
  /// words, the icon, the corner, the padding, the least size and the cursor.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HyperTheme.of(context);
    final layers = [
      style,
      _kind == _Kind.text
          ? hyperBoxlessStyle(theme.buttonStyle)
          : theme.buttonStyle,
    ];
    final press = onPressed;
    return RawButton(
      onPressed: press == null ? null : (loading ? () {} : press),
      onLongPress: loading ? null : onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      semanticValue: loading
          ? RawWidgetsLocalizations.of(context).loadingLabel
          : null,
      statesController: statesController,
      mouseCursor: HyperPart.cursor(layers, enabled: press != null),
      builder: (context, states, _) {
        final part = HyperPart(context, layers, states);
        final c = part.colors;
        final red = isDestructiveAction && _kind != _Kind.primary;
        final Color ink;
        switch (_kind) {
          case _Kind.primary:
            ink = part.isDisabled
                ? part.onAccent.withValues(alpha: c.isDark ? 0.35 : 0.85)
                : part.look.foregroundColor ?? part.onAccent;
          case _Kind.neutral:
            ink = part.ink(red ? c.danger : c.buttonInk);
          case _Kind.text:
            ink = part.ink(red ? c.danger : part.accent);
        }
        final least = part.look.minimumSize;
        final height = part.height(size.height);
        final type = size == HyperButtonSize.small
            ? theme.textTheme.control
            : theme.textTheme.label;
        final glyph = loading && icon != null
            ? HyperTurning(color: ink, size: size._icon)
            : icon;
        Widget words = glyph == null
            ? child
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  glyph,
                  const SizedBox(width: 8),
                  Flexible(child: child),
                ],
              );
        if (loading && icon == null) {
          // The words keep their room, so the button keeps its width.
          words = Stack(
            alignment: Alignment.center,
            children: [
              Opacity(opacity: 0, alwaysIncludeSemantics: true, child: words),
              HyperTurning(color: ink, size: size._icon),
            ],
          );
        }
        return HyperPressable(
          child: part.surface(
            HyperToolbarScope.faceOf(context, _face(part)),
            wash: _kind == _Kind.primary ? const Color(0xFF000000) : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth:
                    least?.width ?? (_kind == _Kind.text ? 0 : size._least),
                minHeight: least?.height ?? height,
              ),
              child: Padding(
                padding: part.padding(
                  EdgeInsets.symmetric(
                    horizontal: _kind == _Kind.text
                        ? size._room * 0.6
                        : size._room,
                    vertical: 5,
                  ),
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: hyperWords(
                    words,
                    style: part.text(type, ink).copyWith(color: ink),
                    icon: part.look.iconColor ?? ink,
                    iconSize: part.look.iconSize ?? size._icon,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  HyperFace _face(HyperPart part) {
    final c = part.colors;
    final radius = size._radius;
    final smooth = size == HyperButtonSize.large ? HyperFace.soft : 0.0;
    switch (_kind) {
      case _Kind.primary:
        return hyperAccentFace(
          part,
          radius: radius,
          smooth: smooth,
          color: isDestructiveAction ? c.danger : null,
        );
      case _Kind.neutral:
        return HyperFace(
          fill: part.ground.buttonColor(c),
          radius: radius,
          smooth: smooth,
        );
      case _Kind.text:
        return HyperFace(
          fill: c.card.withValues(alpha: 0),
          radius: radius,
          smooth: smooth,
        );
    }
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<_Kind>('kind', _kind))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(EnumProperty<HyperButtonSize>('size', size))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// The face of what is on or acts first: the accent, or [color]. Not exported.
HyperFace hyperAccentFace(
  HyperPart part, {
  required double radius,
  double smooth = 0,
  Color? color,
}) {
  final fill = color ?? part.accent;
  return HyperFace(
    fill: part.isDisabled ? part.colors.fade(fill) : fill,
    radius: radius,
    smooth: smooth,
  );
}

/// A round button that holds one icon, 44 wide.
///
/// With [isSelected] it is a toggle, in the accent while it is on.
/// [HyperIconButton.primary] is a main action (send, add) and
/// [HyperIconButton.plain] shows no face until it is used, as in a bar or a
/// row.
///
/// ```dart
/// HyperIconButton(
///   icon: const HyperIcon(HyperIcons.edit),
///   semanticLabel: 'Edit',
///   onPressed: edit,
/// )
/// ```
///
/// {@category Actions}
class HyperIconButton extends StatelessWidget {
  /// A grey round button.
  const HyperIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.isSelected,
    this.loading = false,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : _kind = _Kind.neutral;

  /// The main action, in the accent.
  const HyperIconButton.primary({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.loading = false,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : _kind = _Kind.primary,
       isSelected = null;

  /// The icon alone, with a face under a pointer, a press or the keyboard.
  const HyperIconButton.plain({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.isSelected,
    this.loading = false,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : _kind = _Kind.text;

  final _Kind _kind;

  /// The icon.
  final Widget icon;

  /// What it does, for a screen reader.
  final String semanticLabel;

  /// Called on a press; null turns it off.
  final VoidCallback? onPressed;

  /// Whether it is on, for one that toggles; null for one that acts.
  final bool? isSelected;

  /// Whether its work goes on.
  final bool loading;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [HyperThemeData.iconButtonStyle]: the feel, the face,
  /// the icon and its size, the corner, the least size and the cursor.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HyperTheme.of(context);
    final layers = [
      style,
      _kind == _Kind.text
          ? hyperBoxlessStyle(theme.iconButtonStyle)
          : theme.iconButtonStyle,
    ];
    final press = onPressed;
    final on = isSelected ?? false;
    return RawButton(
      onPressed: press == null ? null : (loading ? () {} : press),
      selected: on,
      semanticSelected: isSelected,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      semanticValue: loading
          ? RawWidgetsLocalizations.of(context).loadingLabel
          : null,
      statesController: statesController,
      mouseCursor: HyperPart.cursor(layers, enabled: press != null),
      builder: (context, states, _) {
        final part = HyperPart(context, layers, states);
        final c = part.colors;
        final bar = HyperBarScope.maybeOf(context);
        final HyperFace face;
        final Color ink;
        if (_kind == _Kind.primary || on) {
          face = hyperAccentFace(part, radius: 100);
          ink = part.isDisabled
              ? part.onAccent.withValues(alpha: c.isDark ? 0.35 : 0.85)
              : part.look.iconColor ??
                    part.look.foregroundColor ??
                    part.onAccent;
        } else if (_kind == _Kind.neutral) {
          face = HyperFace(fill: part.ground.buttonColor(c), radius: 100);
          ink = part.iconInk(c.ink);
        } else {
          // In the bar of a page that has scrolled it is a disc of glass.
          face = bar == null
              ? HyperFace(fill: c.raised.withValues(alpha: 0), radius: 100)
              : HyperFace(
                  fill: c.raised,
                  edge: part.flatEdge,
                  edgeWidth: part.flatEdge == null ? 0 : 1,
                  material: HyperMaterial.glass,
                  radius: 100,
                  opacity: bar ? 1 : 0,
                  lift: HyperLift.low,
                );
          ink = part.iconInk(c.ink);
        }
        final size =
            part.look.minimumSize ??
            Size.square(_kind == _Kind.neutral ? part.height(40) : 44);
        return HyperPressable(
          child: part.surface(
            HyperToolbarScope.faceOf(context, face),
            wash: _kind == _Kind.primary || on ? const Color(0xFF000000) : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: size.width,
                minHeight: size.height,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: loading
                    ? HyperTurning(color: ink)
                    : IconTheme.merge(
                        data: IconThemeData(
                          color: ink,
                          size: part.look.iconSize ?? 24,
                        ),
                        // A letter for an icon is in its colour too.
                        child: DefaultTextStyle.merge(
                          style: TextStyle(color: ink),
                          child: icon,
                        ),
                      ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<bool>('isSelected', isSelected, defaultValue: null),
      )
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// Whether the bar a button stands in lies over a page that has scrolled. Not
/// exported.
class HyperBarScope extends InheritedWidget {
  /// Tells [child].
  const HyperBarScope({super.key, required this.isOver, required super.child});

  /// Whether the page has scrolled under it.
  final bool isOver;

  /// Whether the bar round [context] lies over a page, or null outside one.
  static bool? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HyperBarScope>()?.isOver;

  @override
  bool updateShouldNotify(HyperBarScope old) => isOver != old.isOver;
}

/// A ring with a dot that runs round in it: work that goes on in a button. Not
/// exported.
class HyperTurning extends StatefulWidget {
  /// A ring in [color], [size] wide.
  const HyperTurning({super.key, required this.color, this.size = 20});

  /// Its colour.
  final Color color;

  /// How wide it is.
  final double size;

  @override
  State<HyperTurning> createState() => _HyperTurningState();
}

class _HyperTurningState extends State<HyperTurning>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (RawMotionScope.of(context) == RawMotionMode.full) {
      if (!_turn.isAnimating) _turn.repeat();
    } else {
      _turn.stop();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: widget.size,
    child: CustomPaint(painter: _RingPainter(_turn, widget.color)),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.turn, this.color) : super(repaint: turn);

  final Animation<double> turn;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.center(Offset.zero);
    final unit = size.width / 20;
    final ink = Paint()..color = color.withValues(alpha: color.a * 0.9);
    canvas
      ..drawCircle(
        middle,
        9 * unit,
        ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2 * unit,
      )
      ..drawCircle(
        middle +
            Offset.fromDirection((turn.value - 0.25) * 2 * math.pi, 6 * unit),
        2 * unit,
        ink..style = PaintingStyle.fill,
      );
  }

  @override
  bool shouldRepaint(_RingPainter old) => color != old.color;
}
