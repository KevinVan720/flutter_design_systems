import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'select.dart';

/// One action behind the arrow of a [WeSplitButton].
///
/// {@category Actions}
typedef WeSplitAction = RawSplitAction;

/// A button with an arrow beside it: the button does the usual thing, the
/// arrow opens the others.
///
/// [WeSplitButton.primary] is the page's main action, on green.
///
/// ```dart
/// WeSplitButton(
///   label: 'Export',
///   onPressed: exportPdf,
///   actions: [
///     WeSplitAction(label: 'As a table', onPressed: exportTable),
///   ],
/// )
/// ```
///
/// {@category Actions}
class WeSplitButton extends StatefulWidget {
  /// A grey one.
  const WeSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.icon,
    this.menuLabel,
    this.style,
    this.menuStyle,
  }) : _primary = false;

  /// The main action, on green.
  const WeSplitButton.primary({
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
  final List<WeSplitAction> actions;

  /// An icon before the words.
  final Widget? icon;

  /// What a screen reader says for the arrow.
  final String? menuLabel;

  /// Its look over [WeThemeData.buttonStyle]: the ground, the
  /// words, the icon, the corner and the padding.
  final WeStyle? style;

  /// The menu's look over [WeThemeData.menuStyle].
  final WeStyle? menuStyle;

  @override
  State<WeSplitButton> createState() => _WeSplitButtonState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(IntProperty('actions', actions.length))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

class _WeSplitButtonState extends State<WeSplitButton> {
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

  WeFace _face(WePart part) {
    final c = part.colors;
    return WeFace(
      fill: widget._primary && !part.isDisabled ? c.accent : c.fill,
      radius: part.corners.control,
    );
  }

  Color _ink(WePart part) =>
      part.ink(widget._primary ? part.colors.onAccent : part.colors.ink);

  @override
  Widget build(BuildContext context) {
    final layers = [widget.style, WeTheme.of(context).buttonStyle];
    return RawSplitButton(
      label: widget.label,
      onPressed: widget.onPressed,
      actions: widget.actions,
      menuLabel: widget.menuLabel,
      minimumSize: Size.zero,
      placement: const RawPopoverPlacement(
        align: RawPopoverAlign.end,
        gap: 4,
        matchAnchorWidth: false,
        maxWidth: 320,
      ),
      layoutBuilder: (context, main, arrow) {
        final part = WePart(context, layers, {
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
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: ColoredBox(
                        color: _ink(part).withValues(alpha: 0.2),
                        child: const SizedBox(width: weLine),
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
        WePart(context, [
          for (final layer in layers) weItemStyle(layer),
        ], details.states),
        layers,
        details,
      ),
      itemBuilder: (context, action, states) => WeMenuRow(
        lined: action != widget.actions.first,
        label: Text(action.label),
        leading: action.leading,
        states: states,
        style: widget.menuStyle,
      ),
      surfaceBuilder: (context, info, items) =>
          weMenuList(info, items, style: widget.menuStyle),
    );
  }

  // The words or the arrow: what is held or has the focus shows by itself.
  Widget _half(
    BuildContext context,
    WePart part,
    List<WeStyle?> layers,
    RawSplitButtonDetails details,
  ) {
    final main = details.part == RawSplitPart.main;
    final outer = WePart(context, layers, details.states);
    final ink = _ink(outer);
    final half = WeSurface(
      face: WeFace(
        veil: widget._primary ? part.mask : part.veil,
        // Of the button's corners each half has its own two.
        corners: BorderRadiusDirectional.horizontal(
          start: main ? Radius.circular(outer.corners.control) : Radius.zero,
          end: main ? Radius.zero : Radius.circular(outer.corners.control),
        ).resolve(outer.direction),
        focus: part.isFocused && !part.isDisabled,
        focusGap: -4,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: part.height,
          minWidth: part.height,
        ),
        child: Padding(
          padding: main
              ? outer.padding(
                  const EdgeInsetsDirectional.fromSTEB(24, 6, 16, 6),
                )
              : EdgeInsets.zero,
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: weWords(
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
                  : WeTheme.glyph(
                      context,
                      details.isOpen ? RawGlyph.collapse : RawGlyph.expand,
                    ),
              style: outer.text(outer.theme.textTheme.label, ink),
              icon: outer.iconInk(ink),
              iconSize: outer.look.iconSize ?? 20,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
    if (!widget._primary) return half;
    // On the green the line of focus is black in the dark look too.
    return WeTheme(
      data: outer.theme.copyWith(
        colors: outer.colors.copyWith(ink: const Color(0xFF000000)),
      ),
      child: half,
    );
  }
}
