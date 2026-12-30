import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/ground.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'in_field.dart';
import 'screen.dart' show OneScreen;

enum _Kind { neutral, primary, text }

/// How large a [OneButton] is: a pill in each size.
///
/// {@category Actions}
enum OneButtonSize {
  /// 53 high: a button at the foot of a page, as in [OneFootButtons].
  large(53, 24, 160, 20, 17),

  /// 40 high: a button on a page or a card.
  medium(40, 20, 92, 18, 15.2),

  /// 32 high: a button in a row.
  small(32, 16, 0, 16, 14.6);

  const OneButtonSize(
    this.height,
    this._room,
    this._least,
    this._icon,
    this._words,
  );

  /// How high it is at the standard density.
  final double height;

  final double _room, _least, _icon, _words;
}

/// How large the words of a button of [size] are. Not exported.
double oneButtonWords(OneButtonSize size) => size._words;

/// A button: a grey pill with its words in the middle.
///
/// [OneButton.primary] is the page's main action, in the accent.
/// [OneButton.text] is its words without a face. At the foot of a
/// dialog every button is words alone, with a short line between two of them.
/// While [loading] is true a ring turns in it, the button keeps its width and
/// its focus, and a press does nothing.
///
/// ```dart
/// OneButton.primary(
///   icon: const OneIcon(OneIcons.add),
///   onPressed: addTask,
///   child: const Text('New task'),
/// )
/// ```
///
/// {@category Actions}
class OneButton extends StatelessWidget {
  /// A grey button.
  const OneButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.size = OneButtonSize.medium,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.neutral;

