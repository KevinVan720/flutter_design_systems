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
import 'field.dart' show OneTypedFocus;
import 'text_field.dart' show OneFieldLine, oneEntry;

/// A small button at the end of a field: clear, show, open a calendar.
///
/// ```dart
/// OneTextField(
///   labelText: 'Address',
///   trailing: OneFieldButton(
///     icon: const OneIcon(OneIcons.copy),
///     semanticLabel: 'Copy',
///     onPressed: copy,
///   ),
/// )
/// ```
///
/// {@category Inputs}
class OneFieldButton extends StatelessWidget {
  /// A button that shows [icon].
  const OneFieldButton({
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

  /// Its look over [OneThemeData.iconButtonStyle]: the feel, the face
  /// and the icon.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    semanticLabel: semanticLabel,
    semanticSelected: isSelected,
    selected: isSelected ?? false,
    builder: (context, states, _) {
      final face = oneFieldKey(context, icon, states, style: style);
      final isLast = OneFieldEnd.of(context);
      return OnePressable(
        minSize: Size.square(oneFieldKeyTarget(context)),
        alignment: isLast
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.center,
        child: isLast ? oneAtLineEnd(context, face) : face,
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

/// How large an [OneFieldButton] at [context] is to press. Not exported.
double oneFieldKeyTarget(BuildContext context) =>
    RawTapTargets.of(context).inputOn() == RawInput.touch ? 44 : 30;

/// Marks what stands last in a field: the sign of an [OneFieldButton] in [child]
/// ends where the field's line does, not the room round it for a finger. Not
/// exported.
class OneFieldEnd extends InheritedWidget {
  /// [child] at the end of a field.
  const OneFieldEnd({super.key, required super.child});

  /// Whether [context] is at the end of a field.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OneFieldEnd>() != null;

  @override
  bool updateShouldNotify(OneFieldEnd old) => false;
}

// The face of a small button and the sign on it.
const double _keySize = 28, _signSize = 20;

/// [key], a small button's face, moved on by the room between its sign and its
/// side. Not exported.
Widget oneAtLineEnd(BuildContext context, Widget key, {bool? scales}) {
  final grows = scales ?? IconTheme.of(context).applyTextScaling ?? false;
  final sign = grows
      ? MediaQuery.textScalerOf(context).scale(_signSize)
      : _signSize;
  final room = math.max(0.0, (_keySize - sign) / 2);
  return Transform.translate(
    offset: Offset(
      Directionality.of(context) == TextDirection.ltr ? room : -room,
      0,
    ),
    child: key,
  );
}

/// The face of a small button in a field. Not exported.
Widget oneFieldKey(
  BuildContext context,
  Widget icon,
  Set<WidgetState> states, {
  OneStyle? style,
}) {
  final part = OnePart(context, [
    for (final layer in [style, OneTheme.of(context).iconButtonStyle])
      oneItemStyle(layer),
  ], states);
  final c = part.colors;
  return part.surface(
    OneFace(fill: c.wash.withValues(alpha: 0), radius: 14),
    child: SizedBox.square(
      dimension: _keySize,
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(
            // Over the foot of a page it is as dark as a bar's.
            color: part.iconInk(OneAtFoot.of(context) ? c.ink : c.inkMuted),
            size: _signSize,
          ),
          child: icon,
        ),
      ),
    ),
  );
}

/// A field that holds more than one line of text (a number with its buttons,
/// tags): the line under it gets darker while what is written in it has the focus.
/// Not exported.
class OneWell extends StatefulWidget {
  /// A box round [child].
  const OneWell({
    super.key,
    required this.layers,
    this.enabled = true,
    this.isError = false,
    this.active = false,
    this.padding = const EdgeInsets.symmetric(vertical: 6),
    this.onTap,
    required this.child,
  });

  /// Its styles, the first wins.
  final List<OneStyle?> layers;

  /// Whether it can be used.
  final bool enabled;

  /// Whether what is in it is wrong.
  final bool isError;

  /// Whether it has its line without the focus: a file is held over it.
  final bool active;

  /// The room inside.
  final EdgeInsetsGeometry padding;

  /// Called on a press on its empty room.
  final VoidCallback? onTap;

  /// What is in it.
  final Widget child;

  @override
  State<OneWell> createState() => _OneWellState();
}

class _OneWellState extends State<OneWell> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onFocusChange: (focused) => setState(() => _focused = focused),
    child: OneTypedFocus(
      hasFocus: _focused,
      // A button in it has an outline of its own.
      builder: _well,
    ),
  );

  Widget _well(BuildContext context, bool isTyped) {
    final states = {
      if (isTyped || widget.active) WidgetState.focused,
      if (widget.isError || RawInputDecorator.isErrorOf(context))
        WidgetState.error,
      if (!widget.enabled) WidgetState.disabled,
    };
    final part = OnePart(context, widget.layers, states);
    final own = widget.padding.resolve(part.direction);
    final Widget box = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: part.look.minimumSize?.width ?? 0,
        minHeight:
            part.look.minimumSize?.height ?? oneFieldHeight(context, part),
      ),
      child: Padding(
        padding: part.padding(
          own.horizontal > 0
              ? own
              : own + EdgeInsets.symmetric(horizontal: part.fieldInset),
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: widget.child,
        ),
      ),
    );
    return MouseRegion(
      // Hit where what is in it is hit: a field sends a press beside its words on
      // to them, once.
      hitTestBehavior: HitTestBehavior.translucent,
      cursor: widget.onTap == null || !widget.enabled
          ? MouseCursor.defer
          : SystemMouseCursors.text,
      child: OneFieldLine(
        part: part,
        child: widget.onTap == null
            ? box
            : GestureDetector(
                behavior: HitTestBehavior.translucent,
                excludeFromSemantics: true,
                onTap: widget.enabled ? widget.onTap : null,
                child: box,
              ),
      ),
    );
  }
}

/// A line of typed text without a box of its own, for a [OneWell]. Not
/// exported.
class OneEntry extends StatefulWidget {
  /// A line for [controller].
  const OneEntry({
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
  final List<OneStyle?> layers;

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
  State<OneEntry> createState() => _OneEntryState();
}

class _OneEntryState extends State<OneEntry> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, widget.layers, {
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
      scrollPadding: oneRoomRoundLine(context),
      style: words,
      cursorColor: part.accent,
      cursorWidth: 2,
      builder: (context, details) => Padding(
        padding: widget.padding,
        child: Row(
          children: [
            Expanded(
              child: oneEntry(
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

/// A part of a [OneWell] that is edited without a caret, a day or an hour: it
/// lies on a pale piece of the accent while it is [active]. Not exported.
class OneWellSpot extends StatelessWidget {
  /// A place under [child].
  const OneWellSpot({super.key, required this.active, required this.child});

  /// Whether it is edited now.
  final bool active;

  /// What is edited.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, const [], const {});
    return OneSurface(
      washes: false,
      face: OneFace(
        fill: part.accent.withValues(alpha: active ? 0.26 : 0),
        radius: 6,
      ),
      child: child,
    );
  }
}
