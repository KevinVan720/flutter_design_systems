import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show TextInputFormatter;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart' show NothingButton;
import 'common.dart';
import 'text_field.dart'
    show nothingEntry, nothingWellFace, nothingWellHeight, nothingWellRoom;

/// A small button at the end of a field, such as one that clears it.
///
/// ```dart
/// NothingTextField(
///   labelText: 'Address',
///   trailing: NothingFieldButton(
///     icon: const NothingIcon(NothingIcons.copy),
///     semanticLabel: 'Copy',
///     onPressed: copy,
///   ),
/// )
/// ```
///
/// {@category Inputs}
class NothingFieldButton extends StatelessWidget {
  /// A button with [icon].
  const NothingFieldButton({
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

  /// Its style, over [NothingThemeData.iconButtonStyle]: the background and the
  /// icon.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    semanticLabel: semanticLabel,
    semanticSelected: isSelected,
    selected: isSelected ?? false,
    builder: (context, states, _) => NothingPressable(
      minSize: Size.square(nothingFieldKeyTarget(context)),
      child: nothingFieldKey(context, icon, states, style: style),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

/// The size of the area of a [NothingFieldButton] that can be pressed.
double nothingFieldKeyTarget(BuildContext context) =>
    RawTapTargets.of(context).inputOn() == RawInput.touch ? 44 : 30;

/// What a small button in a field looks like.
Widget nothingFieldKey(
  BuildContext context,
  Widget icon,
  Set<WidgetState> states, {
  NothingStyle? style,
}) {
  final part = NothingPart(context, [
    for (final layer in [style, NothingTheme.of(context).iconButtonStyle])
      nothingItemStyle(layer),
  ], states);
  return part.surface(
    // The ring of focus stays clear of the field's own line.
    NothingFace(fill: part.veil, radius: part.corners.control, focusGap: 0),
    shrink: 0.9,
    child: SizedBox.square(
      dimension: math.max(
        part.isCompact ? 30 : 40,
        MediaQuery.textScalerOf(context).scale(part.isCompact ? 20 : 22) + 8,
      ),
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(
            color: part.iconInk(part.colors.inkMuted),
            size: part.isCompact ? 20 : 22,
          ),
          child: icon,
        ),
      ),
    ),
  );
}

/// The box of a field with more in it than one line of text, such as tags.
class NothingWell extends StatefulWidget {
  /// A box around [child].
  const NothingWell({
    super.key,
    required this.layers,
    this.enabled = true,
    this.isError = false,
    this.active = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    this.onTap,
    required this.child,
  });

  /// Its styles, of which the first wins.
  final List<NothingStyle?> layers;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it has an error.
  final bool isError;

  /// Whether it has the outline of the focus without it, as while a file is
  /// over it.
  final bool active;

  /// The space inside.
  final EdgeInsetsGeometry padding;

  /// Called when its empty space is pressed.
  final VoidCallback? onTap;

  /// What is in it.
  final Widget child;

  @override
  State<NothingWell> createState() => _NothingWellState();
}

class _NothingWellState extends State<NothingWell> {
  bool _hovered = false;
  bool _focused = false;

  @override
  void dispose() {
    FocusManager.instance.removeListener(_look);
    super.dispose();
  }

  void _hold(bool has) {
    // The focus goes from one thing to the next inside it.
    if (has) {
      FocusManager.instance.addListener(_look);
    } else {
      FocusManager.instance.removeListener(_look);
    }
    _look(has);
  }

  void _look([bool has = true]) {
    final at = FocusManager.instance.primaryFocus?.context;
    final on =
        has &&
        at?.findAncestorWidgetOfExactType<NothingButton>() == null &&
        at?.findAncestorWidgetOfExactType<NothingFieldButton>() == null;
    if (on != _focused) setState(() => _focused = on);
  }

  @override
  Widget build(BuildContext context) {
    final states = {
      if (_hovered) WidgetState.hovered,
      if (_focused || widget.active) WidgetState.focused,
      if (widget.isError || RawInputDecorator.isErrorOf(context))
        WidgetState.error,
      if (!widget.enabled) WidgetState.disabled,
    };
    final part = NothingPart(context, widget.layers, states);
    final Widget box = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: part.look.minimumSize?.width ?? 0,
        minHeight:
            part.look.minimumSize?.height ?? nothingWellHeight(context, part),
      ),
      child: Padding(
        padding: part.padding(nothingWellRoom(context, part, widget.padding)),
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
      onFocusChange: _hold,
      child: MouseRegion(
        cursor: widget.onTap == null || !widget.enabled
            ? MouseCursor.defer
            : SystemMouseCursors.text,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: NothingSurface(
          face: nothingWellFace(context, part),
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

/// A line of text that can be typed in a [NothingWell].
class NothingEntry extends StatelessWidget {
  /// A line with the text of [controller].
  const NothingEntry({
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
  });

  /// The text controller.
  final TextEditingController controller;

  /// The focus node.
  final FocusNode focusNode;

  /// Its styles, of which the first wins.
  final List<NothingStyle?> layers;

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

  /// The smallest size that can be pressed.
  final Size minSize;

  /// What is after the text. A press on it starts typing too.
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, layers, {
      if (!enabled) WidgetState.disabled,
    });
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
      cursorColor: part.colors.ink,
      cursorWidth: 1.5,
      builder: (context, details) {
        final line = nothingEntry(
          details,
          part,
          words,
          hintText: hintText,
          oneLine: true,
        );
        return Padding(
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
                    Expanded(child: line),
                    suffix!,
                  ],
                ),
        );
      },
    );
  }
}

/// A piece of a [NothingWell] that is changed without a cursor, such as a day
/// or an hour. It is grey while it is [active].
class NothingWellSpot extends StatelessWidget {
  /// Marks [child] as such a piece.
  const NothingWellSpot({super.key, required this.active, required this.child});

  /// Whether it is the one that is being changed.
  final bool active;

  /// What is edited.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final NothingThemeData(:colors, :corners) = NothingTheme.of(context);
    final disc = colors.disc;
    return NothingSurface(
      face: NothingFace(
        fill: active ? disc : disc.withValues(alpha: 0),
        radius: math.min(6, corners.control),
      ),
      child: child,
    );
  }
}
