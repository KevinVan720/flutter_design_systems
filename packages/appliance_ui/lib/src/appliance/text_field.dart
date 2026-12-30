/// [ApplianceTextField], with the [ApplianceFieldLabel] above and the
/// [ApplianceFieldMessage] below that all fields use.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'in_field.dart';
import 'button.dart';
import 'shared/control_light.dart';
import 'material.dart';
import 'theme.dart';
import 'shared/field_frame.dart';
import 'shared/field_key.dart';
import 'shared/slot.dart';
import 'shared/message_reveal.dart';
import 'shared/field_text.dart';
import 'shared/take_key.dart';
import 'text_selection.dart';

/// The label above a field.
///
/// ```dart
/// const ApplianceFieldLabel(Text('Display name'))
/// ```
class ApplianceFieldLabel extends StatelessWidget {
  /// A label with [text].
  const ApplianceFieldLabel(
    this.text, {
    super.key,
    this.enabled = true,
    this.style,
  });

  /// The label: a [Text] or any widget.
  final Widget text;

  /// Whether the field can be used; the label is fainter when not.
  final bool enabled;

  /// Its style, over [ApplianceThemeData.fieldLabelStyle].
  ///
  /// Uses only `foregroundColor`, `padding` and `textStyle`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final look = RawStyleOf(
      [style, theme.fieldLabelStyle],
      {if (!enabled) WidgetState.disabled},
    );
    return Padding(
      padding:
          look.padding(Directionality.of(context)) ??
          const EdgeInsets.only(bottom: ApplianceSpacing.small),
      child: applianceSlot(
        text,
        look
            .text(
              theme.textTheme.secondary.copyWith(fontWeight: FontWeight.w500),
            )
            .copyWith(
              color: enabled
                  ? look.foregroundColor ?? theme.colors.text
                  : theme.colors.textDisabled,
            ),
        (words, style) => Text(words, style: style),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('text', text))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

/// The help text of a field, or its error text with a red light, for a field of
/// your own on a [RawInputDecorator].
///
/// ```dart
/// RawInputDecorator(helperText: 'We ring before we come', builder: (context, parts) => Column(children: [parts.control, ApplianceFieldMessage(parts)]), child: const ApplianceTextField())
/// ```
class ApplianceFieldMessage extends StatelessWidget {
  /// The help or error text of [parts].
  const ApplianceFieldMessage(
    this.parts, {
    super.key,
    this.style,
    this.helper,
    this.error,
  });

  /// The texts of the field, from its [RawInputDecorator].
  final RawInputDecoratorDetails parts;

  /// Its style; an error keeps its red.
  ///
  /// Uses only `foregroundColor`, `padding` and `textStyle`.
  final ApplianceStyle? style;

  /// A widget in place of the help text of [parts].
  final Widget? helper;

  /// A widget in place of the error text of [parts].
  final Widget? error;

  // The line grows open and fades in (and out) as the field's words come
  // and go, so the fields under it move with it and never jump.
  @override
  Widget build(BuildContext context) =>
      ApplianceMessageReveal(id: parts.errorText, child: _line(context));

  Widget _line(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final look = RawStyleOf([this.style], const {});
    final base = look.text(theme.textTheme.secondary);
    final style = look.foregroundColor == null
        ? base
        : base.copyWith(color: look.foregroundColor);
    final error = applianceFieldText(this.error, parts.error);
    if (parts.errorText != null) {
      if ((parts.errorText!.isEmpty && this.error == null) || error == null) {
        return const SizedBox.shrink();
      }
      final lineHeight = (style.fontSize ?? 14) * (style.height ?? 1);
      return Padding(
        padding:
            look.padding(Directionality.of(context)) ??
            const EdgeInsets.only(top: ApplianceSpacing.small),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: lineHeight,
              child: Center(
                child: ApplianceLamp(lit: true, color: theme.colors.danger),
              ),
            ),
            const SizedBox(width: ApplianceSpacing.small),
            Expanded(
              child: DefaultTextStyle(
                style: base.copyWith(color: applianceDangerWords(theme.colors)),
                child: error,
              ),
            ),
          ],
        ),
      );
    }
    final helper = applianceFieldText(this.helper, parts.helper);
    if (helper != null) {
      return Padding(
        padding:
            look.padding(Directionality.of(context)) ??
            const EdgeInsets.only(top: ApplianceSpacing.small),
        child: DefaultTextStyle(style: style, child: helper),
      );
    }
    return const SizedBox.shrink();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('helperText', parts.helperText, defaultValue: null))
      ..add(StringProperty('errorText', parts.errorText, defaultValue: null));
  }
}

