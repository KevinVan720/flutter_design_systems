/// The box of Sketch's fields, for every component that has one, such as a
/// select or a date field.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../editing.dart';
import '../pencil.dart';
import '../theme.dart';
import 'styled.dart';
import 'words.dart';

/// The box of a field, with its outline, focus and error.
class SketchFieldBox extends StatelessWidget {
  /// A box round [child].
  const SketchFieldBox({
    super.key,
    required this.child,
    this.enabled = true,
    this.focused = false,
    this.focusShown = false,
    this.hovered = false,
    this.isError = false,
    this.minHeight,
    this.seed,
    this.corners,
    this.padding = const EdgeInsetsDirectional.symmetric(horizontal: 14),
    this.style,
  });

  /// What is inside.
  final Widget child;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it has the focus.
  final bool focused;

  /// Whether the keyboard moved the focus here; the outline is then drawn
  /// twice.
  final bool focusShown;

  /// Whether the mouse is over it.
  final bool hovered;

  /// Whether its value is wrong.
  final bool isError;

  /// The smallest height; null uses the theme's field height.
  final double? minHeight;

  /// The number that decides how the outline wobbles; the same number draws the
  /// same line.
  final int? seed;

  /// Its corners, in place of the theme's.
  final RawCorners? corners;

  /// The space inside; [RawStyle.padding] replaces it.
  final EdgeInsetsGeometry padding;

