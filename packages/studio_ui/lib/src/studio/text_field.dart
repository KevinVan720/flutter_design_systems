/// [StudioTextField], with its label ([StudioFieldLabel]) and its help or error text ([StudioFieldMessage]).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';
import 'package:flutter/widgets.dart';

import 'editing.dart';
import 'lettering.dart';
import 'parts/field_frame.dart';
import 'parts/in_field.dart';
import 'parts/take_key.dart';
import 'surface.dart';
import 'theme.dart';
import 'button.dart';
import 'parts/message_reveal.dart';

/// The label above a field, for a field of your own.
///
/// ```dart
/// const StudioFieldLabel(Text('Episode title'))
/// ```
class StudioFieldLabel extends StatelessWidget {
  /// A label with [text].
  const StudioFieldLabel(this.text, {super.key, this.enabled = true});

  /// The text: a [Text] or any widget.
  final Widget text;

  /// Whether the field can be used; if not, the label is grey.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: StudioSpacing.small),
      child: StudioSlotText(
        text,
        style: theme.textTheme.label.copyWith(
          fontSize: 14,
          height: 20 / 14,
          color: enabled ? theme.colors.legend : theme.colors.disabled,
        ),
      ),
    );
  }
}

/// The help or error text under a field, for a field of your own. An error has a red light beside it.
///
/// ```dart
/// const StudioFieldMessage(error: Text('Give the episode a title.'))
/// ```
class StudioFieldMessage extends StatelessWidget {
  /// The text under a field.
  const StudioFieldMessage({super.key, this.helper, this.error});

  /// The help text: a [Text] or any widget.
  final Widget? helper;

  /// The error text, shown instead of [helper]. An empty [Text] shows only the light.
  final Widget? error;

  // The line grows open and fades in (and out) as the field's words come
  // and go, so the fields under it move with it and never jump.
  @override
  Widget build(BuildContext context) => StudioMessageReveal(
    id: error == null ? null : (studioPlainText(error) ?? error),
    child: _line(context),
  );

  Widget _line(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final words = error ?? helper;
    if (words == null) return const SizedBox.shrink();
    final style = theme.textTheme.caption.copyWith(
      color: error != null ? c.dangerLegend : c.legendMuted,
    );
    return Padding(
      padding: const EdgeInsets.only(top: StudioSpacing.small),
      child: Semantics(
        container: error != null,
        liveRegion: error != null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (error != null) ...[
              Padding(
                // The lamp on the first line's capitals.
                padding: EdgeInsets.only(
                  top: (style.fontSize! * style.height! - 6) / 2,
                ),
                child: StudioLamp(on: true, color: c.danger, size: 6),
              ),
              const SizedBox(width: StudioSpacing.small),
            ],
            Expanded(child: StudioSlotText(words, style: style)),
          ],
        ),
      ),
    );
  }
}

/// A text field, with a label above it and a help or error text below.
///
/// ```dart
/// StudioTextField(labelText: 'Episode title', hintText: 'Season 2, episode 4', onChanged: (v) => title = v)
/// ```
class StudioTextField extends StatefulWidget {
  /// A text field.
  const StudioTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.prefixIcon,
    this.suffix,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.sentences,
    this.inputFormatters,
    this.autofillHints,
    this.maxLines = 1,
    this.minLines,
    this.suggestion,
    this.semanticLabel,
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty, as an example of what to type. It doesn't replace the label.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText].
  final Widget? error;

  /// An icon at the start.
  final Widget? prefixIcon;

  /// A widget at the end, as a unit or a button to clear the text.
  final Widget? suffix;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the text is submitted.
  final ValueChanged<String>? onSubmitted;

  /// Called when editing is complete, before the focus moves on.
  final VoidCallback? onEditingComplete;

  /// Whether it can be used.
  final bool enabled;

  /// Whether its text can be selected and copied but not changed.
  final bool readOnly;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Whether the text is hidden, as for a password.
  final bool obscureText;

  /// The keyboard it opens on a phone.
  final TextInputType? keyboardType;

  /// What the Enter key of a phone's keyboard does.
  final TextInputAction? textInputAction;

