import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/lights.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'in_field.dart';

enum _Kind { neutral, primary, text }

/// The light of a main action: it grows under a pointer and leans toward it.
const AuroraFlare auroraPrimaryFlare = AuroraFlare(
  width: 0.74,
  height: 19,
  followsPointer: true,
);

/// A button: a round grey face whose edge shows its colours under the
/// pointer.
///
/// [AuroraButton.primary] is the page's main action, lit from below: one on a
/// page. [AuroraButton.text] shows a face only when it is used. While
/// [loading] is true, light runs round the edge, the button keeps its width
/// and its focus, and a press does nothing.
///
/// Without light ([AuroraEffects.light] 0) the main action is a solid face in
/// the ink, a press brightens the others, and a white line runs round one that
/// is loading.
///
/// ```dart
/// AuroraButton.primary(
///   icon: const AuroraIcon(AuroraIcons.add),
///   onPressed: addTask,
///   child: const Text('New task'),
/// )
/// ```
///
/// {@category Actions}
class AuroraButton extends StatelessWidget {
  /// A grey button.
  const AuroraButton({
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

  /// The main action, lit from below.
  const AuroraButton.primary({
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

  /// Words alone, with a face under a pointer, a press or the keyboard.
  const AuroraButton.text({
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

  /// Whether it is drawn round, out to its own edge, where [AuroraButton.text]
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

  /// Whether it destroys something: warm words, or a warm light on the main
  /// action.
  final bool isDestructiveAction;

  /// Whether its work goes on.
  final bool loading;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What a screen reader reads instead of the text.
  final String? semanticLabel;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [AuroraThemeData.buttonStyle]: the light, the face, the
  /// words, the icon, the corner, the padding, the least size and the cursor.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = AuroraTheme.of(context);
    final base = theme.buttonStyle;
    final layers = [
      style,
      _kind == _Kind.text ? auroraBoxlessStyle(base) : base,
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
      mouseCursor: AuroraPart.cursor(layers, enabled: press != null),
      builder: (context, states, _) {
        final part = AuroraPart(context, layers, states);
        final c = part.colors;
        final solid =
            _kind == _Kind.primary && part.isPlain && !part.isDisabled;
        final ink = part.ink(
          solid
              ? c.onInk
              : isDestructiveAction && _kind != _Kind.primary
              ? part.danger
              : c.ink,
        );
        final least = part.look.minimumSize;
        final height = AuroraInField.heightOf(context, part.height);
        final glyph = icon;
        return AuroraPressable(
          child: part.surface(
            _face(part),
            busy: loading,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: least?.width ?? height,
                minHeight: least?.height ?? height,
              ),
              child: Padding(
                padding: part.padding(
                  const EdgeInsets.symmetric(horizontal: 17, vertical: 9),
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: auroraWords(
                    glyph == null
                        ? child
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              glyph,
                              const SizedBox(width: 8),
                              Flexible(child: child),
                            ],
                          ),
                    style: part.text(theme.textTheme.label, ink),
                    icon: part.iconInk(ink),
                    iconSize: part.look.iconSize ?? 16,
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

  AuroraFace _face(AuroraPart part) {
    switch (_kind) {
      case _Kind.primary:
        return auroraPrimaryFace(
          part,
          auroraPrimaryFlare,
          lights: isDestructiveAction ? AuroraLights.danger : null,
          solid: isDestructiveAction ? part.danger : null,
        );
      case _Kind.neutral || _Kind.text:
        final bare = _kind == _Kind.text && !part.isOver && !part.isFocused;
        return AuroraFace(
          fill: auroraRaised(part),
          hairline: auroraRaisedEdge(part),
          radius: auroraRound,
          opacity: bare && !loading ? 0 : 1,
          lights: isDestructiveAction ? AuroraLights.danger : null,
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// The face of a main action: lit from below, or without light solid in
/// [solid], the ink when it is null.
AuroraFace auroraPrimaryFace(
  AuroraPart part,
  AuroraFlare flare, {
  AuroraLights? lights,
  Color? solid,
}) {
  final c = part.colors;
  if (!part.isPlain) {
    return AuroraFace(
      fill: c.lit,
      hairline: 0.10,
      radius: auroraRound,
      flare: flare,
      lights: lights,
    );
  }
  if (part.isDisabled) return AuroraFace(fill: c.raised, radius: auroraRound);
  final toward = part.isPressed
      ? 0.24
      : part.isHovered
      ? 0.12
      : 0.0;
  return AuroraFace(
    fill: Color.lerp(solid ?? c.ink, c.ground, toward)!,
    hairline: 0,
    radius: auroraRound,
  );
}

/// The hairline of a raised face: white on a white page needs a darker one.
double auroraRaisedEdge(AuroraPart part) => part.colors.isDark ? 0.055 : 0.12;

/// The grey of a raised face in a part's states: without light a press is a
/// step brighter still.
Color auroraRaised(AuroraPart part) {
  final c = part.colors;
  if (part.isPlain && part.isPressed && !part.isDisabled) return c.chosen;
  return part.isOver ? part.raisedOver : c.raised;
}

/// A round button that holds one icon.
///
/// With [isSelected] it is a toggle: lit from below while it is on, or a
/// brighter face without light. [AuroraIconButton.primary] is a main action
/// (send, add) and [AuroraIconButton.plain] shows no face until it is used, as
/// in a bar or a row.
///
/// ```dart
/// AuroraIconButton(
///   icon: const AuroraIcon(AuroraIcons.edit),
///   semanticLabel: 'Edit',
///   onPressed: edit,
/// )
/// ```
///
/// {@category Actions}
class AuroraIconButton extends StatelessWidget {
  /// A grey round button.
  const AuroraIconButton({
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

  /// The main action, lit from below.
  const AuroraIconButton.primary({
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
  const AuroraIconButton.plain({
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

  /// Its look over [AuroraThemeData.iconButtonStyle]: the light, the face,
  /// the icon and its size, the corner, the least size and the cursor.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = AuroraTheme.of(context);
    final base = theme.iconButtonStyle;
    final layers = [
      style,
      _kind == _Kind.text ? auroraBoxlessStyle(base) : base,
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
      mouseCursor: AuroraPart.cursor(layers, enabled: press != null),
      builder: (context, states, _) {
        final part = AuroraPart(context, layers, states);
        final c = part.colors;
        final solid =
            _kind == _Kind.primary && part.isPlain && !part.isDisabled;
        final bare =
            _kind == _Kind.text &&
            !on &&
            !loading &&
            !part.isOver &&
            !part.isFocused;
        final AuroraFace face;
        if (_kind == _Kind.primary) {
          face = auroraPrimaryFace(
            part,
            auroraPrimaryFlare.copyWith(width: 0.9, height: 20),
          );
        } else if (on) {
          face = part.isPlain
              ? AuroraFace(
                  fill: part.isOver ? c.chosenOver : c.chosen,
                  hairline: 0.14,
                  radius: auroraRound,
                )
              : AuroraFace(
                  fill: part.isOver ? part.raisedOver : c.raised,
                  hairline: 0.10,
                  radius: auroraRound,
                  flare: const AuroraFlare(
                    strength: 0.8,
                    width: 0.9,
                    height: 17,
                  ),
                );
        } else {
          face = AuroraFace(
            fill: auroraRaised(part),
            hairline: auroraRaisedEdge(part),
            radius: auroraRound,
            opacity: bare ? 0 : 1,
          );
        }
        final ink = part.iconInk(
          solid
              ? c.onInk
              : _kind == _Kind.text && !on && !part.isOver
              ? c.inkMuted
              : c.ink,
        );
        final size =
            part.look.minimumSize ??
            Size.square(AuroraInField.heightOf(context, part.height));
        return AuroraPressable(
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
                    size: part.look.iconSize ?? 18,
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