  /// The style, already resolved for its state.
  final RawStyleOf? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = style ?? const RawStyleOf([], {});
    final states = <WidgetState>{
      ...layered.states,
      if (!enabled) WidgetState.disabled,
      if (focused) WidgetState.focused,
      if (hovered) WidgetState.hovered,
      if (isError) WidgetState.error,
    };
    final height = minHeight ?? sketchGrownHeight(context, theme.fieldHeight);
    // Held (a field that opens a choice, as a button is): the pencil's wash
    // and the line pressed harder, as soon as the finger is down.
    final pressed = enabled && states.contains(WidgetState.pressed);
    return ConstrainedBox(
      constraints: sketchConstraints(layered, minHeight: height),
      child: sketchLayers(
        layered,
        states,
        SketchFrame(
          seed: seed,
          spring: sketchSpring(layered),
          decoration: sketchDecoration(
            theme,
            layered,
            SketchDecoration(
              fill: enabled ? c.sunk : c.disabledFill,
              edge: !enabled
                  ? c.disabledLine
                  : isError
                  ? c.danger
                  : focused
                  ? c.accent
                  : c.pencil,
              stroke: pressed ? theme.stroke * 1.6 : theme.stroke,
              emphasis: enabled && (isError || focusShown) ? 1 : 0,
              // In error with the focus, the second pass is the accent's: a
              // second pencil over the danger line, so both show.
              emphasisColor: enabled && isError && (focused || focusShown)
                  ? c.accent
                  : null,
              overlay:
                  layered.overlayColor?.resolve(states) ??
                  (pressed
                      ? c.pressOverlay
                      : enabled && hovered && !focused
                      ? c.hoverOverlay
                      : null),
              radii: theme.radiiFor(
                const RawCorners.all(RawCorner.small),
                Size(64, height),
                override: corners,
              ),
            ),
            corners: corners ?? const RawCorners.all(RawCorner.small),
            size: Size(64, height),
          ),
          child: Padding(
            padding: sketchPadding(layered, context, padding),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// A field that opens something when it is pressed, such as a select or a date
/// field. It shows [text], or [hint] if there is none.
class SketchPickerBox extends StatelessWidget {
  /// A field with [icon] at its end.
  const SketchPickerBox({
    super.key,
    required this.onPressed,
    required this.icon,
    this.text,
    this.spoken,
    this.hint,
    this.hintWidget,
    this.isError = false,
    this.open = false,
    this.lines = 1,
    this.semanticLabel,
    this.focusNode,
    this.seed,
    this.corners,
    this.styles = const [],
  });

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// The icon at the end.
  final Widget icon;

  /// What it shows; null shows [hint].
  final String? text;

  /// What a screen reader reads in place of [text].
  final String? spoken;

  /// The most lines [text] can take.
  final int lines;

  /// Shown while it is empty.
  final String? hint;

  /// Shown while it is empty, in place of [hint].
  final Widget? hintWidget;

  /// Whether its value is wrong.
  final bool isError;

  /// Whether what it opens is open.
  final bool open;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The number that decides how the outline wobbles; null uses the name or the
  /// hint.
  final int? seed;

  /// Its corners, in place of the theme's.
  final RawCorners? corners;

  /// Its styles; an earlier one overrides a later one.
  final List<RawStyle?> styles;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    // Its own error, or the field's round it.
    final isError = this.isError || RawInputDecorator.isErrorOf(context);
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      isError: isError,
      semanticLabel: semanticLabel,
      semanticValue: spoken ?? text ?? hint ?? sketchStringOf(hintWidget),
      excludeSemantics: true,
      expanded: open,
      mouseCursor: sketchCursor(styles),
      builder: (context, states, _) {
        final enabled = !states.contains(WidgetState.disabled);
        final focused = states.contains(WidgetState.focused);
        final layered = RawStyleOf(styles, {
          ...states,
          if (open) WidgetState.selected,
          if (isError) WidgetState.error,
        });
        final given = layered.tapTargetSize;
        final words = theme.textTheme.body.merge(layered.textStyle);
        return RawTapTargetPadding(
          minSize: given == null
              ? null
              : Size(
                  math.max(
                    given.width,
                    RawTapTargets.of(context).sizeOn().width,
                  ),
                  math.max(
                    given.height,
                    RawTapTargets.of(context).sizeOn().height,
                  ),
                ),
          child: SketchFieldBox(
            style: layered,
            enabled: enabled,
            focused: focused || open,
            focusShown: focused,
            hovered: states.contains(WidgetState.hovered),
            isError: isError,
            seed:
                seed ??
                sketchSeed(semanticLabel ?? hint ?? sketchStringOf(hintWidget)),
            corners: corners,
            padding: EdgeInsetsDirectional.fromSTEB(
              14,
              theme.metrics.labelInset,
              10,
              theme.metrics.labelInset,
            ),
            child: Row(
              children: [
                Expanded(
                  child: RawCapCenter(
                    capHeightFactor: theme.textTheme.textCapHeightFactor,
                    child: text == null && hintWidget != null
                        ? sketchSlotText(
                            hintWidget!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: words.copyWith(color: c.disabledText),
                          )
                        : Text(
                            text ?? hint ?? '',
                            maxLines: text == null ? 1 : lines,
                            overflow: TextOverflow.ellipsis,
                            style: words.copyWith(
                              color: !enabled || text == null
                                  ? c.disabledText
                                  : layered.foregroundColor ?? c.text,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: SketchSpacing.small),
                IconTheme.merge(
                  data: IconThemeData(
                    size: layered.iconSize ?? 20,
                    color:
                        layered.iconColor ??
                        (enabled ? c.textMuted : c.disabledText),
                  ),
                  child: icon,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A line of text to type in, without a box, for components that have their
/// own.
class SketchEditable extends StatelessWidget {
  /// A line of text to type in.
  const SketchEditable({
    super.key,
    required this.controller,
    required this.focusNode,
    this.hintText,
    this.hint,
    this.enabled = true,
    this.keyboardType,
    this.inputFormatters,
    this.textAlign = TextAlign.start,
    this.onEditingComplete,
    this.onSubmitted,
    this.onChanged,
    this.obscureText = false,
    this.autofocus = false,
    this.textInputAction,
    this.minHeight = 24,
    this.textStyle,
    this.color,
  });

  /// The text.
  final TextEditingController controller;

  /// The focus node.
  final FocusNode focusNode;

  /// Shown while it is empty.
  final String? hintText;

  /// Shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// Whether it can be used.
  final bool enabled;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// How the text is aligned.
  final TextAlign textAlign;

  /// Called when typing is finished, before [onSubmitted].
  final VoidCallback? onEditingComplete;

  /// Called with the text when it is submitted.
  final ValueChanged<String>? onSubmitted;

  /// Called with the new text.
  final ValueChanged<String>? onChanged;

  /// Whether the text is hidden, such as a password.
  final bool obscureText;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The action button of the on-screen keyboard.
  final TextInputAction? textInputAction;

  /// The smallest height.
  final double minHeight;

  /// A style for the text; it overrides the theme's.
  final TextStyle? textStyle;

  /// The colour of the text while [enabled]; null uses [SketchColors.text].
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = theme.textTheme.body
        .merge(textStyle)
        .copyWith(color: enabled ? color ?? c.text : c.disabledText);
    return RawTextEntryBox(
      minHeight: minHeight,
      controller: controller,
      hint: hint != null
          ? sketchSlotText(
              hint!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: textAlign,
              style: words.copyWith(color: c.disabledText),
            )
          : hintText == null
          ? null
          : Text(
              hintText!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: textAlign,
              style: words.copyWith(color: c.disabledText),
            ),
      child: RawTextField(
        controller: controller,
        focusNode: focusNode,
        // What Material's field laid under Sketch's words, the words
        // winning.
        style: _materialBody.merge(words),
        textAlign: textAlign,
        cursorColor: c.accent,
        cursorWidth: 2,
        keyboardAppearance: c.brightness,
        contextMenuBuilder: SketchTextContextMenu.editable,
        selectionControls: SketchTextSelectionControls.of(
          defaultTargetPlatform,
        ),
        magnifierConfiguration: SketchTextMagnifier.configuration,
        enabled: enabled,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        onEditingComplete: onEditingComplete,
        onSubmitted: onSubmitted,
        onChanged: onChanged,
        obscureText: obscureText,
        autofocus: autofocus,
        textInputAction: textInputAction,
      ),
    );
  }
}

/// Marks a control that shows its keyboard focus itself, so that the
/// [SketchField] round it doesn't show it at the label too.
class SketchOwnFocus extends StatelessWidget {
  /// Marks [child].
  const SketchOwnFocus({super.key, required this.child});

  /// The control.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Tells [builder] whether [node] has the focus, and whether the keyboard moved
/// it there.
class SketchFocusShown extends StatefulWidget {
  /// Watches [node].
  const SketchFocusShown({
    super.key,
    required this.node,
    required this.builder,
  });

  /// The focus node.
  final FocusNode node;

  /// Builds the content from whether [node] has the focus, and whether the
  /// keyboard moved it there.
  final Widget Function(BuildContext context, bool focused, bool shown) builder;

  @override
  State<SketchFocusShown> createState() => _SketchFocusShownState();
}

class _SketchFocusShownState extends State<SketchFocusShown> {
  bool _shown = false;
  // Made with the watcher, not at the node's first focus: it hears which
  // input came last from then on, the key that brings the focus too.
  late final RawFocusShown _watch;

  @override
  void initState() {
    super.initState();
    _watch = RawFocusShown((shown) {
      if (mounted && shown != _shown) setState(() => _shown = shown);
    });
    widget.node.addListener(_changed);
  }

  @override
  void didUpdateWidget(SketchFocusShown old) {
    super.didUpdateWidget(old);
    if (old.node != widget.node) {
      old.node.removeListener(_changed);
      widget.node.addListener(_changed);
    }
  }

  void _changed() {
    _watch.onFocusChange(widget.node.hasFocus);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.node.removeListener(_changed);
    _watch.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, widget.node.hasFocus, _shown);
}

// What Material's text field laid under a style it was given (its theme's
// body text): every value the given style sets wins over it.
const TextStyle _materialBody = TextStyle(
  inherit: false,
  fontSize: 16,
  fontWeight: FontWeight.w400,
  letterSpacing: .5,
  height: 1.5,
  textBaseline: TextBaseline.alphabetic,
  leadingDistribution: TextLeadingDistribution.even,
  decoration: TextDecoration.none,
);