  /// The main action, in the accent.
  const OneButton.primary({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.size = OneButtonSize.medium,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.primary;

  /// Words alone, with a face under a pointer, a press or the keyboard.
  const OneButton.text({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.size = OneButtonSize.medium,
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
  final OneButtonSize size;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What a screen reader reads instead of the text.
  final String? semanticLabel;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [OneThemeData.buttonStyle]: the feel, the face, the
  /// words, the icon, the corner, the padding, the least size and the cursor.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = OneTheme.of(context);
    // At a dialog's foot every button is one of words alone.
    final isBoxless =
        _kind == _Kind.text || OneFootScope.maybeOf(context) != null;
    final layers = [
      style,
      isBoxless ? oneBoxlessStyle(theme.buttonStyle) : theme.buttonStyle,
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
      mouseCursor: OnePart.cursor(layers, enabled: press != null),
      builder: (context, states, _) {
        final part = OnePart(context, layers, states);
        final c = part.colors;
        // Over the foot of a page it is large, and on a soft colour, where it is
        // white, a little less so.
        final foots = OneAtFoot.of(context);
        final white = foots && OneGround.of(context) == OneGroundKind.glow;
        final size = !foots
            ? this.size
            : white
            ? OneButtonSize.medium
            : OneButtonSize.large;
        final scope = OneFootScope.maybeOf(context);
        final foot = scope != null;
        final floats = scope?.floats ?? false;
        final kind = foot ? _Kind.text : _kind;
        final red = isDestructiveAction && kind != _Kind.primary;
        final Color ink = switch (kind) {
          _Kind.primary =>
            part.isDisabled
                ? part.onAccent.withValues(alpha: c.isDark ? 0.4 : 0.85)
                : part.look.foregroundColor ?? part.onAccent,
          _Kind.neutral => part.ink(red ? c.danger : c.ink),
          _Kind.text => part.ink(red ? c.danger : c.ink),
        };
        final least = part.look.minimumSize;
        final height = OneInField.heightOf(
          context,
          part.height(
            floats
                ? 52
                : foot || white
                ? 44
                : size.height,
          ),
        );
        final type = theme.textTheme.label.copyWith(
          fontSize: floats
              ? 17.3
              : foot
              ? 17.5
              : size._words,
          height: foot ? 22 / 17.5 : null,
        );
        final room = floats
            ? 25.0
            : foot
            ? 12.0
            : size._room;
        final glyph = loading && icon != null
            ? OneTurning(color: ink, size: size._icon)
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
              OneTurning(color: ink, size: size._icon),
            ],
          );
        }
        return OnePressable(
          child: part.surface(
            _face(context, part, kind),
            sinks: true,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth:
                    least?.width ??
                    (floats
                        ? 97
                        : kind == _Kind.text
                        ? 0
                        : size._least),
                minHeight: least?.height ?? height,
              ),
              child: Padding(
                padding: part.padding(
                  EdgeInsets.symmetric(
                    horizontal: kind == _Kind.text && !foot ? room * 0.7 : room,
                    vertical: 5,
                  ),
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: oneWords(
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

  OneFace _face(BuildContext context, OnePart part, _Kind kind) {
    final c = part.colors;
    // Over the foot of a page a button floats.
    final foot = OneAtFoot.of(context);
    final lift = OneAtFoot.isAloneAt(context) && !part.isDisabled
        ? OneLift.low
        : OneLift.none;
    if (kind == _Kind.primary) {
      return oneAccentFace(
        part,
        color: isDestructiveAction ? c.danger : null,
      ).copyWith(lift: lift);
    }
    if (kind == _Kind.text) {
      return OneFace(
        fill: part.ground.fillColor(c).withValues(alpha: 0),
        radius: 100,
      );
    }
    if (foot) {
      // On a page with a soft colour it is as white as the cards.
      final white = part.ground == OneGroundKind.glow;
      return OneFace(
        fill: white ? c.bar : c.fill,
        radius: 100,
        edge: white ? null : c.outline,
        edgeWidth: white ? 0 : 0.7,
        lift: white ? OneLift.none : lift,
      );
    }
    final fill = part.ground.fillColor(c);
    return OneFace(
      fill: part.isDisabled ? part.faded(fill) : fill,
      radius: 100,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<_Kind>('kind', _kind))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(FlagProperty('loading', value: loading, ifTrue: 'loading'))
      ..add(EnumProperty<OneButtonSize>('size', size))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

/// The one or two buttons over the foot of a page, for [OneScreen.foot]: one alone
/// is a little wider than its words, two share the width of a phone.
///
/// ```dart
/// OneScreen(
///   foot: OneFootButtons(
///     children: [
///       OneButton(onPressed: cancel, child: const Text('Cancel')),
///       OneButton.primary(onPressed: next, child: const Text('Next')),
///     ],
///   ),
///   slivers: form,
/// )
/// ```
///
/// {@category Actions}
class OneFootButtons extends StatelessWidget {
  /// [children] beside each other.
  const OneFootButtons({super.key, required this.children});

  /// The buttons, the main one last. They are [OneButtonSize.large] here.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final alone = children.length == 1;
    final white = OneGround.of(context) == OneGroundKind.glow;
    return OneAtFoot(
      isAlone: alone,
      child: Padding(
        // They stand a little higher than a bar or a field does.
        padding: EdgeInsets.fromLTRB(
          alone ? 0 : (white ? 14 : 9.5),
          0,
          alone ? 0 : (white ? 14 : 9.5),
          17,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: 201,
            maxWidth: alone ? double.infinity : 200.0 * children.length + 9,
          ),
          child: alone
              ? IntrinsicWidth(child: children.single)
              : Row(
                  spacing: white ? 8 : 9,
                  children: [
                    for (final child in children) Expanded(child: child),
                  ],
                ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('children', children.length));
  }
}

/// The face of what is on or acts first: the accent, or [color]. Not exported.
OneFace oneAccentFace(
  OnePart part, {
  double radius = 100,
  double smooth = 0,
  Color? color,
}) {
  final fill = color ?? part.accent;
  return OneFace(
    fill: part.isDisabled ? part.colors.fade(fill) : fill,
    radius: radius,
    smooth: smooth,
  );
}

/// A round button that holds one icon, 40 wide.
///
/// With [isSelected] it is a toggle, in the accent while it is on.
/// [OneIconButton.primary] is a main action (send, add) and
/// [OneIconButton.plain] shows no face until it is used, as in a row. In the
/// bar of a page the buttons share one round face, which comes as the page
/// scrolls under them.
///
/// ```dart
/// OneIconButton(
///   icon: const OneIcon(OneIcons.edit),
///   semanticLabel: 'Edit',
///   onPressed: edit,
/// )
/// ```
///
/// {@category Actions}
class OneIconButton extends StatelessWidget {
  /// A grey round button.
  const OneIconButton({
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
  const OneIconButton.primary({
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
  const OneIconButton.plain({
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

  /// Its look over [OneThemeData.iconButtonStyle]: the feel, the face,
  /// the icon and its size, the corner, the least size and the cursor.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = OneTheme.of(context);
    final layers = [
      style,
      _kind == _Kind.text
          ? oneBoxlessStyle(theme.iconButtonStyle)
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
      mouseCursor: OnePart.cursor(layers, enabled: press != null),
      builder: (context, states, _) {
        final part = OnePart(context, layers, states);
        final c = part.colors;
        final bar = OneBarScope.maybeOf(context);
        final OneFace face;
        final Color ink;
        if (_kind == _Kind.primary || on) {
          face = oneAccentFace(part);
          ink = part.isDisabled
              ? part.onAccent.withValues(alpha: c.isDark ? 0.4 : 0.85)
              : part.look.iconColor ??
                    part.look.foregroundColor ??
                    part.onAccent;
        } else {
          final fill = part.ground.fillColor(c);
          face = OneFace(
            fill: _kind == _Kind.text
                ? fill.withValues(alpha: 0)
                : part.isDisabled
                ? part.faded(fill)
                : fill,
            radius: 100,
            lineGap: _kind == _Kind.text ? -1 : 2,
          );
          ink = part.iconInk(c.ink);
        }
        final own = Size.square(OneInField.heightOf(context, part.height(40)));
        final size = part.look.minimumSize ?? own;
        final button = part.surface(
          face,
          sinks: true,
          foreground: ink,
          builder: (context, ink) => ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: size.width,
              minHeight: size.height,
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: loading
                  ? OneTurning(color: ink)
                  : IconTheme.merge(
                      data: IconThemeData(
                        color: ink,
                        size: part.look.iconSize ?? 22,
                      ),
                      // A letter in place of an icon.
                      child: DefaultTextStyle.merge(
                        style: TextStyle(color: ink),
                        child: icon,
                      ),
                    ),
            ),
          ),
        );
        if (bar == null) return OnePressable(child: button);
        // In a bar the buttons of one face stand closer than they are wide.
        return SizedBox(
          width: bar.alone ? 48 : 36,
          height: 48,
          child: OverflowBox(
            minWidth: 0,
            minHeight: 0,
            maxWidth: 48,
            maxHeight: 48,
            // They keep apart from one another in large text.
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: button,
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

/// Tells the buttons on it that they share a bar's round face. Not exported.
class OneBarScope extends InheritedWidget {
  /// Tells [child].
  const OneBarScope({super.key, required this.alone, required super.child});

  /// Whether one button has the face for itself.
  final bool alone;

  /// The bar's face round [context], or null outside one.
  static OneBarScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OneBarScope>();

  @override
  bool updateShouldNotify(OneBarScope old) => alone != old.alone;
}

/// Tells the buttons at a dialog's foot, or on a floating bar, to be words
/// alone. Not exported.
class OneFootScope extends InheritedWidget {
  /// Tells [child].
  const OneFootScope({super.key, this.floats = false, required super.child});

  /// Whether it is a floating bar.
  final bool floats;

  /// The foot [context] is at, or null.
  static OneFootScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OneFootScope>();

  @override
  bool updateShouldNotify(OneFootScope old) => floats != old.floats;
}

/// Four dots going round, nearer to each other on one side than on the other,
/// with one ahead of the rest. Under Reduce Motion they stand still. Not
/// exported.
class OneTurning extends StatefulWidget {
  /// Dots in [color], on a circle that fits into [size].
  const OneTurning({super.key, required this.color, this.lead, this.size = 18});

  /// Their colour.
  final Color color;

  /// The colour of the one ahead; [color] when null.
  final Color? lead;

  /// How wide the place is they go round in.
  final double size;

  @override
  State<OneTurning> createState() => _OneTurningState();
}

class _OneTurningState extends State<OneTurning>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1060),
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
    child: CustomPaint(
      painter: _DotsPainter(_turn, widget.color, widget.lead ?? widget.color),
    ),
  );
}

class _DotsPainter extends CustomPainter {
  const _DotsPainter(this.turn, this.color, this.lead) : super(repaint: turn);

  final Animation<double> turn;
  final Color color, lead;

  static const Curve _way = Cubic(0.36, 0.05, 0.3, 1);

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.center(Offset.zero);
    final way = turn.value * 2 * math.pi;
    // Nearest to the middle while the first is at the left; out and back in,
    // each on the same curve.
    final half = _way.transform(turn.value * 2 % 1);
    final far =
        size.width * (0.17 + 0.228 * (turn.value < 0.5 ? half : 1 - half));
    for (var i = 3; i >= 0; i--) {
      final at = math.pi + way - i * math.pi / 2;
      canvas.drawCircle(
        middle + Offset(math.cos(at), math.sin(at)) * far,
        size.width * 0.101,
        Paint()..color = i == 0 ? lead : color,
      );
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) =>
      color != old.color || lead != old.lead;
}
