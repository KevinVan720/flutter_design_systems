import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show TextInputFormatter;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'text_field.dart' show hyperEntry, hyperWellFace;

/// A small button at the end of a field: clear, show, open a calendar.
///
/// ```dart
/// HyperTextField(
///   labelText: 'Address',
///   trailing: HyperFieldButton(
///     icon: const HyperIcon(HyperIcons.copy),
///     semanticLabel: 'Copy',
///     onPressed: copy,
///   ),
/// )
/// ```
///
/// {@category Inputs}
class HyperFieldButton extends StatelessWidget {
  /// A button that shows [icon].
  const HyperFieldButton({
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

  /// Its look over [HyperThemeData.iconButtonStyle]: the feel, the face
  /// and the icon.
  final HyperStyle? style;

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
      builder: (context, states, _) => HyperPressable(
        minSize: Size.square(hyperKeyExtent(context)),
        child: hyperFieldKey(context, icon, states, style: style),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// How high and wide a [HyperFieldButton] is to press. Not exported.
double hyperKeyExtent(BuildContext context) =>
    RawTapTargets.of(context).inputOn() == RawInput.touch ? 44 : 30;

/// The room after a [HyperFieldButton] at a field's end, so that its icon ends
/// where the arrows of a select do. Not exported.
double hyperKeySide(BuildContext context) =>
    RawTapTargets.of(context).inputOn() == RawInput.touch ? 3 : 10;

/// The face of a small button in a field. Not exported.
Widget hyperFieldKey(
  BuildContext context,
  Widget icon,
  Set<WidgetState> states, {
  HyperStyle? style,
}) {
  final part = HyperPart(context, [
    for (final layer in [style, HyperTheme.of(context).iconButtonStyle])
      hyperItemStyle(layer),
  ], states);
  final c = part.colors;
  return part.surface(
    HyperFace(fill: c.wash.withValues(alpha: 0), radius: 14),
    child: SizedBox.square(
      dimension: 28,
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(color: part.iconInk(c.inkMuted), size: 20),
          child: icon,
        ),
      ),
    ),
  );
}

/// The box of a field that holds more than one line of text (a number with its
/// buttons, tags): a line in the accent goes round it while something in it has
/// the focus. Not exported.
class HyperWell extends StatefulWidget {
  /// A box round [child].
  const HyperWell({
    super.key,
    required this.layers,
    this.enabled = true,
    this.isError = false,
    this.active = false,
    this.takesCaret = true,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    this.onTap,
    required this.child,
  });

  /// Its styles, the first wins.
  final List<HyperStyle?> layers;

  /// Whether it can be used.
  final bool enabled;

  /// Whether what is in it is wrong.
  final bool isError;

  /// Whether it has its line without the focus: a file is held over it.
  final bool active;

  /// Whether something in it is written in: its line says that the caret is
  /// there.
  final bool takesCaret;

  /// The room inside.
  final EdgeInsetsGeometry padding;

  /// Called on a press on its empty room.
  final VoidCallback? onTap;

  /// What is in it.
  final Widget child;

  @override
  State<HyperWell> createState() => _HyperWellState();
}

class _HyperWellState extends State<HyperWell> {
  bool _focused = false;

  // How many of its buttons have the focus: one, or for a moment two. Such a
  // button has a line of its own.
  int _onButton = 0;

  void _button(bool has) {
    if (!mounted) return;
    setState(() => _onButton = math.max(0, _onButton + (has ? 1 : -1)));
  }

  @override
  Widget build(BuildContext context) {
    final states = {
      if (widget.active || widget.takesCaret && _focused && _onButton == 0)
        WidgetState.focused,
      if (widget.isError || RawInputDecorator.isErrorOf(context))
        WidgetState.error,
      if (!widget.enabled) WidgetState.disabled,
    };
    final part = HyperPart(context, widget.layers, states);
    final Widget box = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: part.look.minimumSize?.width ?? 0,
        minHeight:
            part.look.minimumSize?.height ?? hyperFieldHeight(context, part),
      ),
      child: Padding(
        padding: part.padding(widget.padding),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: _WellScope(onButton: _button, child: widget.child),
        ),
      ),
    );
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (has) => setState(() {
        _focused = has;
        // A button that was taken away with the focus on it doesn't say so.
        if (!has) _onButton = 0;
      }),
      child: MouseRegion(
        opaque: false,
        cursor: widget.onTap == null || !widget.enabled
            ? MouseCursor.defer
            : SystemMouseCursors.text,
        child: HyperSurface(
          states: states,
          feel: part.feel,
          washes: false,
          face: hyperWellFace(part),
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
    );
  }
}

// The box round a field's small buttons.
class _WellScope extends InheritedWidget {
  const _WellScope({required this.onButton, required super.child});

  // Told as a button takes the focus, and as it gives it away.
  final ValueChanged<bool> onButton;

  @override
  bool updateShouldNotify(_WellScope old) => false;
}

/// A line of typed text without a box of its own, for a [HyperWell]. Not
/// exported.
class HyperEntry extends StatefulWidget {
  /// A line for [controller].
  const HyperEntry({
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
    this.suffix,
  });

  /// The text.
  final TextEditingController controller;

  /// The focus node.
  final FocusNode focusNode;

  /// Its styles, the first wins.
  final List<HyperStyle?> layers;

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

  /// What stands after the text; a press on it writes in the line too.
  final Widget? suffix;

  @override
  State<HyperEntry> createState() => _HyperEntryState();
}

class _HyperEntryState extends State<HyperEntry> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, widget.layers, {
      if (!widget.enabled) WidgetState.disabled,
    });
    final words = part.text(
      part.theme.textTheme.body,
      part.ink(part.colors.ink),
    );
    return RawTextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      hintText: widget.hintText,
      keyboardType: widget.keyboardType,
      inputFormatters: widget.inputFormatters,
      enabled: widget.enabled,
      onEditingComplete: widget.onEditingComplete,
      onSubmitted: widget.onSubmitted,
      scrollController: _scroll,
      style: words,
      cursorColor: part.accent,
      cursorWidth: 2,
      builder: (context, details) => Padding(
        padding: widget.padding,
        child: Row(
          children: [
            Expanded(
              child: hyperEntry(
                details,
                part,
                words,
                hintText: widget.hintText,
                oneLine: true,
              ),
            ),
            if (widget.suffix case final after?) ...[
              const SizedBox(width: 8),
              after,
            ],
          ],
        ),
      ),
    );
  }
}

/// A part of a [HyperWell] that is edited without a caret, a day or an hour: it
/// lies on a pale piece of the accent while it is [active]. Not exported.
class HyperWellSpot extends StatelessWidget {
  /// A place under [child].
  const HyperWellSpot({super.key, required this.active, required this.child});

  /// Whether it is edited now.
  final bool active;

  /// What is edited.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, const [], const {});
    return HyperSurface(
      washes: false,
      face: HyperFace(
        fill: part.accent.withValues(alpha: active ? 0.4 : 0),
        radius: 6,
      ),
      child: child,
    );
  }
}
