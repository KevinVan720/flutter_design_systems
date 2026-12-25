import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/surface.dart';
import '../light/touch.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'select.dart';

/// One action behind the arrow of a [BacklitSplitButton].
///
/// {@category Actions}
typedef BacklitSplitAction = RawSplitAction;

/// A button with an arrow beside it: the button does the usual thing, the
/// arrow opens the others.
///
/// [BacklitSplitButton.primary] is the page's main action, with a lamp behind
/// it.
///
/// ```dart
/// BacklitSplitButton(
///   label: 'Export',
///   onPressed: exportPdf,
///   actions: [
///     BacklitSplitAction(label: 'As a table', onPressed: exportTable),
///   ],
/// )
/// ```
///
/// {@category Actions}
class BacklitSplitButton extends StatefulWidget {
  /// A quiet one.
  const BacklitSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.icon,
    this.menuLabel,
    this.style,
    this.menuStyle,
  }) : _primary = false;

  /// The main action, with a lamp behind it.
  const BacklitSplitButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.icon,
    this.menuLabel,
    this.style,
    this.menuStyle,
  }) : _primary = true;

  final bool _primary;

  /// The words.
  final String label;

  /// Called on a press on the words; null turns them off.
  final VoidCallback? onPressed;

  /// What the arrow opens.
  final List<BacklitSplitAction> actions;

  /// An icon before the words.
  final Widget? icon;

  /// What a screen reader says for the arrow.
  final String? menuLabel;

  /// Its look over [BacklitThemeData.buttonStyle]: the light, the face, the
  /// words, the icon, the corner and the padding.
  final BacklitStyle? style;

  /// The menu's look over [BacklitThemeData.menuStyle].
  final BacklitStyle? menuStyle;

  @override
  State<BacklitSplitButton> createState() => _BacklitSplitButtonState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(IntProperty('actions', actions.length))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

class _BacklitSplitButtonState extends State<BacklitSplitButton> {
  bool _over = false;
  bool _down = false;

  bool get _enabled =>
      widget.onPressed != null ||
      widget.actions.any((action) => action.onPressed != null);

  void _set({bool? over, bool? down}) {
    if ((over ?? _over) == _over && (down ?? _down) == _down) return;
    setState(() {
      _over = over ?? _over;
      _down = down ?? _down;
    });
  }

  BacklitFace _face(BacklitPart part) => widget._primary
      ? backlitPrimaryFace(part)
      : BacklitFace(fill: part.raised, radius: backlitRound);

  Color _ink(BacklitPart part) =>
      widget._primary ? backlitPrimaryInk(part) : part.ink(part.colors.ink);

  @override
  Widget build(BuildContext context) {
    final layers = [widget.style, BacklitTheme.of(context).buttonStyle];
    return RawSplitButton(
      label: widget.label,
      onPressed: widget.onPressed,
      actions: widget.actions,
      menuLabel: widget.menuLabel,
      minimumSize: Size.zero,
      placement: const RawPopoverPlacement(
        align: RawPopoverAlign.end,
        gap: 12,
        matchAnchorWidth: false,
        maxWidth: 320,
      ),
      layoutBuilder: (context, main, arrow) {
        final part = BacklitPart(context, layers, {
          if (_over) WidgetState.hovered,
          if (_down) WidgetState.pressed,
          if (!_enabled) WidgetState.disabled,
        });
        return BacklitTouch(
          child: MouseRegion(
            onEnter: (_) => _set(over: true),
            onExit: (_) => _set(over: false),
            child: Listener(
              onPointerDown: (_) => _set(down: true),
              onPointerUp: (_) => _set(down: false),
              onPointerCancel: (_) => _set(down: false),
              child: part.surface(
                _face(part),
                child: IntrinsicHeight(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: main),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: ColoredBox(
                          color: _ink(part).withValues(alpha: 0.18),
                          child: const SizedBox(width: 1),
                        ),
                      ),
                      arrow,
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
      buttonBuilder: (context, details) => _half(
        context,
        BacklitPart(context, [
          for (final layer in layers) backlitItemStyle(layer),
        ], details.states),
        layers,
        details,
      ),
      itemBuilder: (context, action, states) => BacklitMenuRow(
        label: Text(action.label),
        leading: action.leading,
        states: states,
        style: widget.menuStyle,
      ),
      surfaceBuilder: (context, info, items) =>
          backlitMenuList(info, items, style: widget.menuStyle),
    );
  }

  // The words or the arrow: a face of its own shows only where the keyboard
  // or a press is.
  Widget _half(
    BuildContext context,
    BacklitPart part,
    List<BacklitStyle?> layers,
    RawSplitButtonDetails details,
  ) {
    final main = details.part == RawSplitPart.main;
    final outer = BacklitPart(context, layers, details.states);
    final ink = _ink(outer);
    final pressed = part.isPressed && !part.isDisabled;
    return BacklitSurface(
      effects: part.effects,
      face: BacklitFace(
        fill: ink.withValues(
          alpha: pressed || details.isOpen && !main ? 0.10 : 0,
        ),
        radius: backlitRound,
        touch: 0,
        line: part.isFocused ? 1 : 0,
        opacity: part.isDisabled ? 0.5 : 1,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: part.height,
          minWidth: part.height,
        ),
        child: Padding(
          padding: main
              ? outer.padding(
                  const EdgeInsetsDirectional.fromSTEB(20, 8, 15, 8),
                )
              : EdgeInsets.zero,
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: backlitWords(
              main
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.icon case final glyph?) ...[
                          glyph,
                          const SizedBox(width: 9),
                        ],
                        Flexible(child: Text(widget.label)),
                      ],
                    )
                  : BacklitTheme.glyph(
                      context,
                      details.isOpen ? RawGlyph.collapse : RawGlyph.expand,
                    ),
              style: outer.text(outer.theme.textTheme.label, ink),
              icon: outer.iconInk(ink),
              iconSize: outer.look.iconSize ?? 16,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
