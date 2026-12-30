import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show TextInputFormatter;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'focus_line.dart';
import 'text_field.dart' show weEntry, weWellFace;

/// A small button at the end of a field: clear, show, open a calendar.
///
/// ```dart
/// WeTextField(
///   labelText: 'Address',
///   trailing: WeFieldButton(
///     icon: const WeIcon(WeIcons.copy),
///     semanticLabel: 'Copy',
///     onPressed: copy,
///   ),
/// )
/// ```
///
/// {@category Inputs}
class WeFieldButton extends StatelessWidget {
  /// A button that shows [icon].
  const WeFieldButton({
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

  /// Its look over [WeThemeData.iconButtonStyle]: the face and the
  /// icon.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onFocusChange: context
        .getInheritedWidgetOfExactType<_WellScope>()
        ?.onButton,
    child: RawButton(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      semanticSelected: isSelected,
      selected: isSelected ?? false,
      builder: (context, states, _) => WePressable(
        minSize: Size.square(
          RawTapTargets.of(context).inputOn() == RawInput.touch ? 44 : 30,
        ),
        child: weFieldKey(context, icon, states, style: style),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// The room after a [WeFieldButton] at a field's end, so that its icon ends
/// where the arrows and the ticks of other rows do. Not exported.
double weKeySide(BuildContext context) =>
    weSide - (RawTapTargets.of(context).inputOn() == RawInput.touch ? 12 : 10);

/// The face of a small button in a field, [least] wide and high at least. Not
/// exported.
Widget weFieldKey(
  BuildContext context,
  Widget icon,
  Set<WidgetState> states, {
  WeStyle? style,
  Color? ink,
  double least = 40,
}) {
  final part = WePart(context, [
    for (final layer in [style, WeTheme.of(context).iconButtonStyle])
      weItemStyle(layer),
  ], states);
  final own = part.iconInk(ink ?? part.colors.inkMuted);
  return part.surface(
    WeFace(
      veil: part.isPressed ? null : part.veil,
      radius: part.corners.control,
    ),
    child: SizedBox.square(
      dimension: math.max(
        least,
        MediaQuery.textScalerOf(context).scale(20) + 8,
      ),
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(
            // Half as strong while it is held.
            color: part.isPressed ? own.withValues(alpha: own.a / 2) : own,
            size: 20,
          ),
          child: icon,
        ),
      ),
    ),
  );
}

/// The ground of a field that holds more than a line of text (a number with its
/// buttons, tags), with the field's name on it. Not exported.
class WeWell extends StatefulWidget {
  /// A box round [child].
  const WeWell({
    super.key,
    required this.layers,
    this.enabled = true,
    this.isError = false,
    this.active = false,
    this.padding = const EdgeInsets.symmetric(horizontal: weSide, vertical: 8),
    this.nameOver = false,
    this.named = true,
    this.whole = false,
    this.firstRow,
    this.lead = 0,
    this.writes = false,
    this.onTap,
    required this.child,
  });

  /// Its styles, the first wins.
  final List<WeStyle?> layers;

  /// Whether it can be used.
  final bool enabled;

  /// Whether what is in it is wrong.
  final bool isError;

  /// Whether it has its line without the focus: a file is held over it.
  final bool active;

  /// The room inside.
  final EdgeInsetsGeometry padding;

  /// Whether the field's name stands over what is in it.
  final bool nameOver;

  /// Whether it draws the field's name; else what is in it does.
  final bool named;

  /// Whether what is in it stays on one line, under the name where it has no
  /// room beside it.
  final bool whole;

  /// How high the first of its rows is, where it can have several: the name
  /// stands beside that one.
  final double? firstRow;

  /// How far before its words what is in it begins.
  final double lead;

  /// Whether a press on the field's name or its empty room goes to the first
  /// thing in it that is typed in.
  final bool writes;

  /// Called on a press on its empty room.
  final VoidCallback? onTap;

  /// What is in it.
  final Widget child;

  @override
  State<WeWell> createState() => _WeWellState();
}

class _WeWellState extends State<WeWell> {
  final FocusNode _inside = FocusNode(
    canRequestFocus: false,
    skipTraversal: true,
  );
  bool _hovered = false;
  bool _focused = false;
  // The buttons in it that have the focus: the line is theirs then.
  int _onButton = 0;

  void _button(bool has) {
    if (!mounted) return;
    setState(() => _onButton = math.max(0, _onButton + (has ? 1 : -1)));
  }

  @override
  void dispose() {
    _inside.dispose();
    super.dispose();
  }

  EdgeInsets _room(WePart part) {
    final room = part.padding(widget.padding);
    return part.direction == TextDirection.ltr
        ? room.copyWith(left: math.max(0, room.left - widget.lead))
        : room.copyWith(right: math.max(0, room.right - widget.lead));
  }

  void _write() => _inside.traversalDescendants.firstOrNull?.requestFocus();

  @override
  Widget build(BuildContext context) {
    final focused = _focused && _onButton == 0;
    final states = {
      if (_hovered) WidgetState.hovered,
      if (focused || widget.active) WidgetState.focused,
      if (widget.isError || RawInputDecorator.isErrorOf(context))
        WidgetState.error,
      if (!widget.enabled) WidgetState.disabled,
    };
    final part = WePart(context, widget.layers, states);
    final room = _room(part);
    final Widget box = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: part.look.minimumSize?.width ?? 0,
        minHeight:
            part.look.minimumSize?.height ?? weFieldHeight(context, part),
      ),
      child: Padding(
        padding: room,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: widget.named
              ? weNamed(
                  context,
                  over: widget.nameOver,
                  top: 8,
                  beside: math.max(0, weSide - room.top),
                  lead: widget.lead,
                  whole: widget.whole,
                  tuck: 4,
                  firstRow: widget.firstRow,
                  child: widget.child,
                )
              : widget.child,
        ),
      ),
    );
    final press = widget.onTap ?? (widget.writes ? _write : null);
    return Focus(
      focusNode: _inside,
      includeSemantics: false,
      onFocusChange: (has) => setState(() {
        _focused = has;
        if (!has) _onButton = 0;
      }),
      child: MouseRegion(
        cursor: press == null || !widget.enabled
            ? MouseCursor.defer
            : SystemMouseCursors.text,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: WeFocusLine(
          focused: focused,
          builder: (context, line) => WeSurface(
            face: weWellFace(context, part, line: line || widget.active),
            child: _WellScope(
              onButton: _button,
              child: press == null
                  ? box
                  : GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      excludeFromSemantics: true,
                      onTap: widget.enabled ? press : null,
                      child: box,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WellScope extends InheritedWidget {
  const _WellScope({required this.onButton, required super.child});

  // Told as a button takes the focus, and as it gives it away.
  final ValueChanged<bool> onButton;

  @override
  bool updateShouldNotify(_WellScope old) => false;
}

/// A line of typed text without a box of its own, for a [WeWell]. Not
/// exported.
class WeEntry extends StatelessWidget {
  /// A line for [controller].
  const WeEntry({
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
    this.padding = EdgeInsets.zero,
    this.minSize = Size.zero,
    this.suffix,
    this.named = false,
  });

  /// The text.
  final TextEditingController controller;

  /// The focus node.
  final FocusNode focusNode;

  /// Its styles, the first wins.
  final List<WeStyle?> layers;

  /// Shown while it is empty.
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

  /// The room round it that is pressed to write in it.
  final EdgeInsetsGeometry padding;

  /// The least room that takes a press for it.
  final Size minSize;

  /// Whether the field's name stands before it, so that a press there writes in
  /// it.
  final bool named;

  /// What stands after the text; a press on it writes in the line too.
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    final part = WePart(context, layers, {if (!enabled) WidgetState.disabled});
    final words = part.text(part.type.body, part.ink(part.colors.ink));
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
      cursorColor: part.colors.accent,
      builder: (context, details) {
        final line = weEntry(
          details,
          part,
          words,
          hintText: hintText,
          oneLine: true,
        );
        final entry = Padding(
          padding: padding,
          child: suffix == null
              ? ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: minSize.width,
                    minHeight: minSize.height,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: 1,
                    heightFactor: 1,
                    child: line,
                  ),
                )
              : Row(
                  spacing: 6,
                  children: [
                    Flexible(child: IntrinsicWidth(child: line)),
                    suffix!,
                  ],
                ),
        );
        return named
            ? Padding(
                padding: const EdgeInsetsDirectional.only(start: weSide),
                child: weNamed(context, child: entry),
              )
            : entry;
      },
    );
  }
}

/// A part of a [WeWell] that is edited without a caret, a day or an hour:
/// it stands on a grey piece while it is [active]. Not exported.
class WeWellSpot extends StatelessWidget {
  /// A piece under [child].
  const WeWellSpot({super.key, required this.active, required this.child});

  /// Whether it is the one edited.
  final bool active;

  /// What is edited.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = WeTheme.of(context);
    return WeSurface(
      face: WeFace(
        fill: active ? theme.colors.line : const Color(0x00000000),
        radius: theme.corners.tag,
      ),
      child: child,
    );
  }
}
