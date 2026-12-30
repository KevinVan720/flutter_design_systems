import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'select.dart';

/// An action in the menu of a [NothingSplitButton].
///
/// {@category Actions}
typedef NothingSplitAction = RawSplitAction;

/// A button with an arrow beside it that opens a menu with more actions.
/// [NothingSplitButton.primary] is for the main action of a page.
///
/// ```dart
/// NothingSplitButton(
///   label: 'Export',
///   onPressed: exportPdf,
///   actions: [
///     NothingSplitAction(label: 'As a table', onPressed: exportTable),
///   ],
/// )
/// ```
///
/// {@category Actions}
class NothingSplitButton extends StatefulWidget {
  /// A grey button.
  const NothingSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.icon,
    this.menuLabel,
    this.style,
    this.menuStyle,
  }) : _primary = false;

  /// A main button, which is filled.
  const NothingSplitButton.primary({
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

  /// The label.
  final String label;

  /// Called when the label is pressed; null disables that side.
  final VoidCallback? onPressed;

  /// The actions in the menu.
  final List<NothingSplitAction> actions;

  /// The icon before the label.
  final Widget? icon;

  /// The name of the arrow for a screen reader.
  final String? menuLabel;

  /// Its style, over [NothingThemeData.buttonStyle]: the background, the text,
  /// the icon, the corners and the space inside.
  final NothingStyle? style;

  /// The style of the menu, over [NothingThemeData.menuStyle].
  final NothingStyle? menuStyle;

  @override
  State<NothingSplitButton> createState() => _NothingSplitButtonState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(IntProperty('actions', actions.length))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

class _NothingSplitButtonState extends State<NothingSplitButton> {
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

  NothingFace _face(NothingPart part) {
    final c = part.colors;
    return NothingFace(
      fill: widget._primary ? part.overSolid(c.main) : part.veil,
      line: widget._primary ? null : c.rim,
      radius: part.corners.control,
    );
  }

  Color _ink(NothingPart part) => part.ink(
    widget._primary ? part.colors.onMain : part.colors.ink,
    solid: widget._primary,
  );

  @override
  Widget build(BuildContext context) {
    final layers = [widget.style, NothingTheme.of(context).buttonStyle];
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
        final part = NothingPart(context, layers, {
          if (_over) WidgetState.hovered,
          if (_down) WidgetState.pressed,
          if (!_enabled) WidgetState.disabled,
        });
        return MouseRegion(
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
        );
      },
      buttonBuilder: (context, details) => _half(
        context,
        NothingPart(context, [
          for (final layer in layers) nothingItemStyle(layer),
        ], details.states),
        layers,
        details,
      ),
      itemBuilder: (context, action, states) => NothingMenuRow(
        label: Text(action.label),
        leading: action.leading,
        states: states,
        style: widget.menuStyle,
      ),
      surfaceBuilder: (context, info, items) =>
          nothingMenuList(info, items, style: widget.menuStyle),
    );
  }

  // The words or the arrow: a face of its own shows only where the keyboard
  // or a press is.
  Widget _half(
    BuildContext context,
    NothingPart part,
    List<NothingStyle?> layers,
    RawSplitButtonDetails details,
  ) {
    final main = details.part == RawSplitPart.main;
    final outer = NothingPart(context, layers, details.states);
    final ink = _ink(outer);
    final pressed = part.isPressed && !part.isDisabled;
    return NothingSurface(
      face: NothingFace(
        fill: ink.withValues(
          alpha: pressed || details.isOpen && !main ? 0.10 : 0,
        ),
        radius: outer.corners.control,
        opacity: part.isDisabled ? 0.38 : 1,
      ),
      child: NothingInnerRing(
        shows: part.isFocused,
        color: ink,
        radius: outer.corners.control,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: part.height,
            minWidth: part.height,
          ),
          child: Padding(
            padding: main
                ? outer.padding(
                    const EdgeInsetsDirectional.fromSTEB(17, 6, 13, 6),
                  )
                : EdgeInsets.zero,
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: nothingWords(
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
                    : NothingTheme.glyph(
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
      ),
    );
  }
}
