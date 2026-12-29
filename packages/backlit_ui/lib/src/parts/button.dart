import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/lamps.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

enum _Kind { neutral, primary, text }

/// The lamp behind a main action.
const BacklitLamp backlitPrimaryLamp = BacklitLamp();

/// A button: a round panel that hangs in front of the wall. A pointer brings
/// light to the edge it is close to, and a press pushes the button to the wall,
/// so that its light gets narrow and bright.
///
/// [BacklitButton.primary] is the page's main action: the darkest thing on it,
/// with a lamp behind it; one on a page. [BacklitButton.text] shows a panel only
/// when it is used. While [loading] is true, light runs round the edge, the
/// button keeps its width and its focus, and a press does nothing.
///
/// Give a lit button at least 12 to its neighbours: its light needs the room.
///
/// Without light ([BacklitEffects.light] 0) the main action has a line round
/// it, a pointer and a press change the fill, and a line runs round one that is
/// loading.
///
/// ```dart
/// BacklitButton.primary(
///   icon: const BacklitIcon(BacklitIcons.add),
///   onPressed: addTask,
///   child: const Text('New task'),
/// )
/// ```
///
/// {@category Actions}
class BacklitButton extends StatelessWidget {
  /// A button on a raised panel.
  const BacklitButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.neutral;

  /// The main action, with a lamp behind it.
  const BacklitButton.primary({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.primary;

  /// Words alone, with a panel under a pointer, a press or the keyboard.
  const BacklitButton.text({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.loading = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
  }) : _kind = _Kind.text;

  final _Kind _kind;

  /// Whether it is drawn round, out to its own edge, where [BacklitButton.text]
  /// keeps clear room round its words.
  @internal
  bool get isDrawnRound => _kind != _Kind.text;

  /// Called on a press; null turns the button off.
  final VoidCallback? onPressed;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// The words.
  final Widget child;

  /// An icon before them.
  final Widget? icon;

  /// Whether it destroys something: red words, or a red light behind the main
  /// action.
  final bool isDestructiveAction;

  /// Whether its work goes on.
  final bool loading;

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// Whether it takes the focus when the page opens.
  final bool autofocus;

  /// What a screen reader says in place of the words.
  final String? semanticLabel;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [BacklitThemeData.buttonStyle]: the light, the panel, the
  /// words, the icon, the corner, the padding, the least size and the cursor.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BacklitTheme.of(context);
    final layers = [style, theme.buttonStyle];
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
      mouseCursor: BacklitPart.cursor(layers, enabled: press != null),
      builder: (context, states, _) {
        final part = BacklitPart(context, layers, states);
        final c = part.colors;
        final main = _kind == _Kind.primary;
        final ink = main
            ? backlitPrimaryInk(part)
            : part.ink(isDestructiveAction ? part.danger : c.ink);
        final least = part.look.minimumSize;
        final glyph = icon;
        return BacklitPressable(
          child: part.surface(
            _face(part),
            busy: loading,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: least?.width ?? part.height,
                minHeight: least?.height ?? part.height,
              ),
              child: Padding(
                padding: part.padding(
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: backlitWords(
                    glyph == null
                        ? child
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              glyph,
                              const SizedBox(width: 9),
                              Flexible(child: child),
                            ],
                          ),
                    style: part.text(theme.textTheme.label, ink),
                    icon: main ? part.look.iconColor ?? ink : part.iconInk(ink),
                    iconSize: part.look.iconSize ?? 18,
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

  BacklitFace _face(BacklitPart part) {
    switch (_kind) {
      case _Kind.primary:
        return backlitPrimaryFace(
          part,
          lamps: isDestructiveAction ? BacklitLamps.danger : null,
        );
      case _Kind.neutral || _Kind.text:
        final bare = _kind == _Kind.text && !part.isOver && !part.isFocused;
        return BacklitFace(
          fill: part.raised,
          radius: backlitRound,
          opacity: bare && !loading ? 0 : 1,
          lamps: isDestructiveAction ? BacklitLamps.danger : null,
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
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

/// The lamp behind a small thing that is chosen or on: quieter than the main
/// action's and the open place's.
const BacklitLamp backlitChosenLamp = BacklitLamp(power: 0.22, gap: 7);

/// The words' colour on a main action.
Color backlitPrimaryInk(BacklitPart part) => part.isDisabled
    ? part.colors.onEclipse.withValues(alpha: 0.62)
    : part.look.foregroundColor ?? part.colors.onEclipse;

/// The face of a main action: the darkest thing on the page with a lamp
/// behind it, or without light a line round it.
BacklitFace backlitPrimaryFace(BacklitPart part, {BacklitLamps? lamps}) =>
    BacklitFace(
      fill: part.eclipse,
      radius: backlitRound,
      lamp: part.isPlain ? null : backlitPrimaryLamp,
      lamps: lamps,
      edge: part.isPlain && !part.isDisabled
          ? (lamps == null ? part.colors.ink : part.danger)
          : null,
    );

/// A round button that holds one icon.
///
/// With [isSelected] it is a toggle, lit while it is on, or with a line round it
/// without light. [BacklitIconButton.primary] is a main action (send, add) and
/// [BacklitIconButton.plain] shows no panel until it is used, as in a bar or a
/// row.
///
/// ```dart
/// BacklitIconButton(
///   icon: const BacklitIcon(BacklitIcons.edit),
///   semanticLabel: 'Edit',
///   onPressed: edit,
/// )
/// ```
///
/// {@category Actions}
class BacklitIconButton extends StatelessWidget {
  /// A round button on a raised panel.
  const BacklitIconButton({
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

  /// The main action, with a lamp behind it.
  const BacklitIconButton.primary({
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

  /// The icon alone, with a panel under a pointer, a press or the keyboard.
  const BacklitIconButton.plain({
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

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// Whether it takes the focus when the page opens.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [BacklitThemeData.iconButtonStyle]: the light, the panel,
  /// the icon and its size, the corner, the least size and the cursor.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BacklitTheme.of(context);
    final layers = [style, theme.iconButtonStyle];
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
      mouseCursor: BacklitPart.cursor(layers, enabled: press != null),
      builder: (context, states, _) {
        final part = BacklitPart(context, layers, states);
        final c = part.colors;
        final main = _kind == _Kind.primary;
        final bare =
            _kind == _Kind.text &&
            !on &&
            !loading &&
            !part.isOver &&
            !part.isFocused;
        final face = main
            ? backlitPrimaryFace(part)
            : BacklitFace(
                fill: part.raised,
                radius: backlitRound,
                opacity: bare ? 0 : 1,
                lamp: on && !part.isPlain ? backlitChosenLamp : null,
                edge: on && part.isPlain ? c.ink : null,
              );
        final ink = main
            ? part.look.iconColor ?? backlitPrimaryInk(part)
            : part.iconInk(
                _kind == _Kind.text && !on && !part.isOver ? c.inkMuted : c.ink,
              );
        final size = part.look.minimumSize ?? Size.square(part.height);
        return BacklitPressable(
          child: part.surface(
            face,
            busy: loading,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: size.width,
                minHeight: size.height,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: IconTheme.merge(
                  data: IconThemeData(
                    color: ink,
                    size: part.look.iconSize ?? 20,
                  ),
                  child: icon,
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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}
