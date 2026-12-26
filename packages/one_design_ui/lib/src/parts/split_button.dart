import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'select.dart';

/// One action behind the arrow of an [OneSplitButton].
///
/// {@category Actions}
typedef OneSplitAction = RawSplitAction;

/// A button with an arrow beside it: the button does the usual thing, the
/// arrow opens the others.
///
/// [OneSplitButton.primary] is the page's main action, in the accent.
///
/// ```dart
/// OneSplitButton(
///   label: 'Export',
///   onPressed: exportPdf,
///   actions: [
///     OneSplitAction(label: 'As a table', onPressed: exportTable),
///   ],
/// )
/// ```
///
/// {@category Actions}
class OneSplitButton extends StatefulWidget {
  /// A grey one.
  const OneSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.icon,
    this.menuLabel,
    this.size = OneButtonSize.large,
    this.style,
    this.menuStyle,
  }) : _primary = false;

  /// The main action, in the accent.
  const OneSplitButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.icon,
    this.menuLabel,
    this.size = OneButtonSize.large,
    this.style,
    this.menuStyle,
  }) : _primary = true;

  final bool _primary;

  /// The words.
  final String label;

  /// Called on a press on the words; null turns them off.
  final VoidCallback? onPressed;

  /// What the arrow opens.
  final List<OneSplitAction> actions;

  /// An icon before the words.
  final Widget? icon;

  /// What a screen reader says for the arrow.
  final String? menuLabel;

  /// How high it is.
  final OneButtonSize size;

  /// Its look over [OneThemeData.buttonStyle]: the levers, the face, the
  /// words, the icon, the corner and the padding.
  final OneStyle? style;

  /// The menu's look over [OneThemeData.menuStyle].
  final OneStyle? menuStyle;

  @override
  State<OneSplitButton> createState() => _OneSplitButtonState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(IntProperty('actions', actions.length))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

class _OneSplitButtonState extends State<OneSplitButton> {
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

  bool get _isLarge => widget.size == OneButtonSize.large;

  OneFace _face(OnePart part) {
    final radius = _isLarge ? 16.0 : 100.0;
    final smooth = _isLarge ? OneFace.running : 0.0;
    return widget._primary
        ? oneAccentFace(part, radius: radius, smooth: smooth)
        : OneFace(
            fill: part.ground.fillColor(part.colors),
            radius: radius,
            smooth: smooth,
          );
  }

  Color _ink(OnePart part) => widget._primary
      ? part.isDisabled
            ? part.onAccent.withValues(alpha: part.colors.isDark ? 0.35 : 0.85)
            : part.look.foregroundColor ?? part.onAccent
      : part.ink(part.colors.ink);

  @override
  Widget build(BuildContext context) {
    final layers = [widget.style, OneTheme.of(context).buttonStyle];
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
        final part = OnePart(context, layers, {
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
                      padding: const EdgeInsets.symmetric(vertical: 9),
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
        OnePart(context, [
          for (final layer in layers) oneItemStyle(layer),
        ], details.states),
        layers,
        details,
      ),
      itemBuilder: (context, action, states) => OneMenuRow(
        label: Text(action.label),
        leading: action.leading,
        states: states,
        style: widget.menuStyle,
      ),
      surfaceBuilder: (context, info, items) =>
          oneMenuList(info, items, style: widget.menuStyle),
    );
  }

  // The words or the arrow: a face of its own shows only where the keyboard
  // or a press is.
  Widget _half(
    BuildContext context,
    OnePart part,
    List<OneStyle?> layers,
    RawSplitButtonDetails details,
  ) {
    final main = details.part == RawSplitPart.main;
    final outer = OnePart(context, layers, details.states);
    final ink = _ink(outer);
    final height = part.height(widget.size.height);
    return OneSurface(
      states: part.states,
      feel: part.feel,
      face: OneFace(
        fill: ink.withValues(alpha: details.isOpen && !main ? 0.08 : 0),
        radius: _isLarge ? 16 : 100,
        smooth: _isLarge ? OneFace.running : 0,
        lineGap: widget._primary ? 2.5 : -2,
        line: part.isFocused ? 1 : 0,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: outer.look.minimumSize?.height ?? height,
          minWidth: height,
        ),
        child: Padding(
          padding: main
              ? outer.padding(
                  const EdgeInsetsDirectional.fromSTEB(20, 5, 16, 5),
                )
              : EdgeInsets.zero,
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: oneWords(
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
                  : OneTheme.glyph(
                      context,
                      details.isOpen ? RawGlyph.collapse : RawGlyph.expand,
                    ),
              style: outer
                  .text(
                    widget.size == OneButtonSize.small
                        ? outer.theme.textTheme.control
                        : outer.theme.textTheme.label,
                    ink,
                  )
                  .copyWith(color: ink),
              icon: outer.iconInk(ink),
              iconSize: outer.look.iconSize ?? 20,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
