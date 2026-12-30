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

/// A small button at the end of a field: clear, show, open a calendar.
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
  /// A button that shows [icon].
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

  /// What it does, for a screen reader.
  final String semanticLabel;

  /// Called on a press; null turns it off.
  final VoidCallback? onPressed;

  /// Whether it is on, for one that toggles; null for one that acts.
  final bool? isSelected;

  /// Its look over [NothingThemeData.iconButtonStyle]: the face and the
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

/// How large a [NothingFieldButton] at [context] is to press. Not exported.
double nothingFieldKeyTarget(BuildContext context) =>
    RawTapTargets.of(context).inputOn() == RawInput.touch ? 44 : 30;

/// The face of a small button in a field. Not exported.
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

/// The box of a field that holds more than one line of text (a number with its
/// buttons, tags): its edge turns black while what is written in it has the
/// focus. A button in it has a ring of its own. Not exported.
class NothingWell extends StatefulWidget {
  /// A box round [child].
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

  /// Its styles, the first wins.
  final List<NothingStyle?> layers;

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

/// A line of typed text without a box of its own, for a [NothingWell]. Not
/// exported.
class NothingEntry extends StatelessWidget {
  /// A line for [controller].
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

  /// The text.
  final TextEditingController controller;

  /// The focus node.
  final FocusNode focusNode;

  /// Its styles, the first wins.
  final List<NothingStyle?> layers;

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

  /// What stands after the text; a press on it writes in the line too.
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

/// A part of a [NothingWell] that is edited without a caret, a day or an hour:
/// it stands on a grey piece while it is [active]. Not exported.
class NothingWellSpot extends StatelessWidget {
  /// A piece under [child].
  const NothingWellSpot({super.key, required this.active, required this.child});

  /// Whether it is the one edited.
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