  /// Which letters a phone's keyboard makes capitals.
  final TextCapitalization textCapitalization;

  /// What can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// What autofill can put in.
  final Iterable<String>? autofillHints;

  /// The most lines it grows to; null sets no limit.
  final int? maxLines;

  /// The least number of lines it is high.
  final int? minLines;

  /// How the text could go on, from its first letter. While the caret is at the end, what is new shows after it in a
  /// lighter colour. Tab takes all of it, Alt (Ctrl on Windows) with the arrow key one word, and Escape hides it. On a
  /// phone a small button takes it. Null suggests nothing.
  final String? suggestion;

  /// The name for a screen reader, where there is no [labelText].
  final String? semanticLabel;

  /// Its style, over [StudioComponentThemes.textField].
  ///
  /// Doesn't use `alignment`, `mouseCursor`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  @override
  State<StudioTextField> createState() => _StudioTextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', labelText, defaultValue: null))
      ..add(StringProperty('hint', hintText, defaultValue: null))
      ..add(StringProperty('error', errorText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null));
  }
}

class _StudioTextFieldState extends State<StudioTextField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_changed);
  }

  @override
  void didUpdateWidget(StudioTextField old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocus)?.removeListener(_changed);
      if (widget.focusNode != null) {
        _ownFocus?.dispose();
        _ownFocus = null;
      }
      _focus.addListener(_changed);
    }
    if (old.controller != widget.controller && widget.controller != null) {
      _ownController?.dispose();
      _ownController = null;
    }
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _focus.removeListener(_changed);
    _ownFocus?.dispose();
    _ownController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final focused = _focus.hasFocus;
    // Its own error, or the field's round it (a form field's): the glass
    // shows it either way.
    final wrong =
        widget.errorText != null ||
        widget.error != null ||
        RawInputDecorator.isErrorOf(context);
    final states = <WidgetState>{
      if (!widget.enabled) WidgetState.disabled,
      if (focused) WidgetState.focused,
      if (wrong) WidgetState.error,
    };
    final layered = RawStyleOf([
      widget.style,
      theme.components.textField,
    ], states);
    final words = layered
        .text(theme.textTheme.body)
        .copyWith(
          color:
              layered.foregroundColor ??
              // Disabled, the words are in the disabled ink, as its label.
              (widget.enabled ? c.onDisplay : c.disabled),
        );
    final oneLine = widget.maxLines == 1;
    final face = layered.on(
      c.displayDecoration.copyWith(
        radius: theme.radiusKey,
        // In error the well glows red from inside its recess; the keyboard's
        // light glows inside it too.
        recessGlow: c.danger.withValues(alpha: wrong ? 0.85 : 0),
        focus: focused ? c.focusRing : c.focusRing.withValues(alpha: 0),
        foreground: words.color,
        // A disabled window is unlit glass, near the metal's tone.
        fill: widget.enabled ? null : Color.lerp(c.display, c.panelLow, 0.6),
        fillLow: widget.enabled
            ? null
            : Color.lerp(c.displayLow, c.panelLow, 0.6),
      ),
    );
    return RawTextField(
      controller: _controller,
      focusNode: _focus,
      // What Material's field laid under the look's words, the words winning.
      style: _materialBody
          .copyWith(
            fontFamily: theme.typeface.fontFamily,
            fontFamilyFallback: rawWithKeySigns(
              theme.typeface.fallback.isEmpty ? null : theme.typeface.fallback,
            ),
          )
          .merge(words),
      cursorColor: c.indicator,
      cursorWidth: 2,
      obscureText: widget.obscureText,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      autofillHints: widget.autofillHints,
      inputFormatters: widget.inputFormatters,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      suggestion: widget.suggestion,
      suggestionStyle: TextStyle(color: c.onDisplayMuted),
      suggestionButtonBuilder: (context, take) => StudioTakeKey(take: take),
      keyboardAppearance: c.brightness,
      contextMenuBuilder: StudioTextContextMenu.editable,
      selectionControls: StudioTextSelectionControls.of(defaultTargetPlatform),
      magnifierConfiguration: StudioTextMagnifier.configuration,
      builder: (context, field) {
        final height = layered.grownHeightOf(context, theme.controlHeight);
        // Beside several lines it has the middle of a field of one line. A
        // button with a surface is at the end of the area that can be pressed,
        // which is not higher than the field.
        Widget beside(Widget child, {bool faced = false}) => StudioInField(
          most: height - 8,
          place: faced
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.center,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: oneLine ? 0 : height,
              maxHeight: faced ? height : double.infinity,
            ),
            child: oneLine
                ? child
                : Center(widthFactor: 1, heightFactor: 1, child: child),
          ),
        );
        final faced = studioHasFace(widget.suffix);
        final Widget entryBox = RawTextEntryBox(
          minHeight: height,
          controller: _controller,
          maxLines: widget.maxLines,
          // Suggested words stand where the hint would.
          hint: switch (studioTextOr(widget.hint, widget.hintText)) {
            final hint? when field.suggested == null => StudioSlotText(
              hint,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: words.copyWith(
                color: widget.enabled ? c.onDisplayMuted : c.disabled,
              ),
            ),
            _ => null,
          },
          child: field.editableText,
        );
        // A field with words of its own is framed: the frame reads them on the
        // entry's node (a key at its end, a password's reveal, keeps a node of
        // its own in it). A bare window (a combobox's, a palette's search) is a
        // node of its own.
        final error = widget.errorText;
        final framed =
            widget.labelText != null ||
            widget.label != null ||
            widget.helperText != null ||
            widget.helper != null ||
            widget.error != null ||
            (error != null && error.isNotEmpty);
        final entry = Semantics(
          container: !framed,
          child: Semantics(
            label:
                widget.semanticLabel ??
                widget.labelText ??
                studioPlainText(widget.label),
            hint: widget.hintText ?? studioPlainText(widget.hint),
            child: entryBox,
          ),
        );
        // A style's sizes hold the window.
        final box = ConstrainedBox(
          constraints: layered.box(Size.zero),
          child: MouseRegion(
            cursor: widget.enabled
                ? SystemMouseCursors.text
                : SystemMouseCursors.basic,
            child: Stack(
              children: [
                Positioned.fill(
                  child: AnimatedStudioSurface(
                    decoration: face,
                    motion: StudioTheme.of(context).motion.lamp,
                    child: const SizedBox.expand(),
                  ),
                ),
                IconTheme.merge(
                  data: IconThemeData(
                    color: c.onDisplayMuted,
                    size: layered.iconSize ?? 20,
                  ),
                  child: Row(
                    // The suffix keeps to the last line, the icon to the first.
                    crossAxisAlignment: oneLine
                        ? CrossAxisAlignment.center
                        : CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Row(
                          crossAxisAlignment: oneLine
                              ? CrossAxisAlignment.center
                              : CrossAxisAlignment.start,
                          children: [
                            if (widget.prefixIcon != null)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  start: StudioSpacing.medium,
                                ),
                                child: beside(widget.prefixIcon!),
                              ),
                            Expanded(
                              child: Padding(
                                padding:
                                    layered.padding(
                                      Directionality.of(context),
                                    ) ??
                                    const EdgeInsets.symmetric(
                                      horizontal: StudioSpacing.medium + 2,
                                    ),
                                child: RawCapCenter(
                                  capHeightFactor: theme.capHeightFactor,
                                  child: entry,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (widget.suffix != null)
                        Padding(
                          padding: EdgeInsetsDirectional.only(
                            end: faced
                                ? StudioInField.endOf(
                                    height,
                                    theme.controlHeight,
                                  )
                                : StudioSpacing.medium,
                          ),
                          child: beside(
                            DefaultTextStyle(
                              style: theme.textTheme.secondary,
                              child: widget.suffix!,
                            ),
                            faced: faced,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
        if (framed) {
          return StudioFieldFrame(
            labelText: widget.labelText,
            helperText: widget.helperText,
            errorText: error,
            label: widget.label,
            helper: widget.helper,
            error: widget.error,
            enabled: widget.enabled,
            focusNode: _focus,
            child: box,
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            box,
            StudioFieldMessage(error: studioTextOr(widget.error, error)),
          ],
        );
      },
    );
  }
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