/// A text field. With an [errorText] the text below it is red, with a red light
/// beside it. It is as high as a button or a select beside it.
///
/// ```dart
/// ApplianceTextField(labelText: 'Postcode', hintText: 'e.g. EH3 9DR', controller: postcode)
/// ```
class ApplianceTextField extends StatefulWidget {
  /// A text field.
  const ApplianceTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.suggestion,
    this.helperText,
    this.errorText,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.semanticLabel,
    this.leading,
    this.trailing,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.autofillHints,
    this.inputFormatters,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.style,
  });

  /// The controller for the text; null creates one. You dispose the one you
  /// give.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty, as an example of the format.
  final String? hintText;

  /// The whole text that the user may want to type, which stands fainter after
  /// the cursor. Tab takes all of it, Alt (Ctrl on Windows) with the arrow key
  /// takes one word, and Escape hides it; on a phone there is a button. Null
  /// shows none.
  final String? suggestion;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText]; with one the field has an error. A
  /// screen reader still reads [errorText].
  final Widget? error;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// A widget at the start, as an icon.
  final Widget? leading;

  /// A widget at the end, as a unit or a button.
  final Widget? trailing;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter.
  final ValueChanged<String>? onSubmitted;

  /// Called when the user presses Enter, before [onSubmitted]; with one the
  /// field keeps the focus.
  final VoidCallback? onEditingComplete;

  /// The kind of keyboard.
  final TextInputType? keyboardType;

  /// What the Enter key of the keyboard does.
  final TextInputAction? textInputAction;

  /// Whether the keyboard begins words or sentences with a capital.
  final TextCapitalization textCapitalization;

  /// Whether the text is hidden, as a password.
  final bool obscureText;

  /// What the platform can fill in.
  final Iterable<String>? autofillHints;

  /// Formatters for the text, as in [TextField].
  final List<TextInputFormatter>? inputFormatters;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// The largest number of lines; null has no limit.
  final int? maxLines;

  /// The least number of lines.
  final int? minLines;

  /// Its style, over [ApplianceThemeData.textFieldStyle].
  ///
  /// Also uses `iconSize`.
  final ApplianceStyle? style;

  @override
  State<ApplianceTextField> createState() => _ApplianceTextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('obscureText', value: obscureText, ifTrue: 'obscured'))
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1));
  }
}

