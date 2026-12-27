import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show TextInputFormatter;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/surface.dart';
import '../light/touch.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'text_field.dart' show backlitEntry, backlitFieldHeight, backlitWellFace;

/// A small button at the end of a field: clear, show, open a calendar.
///
/// ```dart
/// BacklitTextField(
///   labelText: 'Address',
///   trailing: BacklitFieldButton(
///     icon: const BacklitIcon(BacklitIcons.copy),
///     semanticLabel: 'Copy',
///     onPressed: copy,
///   ),
/// )
/// ```
///
/// {@category Inputs}
class BacklitFieldButton extends StatelessWidget {
  /// A button that shows [icon].
  const BacklitFieldButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.isSelected,
    this.style,
  });

  /// The icon.
  final Widget icon;

  /// What it does, for a screen reader.
  final String semanticLabel;

  /// Called on a press; null turns it off.
  final VoidCallback? onPressed;

  /// Whether it is on, for one that toggles; null for one that acts.
  final bool? isSelected;

  /// Its look over [BacklitThemeData.iconButtonStyle]: the light, the face and
  /// the icon.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    semanticLabel: semanticLabel,
    semanticSelected: isSelected,
    selected: isSelected ?? false,
    builder: (context, states, _) => BacklitPressable(
      minSize: Size.square(
        RawTapTargets.of(context).inputOn() == RawInput.touch ? 44 : 34,
      ),
      child: backlitFieldKey(context, icon, states, style: style),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

/// The face of a small button in a field. Not exported.
Widget backlitFieldKey(
  BuildContext context,
  Widget icon,
  Set<WidgetState> states, {
  BacklitStyle? style,
}) {
  final part = BacklitPart(context, [
    for (final layer in [style, BacklitTheme.of(context).iconButtonStyle])
      backlitItemStyle(layer),
  ], states);
  final c = part.colors;
  return part.surface(
    BacklitFace(
      fill: part.isPressed ? c.raisedOver : c.raised,
      radius: 19,
      // The wall under it is the field's: it shows by itself, without light.
      touch: 0,
      opacity: part.isOver || part.isFocused ? 1 : 0,
    ),
    child: SizedBox.square(
      dimension: part.isTouch ? 36 : 32,
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(
            color: part.iconInk(part.isOver ? c.ink : c.inkMuted),
            size: 18,
          ),
          child: icon,
        ),
      ),
    ),
  );
}

/// The opening of a field that holds more than one line of text (a number with
/// its buttons, tags), with light round its rim while something in it has the
/// focus. Not exported.
class BacklitWell extends StatefulWidget {
  /// A box round [child].
  const BacklitWell({
    super.key,
    required this.layers,
    this.enabled = true,
    this.isError = false,
    this.active = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    this.onTap,
    required this.child,
  });

  /// Its styles, the first wins.
  final List<BacklitStyle?> layers;

  /// Whether it can be used.
  final bool enabled;

  /// Whether what is in it is wrong.
  final bool isError;

  /// Whether it is lit without the focus: a file is held over it.
  final bool active;

  /// The room inside.
  final EdgeInsetsGeometry padding;

  /// Called on a press on its empty room.
  final VoidCallback? onTap;

  /// What is in it.
  final Widget child;

  @override
  State<BacklitWell> createState() => _BacklitWellState();
}

class _BacklitWellState extends State<BacklitWell> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final states = {
      if (_hovered) WidgetState.hovered,
      if (_focused || widget.active) WidgetState.focused,
      if (widget.isError || RawInputDecorator.isErrorOf(context))
        WidgetState.error,
      if (!widget.enabled) WidgetState.disabled,
    };
    final part = BacklitPart(context, widget.layers, states);
    final Widget box = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: part.look.minimumSize?.width ?? 0,
        minHeight: part.look.minimumSize?.height ?? backlitFieldHeight,
      ),
      child: Padding(
        padding: part.padding(widget.padding),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: widget.child,
        ),
      ),
    );
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (has) => setState(() => _focused = has),
      child: MouseRegion(
        opaque: false,
        cursor: widget.onTap == null || !widget.enabled
            ? MouseCursor.defer
            : SystemMouseCursors.text,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: BacklitTouch(
          child: BacklitSurface(
            states: states,
            effects: part.effects,
            face: backlitWellFace(part),
            child: widget.onTap == null
                ? box
                : GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    excludeFromSemantics: true,
                    onTap: widget.enabled ? widget.onTap : null,
                    child: box,
                  ),
          ),
        ),
      ),
    );
  }
}

/// A line of typed text without a box of its own, for a [BacklitWell]. Not
/// exported.
class BacklitEntry extends StatelessWidget {
  /// A line for [controller].
  const BacklitEntry({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.layers,
    this.hintText,
    this.keyboardType,
    this.inputFormatters,
    this.onEditingComplete,
    this.onSubmitted,
    this.enabled = true,
  });

  /// Its text.
  final TextEditingController controller;

  /// Its focus.
  final FocusNode focusNode;

  /// Its styles, the first wins.
  final List<BacklitStyle?> layers;

  /// The words while it is empty.
  final String? hintText;

  /// The on-screen keyboard.
  final TextInputType? keyboardType;

  /// What changes the text as it is typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Called when the keyboard's done is pressed.
  final VoidCallback? onEditingComplete;

  /// Called with the text on Enter.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final part = BacklitPart(context, layers, {
      if (!enabled) WidgetState.disabled,
    });
    final words = part.text(
      part.theme.textTheme.body,
      part.ink(part.colors.ink),
    );
    return RawTextField(
      controller: controller,
      focusNode: focusNode,
      hintText: hintText,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      enabled: enabled,
      onEditingComplete: onEditingComplete,
      onSubmitted: onSubmitted,
      style: words,
      cursorColor: part.colors.ink,
      cursorWidth: 1.5,
      builder: (context, details) =>
          backlitEntry(details, part, words, hintText: hintText, oneLine: true),
    );
  }
}
