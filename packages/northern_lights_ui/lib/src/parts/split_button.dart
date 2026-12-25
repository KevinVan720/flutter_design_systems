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

/// One action behind the arrow of an [AuroraSplitButton].
///
/// {@category Actions}
typedef AuroraSplitAction = RawSplitAction;

/// A button with an arrow beside it: the button does the usual thing, the
/// arrow opens the others.
///
/// [AuroraSplitButton.primary] is the page's main action, lit from below.
///
/// ```dart
/// AuroraSplitButton(
///   label: 'Export',
///   onPressed: exportPdf,
///   actions: [
///     AuroraSplitAction(label: 'As a table', onPressed: exportTable),
///   ],
/// )
/// ```
///
/// {@category Actions}
class AuroraSplitButton extends StatefulWidget {
  /// A grey one.
  const AuroraSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.icon,
    this.menuLabel,
    this.style,
    this.menuStyle,
  }) : _primary = false;

  /// The main action, lit from below.
  const AuroraSplitButton.primary({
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
  final List<AuroraSplitAction> actions;

  /// An icon before the words.
  final Widget? icon;

  /// What a screen reader says for the arrow.
  final String? menuLabel;

  /// Its look over [AuroraThemeData.buttonStyle]: the light, the face, the
  /// words, the icon, the corner and the padding.
  final AuroraStyle? style;

  /// The menu's look over [AuroraThemeData.menuStyle].
  final AuroraStyle? menuStyle;

  @override
  State<AuroraSplitButton> createState() => _AuroraSplitButtonState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(IntProperty('actions', actions.length))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

class _AuroraSplitButtonState extends State<AuroraSplitButton> {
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

  AuroraFace _face(AuroraPart part) => widget._primary
      ? auroraPrimaryFace(part, auroraPrimaryFlare)
      : AuroraFace(
          fill: part.isOver ? part.raisedOver : part.colors.raised,
          radius: auroraRound,
        );

  Color _ink(AuroraPart part) => part.ink(
    widget._primary && part.isPlain && !part.isDisabled
        ? part.colors.onInk
        : part.colors.ink,
  );

  @override
  Widget build(BuildContext context) {
    final layers = [widget.style, AuroraTheme.of(context).buttonStyle];
    return RawSplitButton(
      label: widget.label,
      onPressed: widget.onPressed,
      actions: widget.actions,
      menuLabel: widget.menuLabel,
      minimumSize: Size.zero,
      placement: const RawPopoverPlacement(
        align: RawPopoverAlign.end,
        gap: 8,
        matchAnchorWidth: false,
        maxWidth: 320,
      ),
      layoutBuilder: (context, main, arrow) {
        final part = AuroraPart(context, layers, {
          if (_over) WidgetState.hovered,
          if (_down) WidgetState.pressed,
          if (!_enabled) WidgetState.disabled,
        });
        return RawTapTargetPadding(
          child: AuroraTouch(
            child: MouseRegion(
              opaque: false,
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
          ),
        );
      },
      buttonBuilder: (context, details) => _half(
        context,
        AuroraPart(context, [
          for (final layer in layers) auroraItemStyle(layer),
        ], details.states),
        layers,
        details,
      ),
      itemBuilder: (context, action, states) => AuroraMenuRow(
        label: Text(action.label),
        leading: action.leading,
        states: states,
        style: widget.menuStyle,
      ),
      surfaceBuilder: (context, info, items) => AuroraMenuPanel(
        animation: info.animation,
        above: info.side == RawPopoverSide.above,
        style: widget.menuStyle,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: 190,
            maxHeight: info.maxSize.height,
          ),
          child: IntrinsicWidth(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(5),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: items,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // The words or the arrow: a face of its own shows only where the keyboard
  // or a press is.
  Widget _half(
    BuildContext context,
    AuroraPart part,
    List<AuroraStyle?> layers,
    RawSplitButtonDetails details,
  ) {
    final main = details.part == RawSplitPart.main;
    final outer = AuroraPart(context, layers, details.states);
    final ink = _ink(outer);
    final pressed = part.isPressed && !part.isDisabled;
    return AuroraSurface(
      effects: part.effects,
      face: AuroraFace(
        fill: ink.withValues(
          alpha: pressed || details.isOpen && !main ? 0.10 : 0,
        ),
        hairline: 0,
        radius: auroraRound,
        reach: 0,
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
                  const EdgeInsetsDirectional.fromSTEB(17, 9, 13, 9),
                )
              : EdgeInsets.zero,
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: auroraWords(
              main
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.icon case final glyph?) ...[
                          glyph,
                          const SizedBox(width: 8),
                        ],
                        Flexible(child: Text(widget.label)),
                      ],
                    )
                  : AuroraTheme.glyph(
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
