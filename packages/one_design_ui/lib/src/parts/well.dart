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

/// A small button at the end of a field, such as one that clears it.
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
  /// A button with [icon].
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

  /// The name for a screen reader.
  final String semanticLabel;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// Whether it is on; null for a button that is never on or off.
  final bool? isSelected;

  /// Its style, over [OneThemeData.iconButtonStyle]: the background and the icon.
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

/// The size of the area of a [OneFieldButton] that can be pressed.
double oneFieldKeyTarget(BuildContext context) =>
    RawTapTargets.of(context).inputOn() == RawInput.touch ? 44 : 30;

/// Marks what is last in a field, so that the icon of a [OneFieldButton] in [child] ends where the field's line does.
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

/// [key], the surface of a small button, moved so that its icon is at the end of the line.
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

/// What a small button in a field looks like.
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

/// A field with more in it than one line of text, such as tags.
class OneWell extends StatefulWidget {
  /// A box around [child].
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

  /// Its styles, of which the first wins.
  final List<OneStyle?> layers;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it has an error.
  final bool isError;

  /// Whether it has the outline of the focus without it, as while a file is over it.
  final bool active;

  /// The space inside.
  final EdgeInsetsGeometry padding;

  /// Called when its empty space is pressed.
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

/// A line of typed text without a box, for a [OneWell].
class OneEntry extends StatefulWidget {
  /// A line with the text of [controller].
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

  /// The text controller.
  final TextEditingController controller;

  /// The focus node.
  final FocusNode focusNode;

  /// Its styles, of which the first wins.
  final List<OneStyle?> layers;

  /// Shown while it is empty.
  final String? hintText;

  /// The kind of keyboard.
  final TextInputType? keyboardType;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Called when the keyboard's action button is pressed.
  final VoidCallback? onEditingComplete;

  /// Called with the text when Enter is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// The space around the text, which can be pressed too.
  final EdgeInsetsGeometry padding;

  /// What is after the text. A press on it starts typing too.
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

/// A piece of a [OneWell] that is changed without a cursor, such as a day or an hour. It has a pale background while it
/// is [active].
class OneWellSpot extends StatelessWidget {
  /// Marks [child] as such a piece.
  const OneWellSpot({super.key, required this.active, required this.child});

  /// Whether it is the one that is being changed.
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