class _ApplianceTextFieldState extends State<ApplianceTextField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;
  bool _hovered = false;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'ApplianceTextField'));

  @override
  void initState() {
    super.initState();
    _focus.addListener(_changed);
  }

  @override
  void didUpdateWidget(ApplianceTextField old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocus)?.removeListener(_changed);
      _focus.addListener(_changed);
    }
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _focus.removeListener(_changed);
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final focused = _focus.hasFocus;
    // Its own error, or that of a field round it.
    final wrong =
        widget.errorText != null ||
        widget.error != null ||
        RawInputDecorator.isErrorOf(context);
    final states = <WidgetState>{
      if (!widget.enabled) WidgetState.disabled,
      if (focused) WidgetState.focused,
      if (_hovered) WidgetState.hovered,
      if (wrong) WidgetState.error,
    };
    final layered = RawStyleOf([widget.style, theme.textFieldStyle], states);
    final words = layered
        .text(theme.textTheme.body)
        .copyWith(
          color:
              layered.foregroundColor ??
              (widget.enabled ? c.text : c.textDisabled),
        );
    final oneLine = widget.maxLines == 1;
    final face = layered.on(
      ApplianceSurfaceDecoration.well(c, radius: theme.radiusWell).copyWith(
        lift: widget.enabled ? -1 : -0.5,
        foreground: words.color,
        focus: c.signal.withValues(alpha: applianceControlLight(states)),
      ),
      colors: theme.colors,
    );
    final height = applianceGrownHeight(
      context,
      layered.minimumSize?.height ?? theme.controlHeight,
    );
    // Beside several lines it has the middle of a field of one line.
    Widget beside(Widget child) => ApplianceInField(
      most: height - 8,
      child: oneLine
          ? child
          : ConstrainedBox(
              constraints: BoxConstraints(minHeight: height),
              child: Center(widthFactor: 1, heightFactor: 1, child: child),
            ),
    );
    Widget frame(Widget entry) {
      final Widget editable = RawTextEntryBox(
        minHeight: height,
        controller: _controller,
        maxLines: widget.maxLines,
        hint: applianceHint(
          widget.hint,
          widget.hintText,
          words.copyWith(color: c.textMuted),
        ),
        child: entry,
      );
      // The field's node is the entry's (its decorator's, beside a key in
      // the well): no node of its own between them.
      final named = Semantics(
        label:
            widget.semanticLabel ??
            widget.labelText ??
            applianceTextOf(widget.label),
        hint: widget.hintText ?? applianceTextOf(widget.hint),
        child: editable,
      );
      // A style's sizes hold the well, as a button's hold its face.
      final Widget well = layered.constrain(
        MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          cursor: widget.enabled
              ? SystemMouseCursors.text
              : SystemMouseCursors.basic,
          child: AnimatedApplianceSurface(
            decoration: face,
            child: Row(
              // What stands at the end keeps to the last line, what stands
              // before the words to the first.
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
                      if (widget.leading != null)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: ApplianceSpacing.medium,
                          ),
                          child: beside(
                            IconTheme.merge(
                              data: IconThemeData(
                                size: layered.iconSize ?? 20,
                                color: widget.enabled
                                    ? c.textMuted
                                    : c.textDisabled,
                              ),
                              child: widget.leading!,
                            ),
                          ),
                        ),
                      Expanded(
                        child: Padding(
                          // A style's padding is the room round the entry's
                          // words.
                          padding:
                              layered.padding(Directionality.of(context)) ??
                              const EdgeInsets.symmetric(
                                horizontal: ApplianceSpacing.medium,
                              ),
                          child: RawCapCenter(
                            capHeightFactor: theme.capHeightFactor,
                            child: named,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.trailing != null)
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      end: widget.trailing is ApplianceFieldKey
                          ? ApplianceFieldKey.endOf(context, height, layered)
                          : applianceHasFace(widget.trailing)
                          ? ApplianceInField.endOf(
                              height,
                              theme.controlHeight,
                              target: widget.trailing is ApplianceIconButton
                                  ? RawTapTargets.of(context).sizeOn().width
                                  : 0,
                            )
                          : ApplianceSpacing.medium,
                    ),
                    child: beside(
                      DefaultTextStyle(
                        style: theme.textTheme.secondary,
                        child: IconTheme.merge(
                          data: IconThemeData(
                            size: layered.iconSize ?? 20,
                            color: c.textMuted,
                          ),
                          child: widget.trailing!,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
      return applianceFieldFrame(
        labelText: widget.labelText,
        semanticLabel: widget.semanticLabel,
        helperText: widget.helperText,
        errorText: widget.errorText,
        label: widget.label,
        helper: widget.helper,
        error: widget.error,
        enabled: widget.enabled,
        control: well,
      );
    }

    return RawTextField(
      controller: _controller,
      focusNode: _focus,
      style: applianceFieldBaseStyle(theme).merge(words),
      suggestion: widget.suggestion,
      suggestionStyle: TextStyle(color: c.textDisabled),
      suggestionButtonBuilder: (context, take) => ApplianceTakeKey(take: take),
      cursorColor: c.signal,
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
      selectionColor: c.signal.withValues(alpha: 0.3),
      keyboardAppearance: c.brightness,
      contextMenuBuilder: ApplianceTextSelectionMenu.editable,
      selectionControls: ApplianceTextSelectionControls.forPlatform(
        defaultTargetPlatform,
      ),
      magnifierConfiguration: ApplianceTextMagnifier.configuration,
      builder: (context, field) => frame(field.editableText),
    );
  }
}
