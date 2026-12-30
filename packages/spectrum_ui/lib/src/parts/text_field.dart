import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'in_field.dart';

/// A text field: a white box with a grey edge, which turns black (white on a
/// dark page) while it is typed in.
///
/// With an [errorText] (or a [validator]'s) the edge is red, a sign stands at
/// the end of the box, and the words under it say what to do.
///
/// ```dart
/// SpectrumTextField(
///   labelText: 'Email',
///   keyboardType: TextInputType.emailAddress,
///   errorText: missing ? 'Add the part after the @' : null,
///   onChanged: check,
/// )
/// ```
///
/// {@category Inputs}
class SpectrumTextField extends StatefulWidget {
  /// A field for a line of text, or for more with [maxLines].
  const SpectrumTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.prefix,
    this.suffix,
    this.size,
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
    this.maxLength,
    this.suggestion,
    this.contextMenuBuilder = RawTextField.defaultContextMenuBuilder,
    this.statesController,
    this.style,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
    this.required = false,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// The name for a screen reader, where there is no [labelText].
  final String? semanticLabel;

  /// What stands before the text and is not part of it: an icon, or words such
  /// as a currency.
  final Widget? prefix;

  /// What stands after the text and is not part of it: a unit, an icon, a
  /// [SpectrumFieldButton].
  final Widget? suffix;

  /// How large it is; its form's size when null, and medium outside one.
  final SpectrumSize? size;

  /// Called with the text at each change.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the reader is done with it.
  final ValueChanged<String>? onSubmitted;

  /// Called as [onSubmitted], in place of moving the focus on.
  final VoidCallback? onEditingComplete;

  /// The keyboard a phone shows.
  final TextInputType? keyboardType;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// What the keyboard capitalises.
  final TextCapitalization textCapitalization;

  /// Whether the text is hidden, as a password's.
  final bool obscureText;

  /// What the platform can fill in.
  final Iterable<String>? autofillHints;

  /// What may be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it can be read and copied but not changed.
  final bool readOnly;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The most lines it shows; null grows with the text.
  final int? maxLines;

  /// The least lines it shows.
  final int? minLines;

  /// The most characters it takes.
  final int? maxLength;

  /// How the text could go on, paler than what is typed. Tab takes it, Option
  /// (Ctrl on Windows) with the arrow key one word, Escape hides it; typing the
  /// same letters goes on with it. On a phone a small button beside it takes it.
  /// Null: none.
  final String? suggestion;

  /// The menu over a selection.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [SpectrumThemeData.textFieldStyle]: the box, its edge, the
  /// text, the icons, the corner, the padding and the least size.
  final SpectrumStyle? style;

  /// Says what is wrong with the text, or null, in a [Form].
  final FormFieldValidator<String>? validator;

  /// Called with the text when the [Form] is saved.
  final FormFieldSetter<String>? onSaved;

  /// When [validator] runs by itself.
  final AutovalidateMode? autovalidateMode;

  /// Whether it has to be filled in.
  final bool required;

  @override
  State<SpectrumTextField> createState() => _SpectrumTextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'read only'))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

class _SpectrumTextFieldState extends State<SpectrumTextField> {
  TextEditingController? _ownText;
  FocusNode? _ownFocus;

  TextEditingController get _text =>
      widget.controller ?? (_ownText ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'SpectrumTextField'));

  @override
  void didUpdateWidget(SpectrumTextField old) {
    super.didUpdateWidget(old);
    if (widget.controller != null) {
      _ownText?.dispose();
      _ownText = null;
    }
    if (widget.focusNode != null) {
      _ownFocus?.dispose();
      _ownFocus = null;
    }
  }

  @override
  void dispose() {
    _ownText?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final validator = widget.validator;
    final saved = widget.onSaved;
    if (validator == null && saved == null) {
      return _field(context, widget.errorText, widget.onChanged);
    }
    return RawFormField<String>(
      focusNode: _focus,
      initialValue: _text.text,
      validator: validator == null ? null : (_) => validator(_text.text),
      onSaved: saved == null ? null : (_) => saved(_text.text),
      autovalidateMode: widget.autovalidateMode,
      enabled: widget.enabled,
      builder: (state) =>
          _field(context, widget.errorText ?? state.errorText, (value) {
            state.didChange(value);
            widget.onChanged?.call(value);
          }),
    );
  }

  Widget _field(
    BuildContext context,
    String? errorText,
    ValueChanged<String>? onChanged,
  ) {
    final size = SpectrumFormScope.sizeOf(context, widget.size);
    final theme = SpectrumTheme.of(context);
    final layers = [widget.style, theme.textFieldStyle];
    final steady = SpectrumPart(context, layers, {
      if (!widget.enabled) WidgetState.disabled,
    }, size: size);
    final words = steady.text(steady.words, steady.ink(steady.inkOwn));
    return spectrumField(
      size: size,
      // One node for the name and the entry: it stays the same node as a
      // button comes and goes at the end of the field.
      labelText: widget.labelText ?? widget.semanticLabel,
      showsLabel: widget.labelText != null,
      helperText: widget.helperText,
      errorText: errorText,
      required: widget.required,
      enabled: widget.enabled,
      focusNode: _focus,
      child: RawTextField(
        controller: _text,
        focusNode: _focus,
        statesController: widget.statesController,
        hintText: widget.hintText,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        textCapitalization: widget.textCapitalization,
        obscureText: widget.obscureText,
        autofillHints: widget.autofillHints,
        inputFormatters: widget.inputFormatters,
        enabled: widget.enabled,
        readOnly: widget.readOnly,
        autofocus: widget.autofocus,
        maxLines: widget.maxLines,
        minLines: widget.minLines,
        maxLength: widget.maxLength,
        suggestion: widget.suggestion,
        suggestionStyle: TextStyle(color: theme.colors.detail),
        suggestionButtonBuilder: (context, take) => _TakeButton(take: take),
        onChanged: onChanged,
        onSubmitted: widget.onSubmitted,
        onEditingComplete: widget.onEditingComplete,
        contextMenuBuilder: widget.contextMenuBuilder,
        style: words,
        cursorColor: steady.ink(theme.colors.body),
        cursorWidth: 1,
        builder: (context, details) =>
            _box(context, details, layers, words, size),
      ),
    );
  }

  Widget _box(
    BuildContext context,
    RawTextFieldDetails details,
    List<SpectrumStyle?> layers,
    TextStyle words,
    SpectrumSize size,
  ) {
    final oneLine = widget.maxLines == 1;
    final part = SpectrumPart(context, layers, details.states, size: size);
    final aside = part.words.copyWith(
      color: part.isDisabled ? part.colors.disabled : part.colors.detail,
    );
    Widget beside(Widget child) => SpectrumWords(
      style: aside,
      icon: part.iconInk(aside.color!),
      iconSize: part.look.iconSize ?? part.line,
      child: RawCapCenter(child: child),
    );
    final suffix = widget.suffix;
    return SpectrumFieldBox(
      layers: layers,
      states: details.states,
      size: size,
      isMultiline: !oneLine,
      padding: switch (suffix) {
        SpectrumFieldButton() => EdgeInsetsDirectional.only(start: part.edge),
        SpectrumFieldKeySlot() => EdgeInsetsDirectional.only(
          start: part.edge,
          end: spectrumFieldKeysEnd(part),
        ),
        _ => null,
      },
      leading: switch (widget.prefix) {
        final before? => Padding(
          padding: EdgeInsetsDirectional.only(end: part.gap),
          child: beside(before),
        ),
        null => null,
      },
      trailing: switch (suffix) {
        null => null,
        SpectrumFieldButton() || SpectrumFieldKeySlot() => suffix,
        _ => Padding(
          padding: EdgeInsetsDirectional.only(start: part.gap),
          child: SpectrumInField(
            most:
                MediaQuery.textScalerOf(context).scale(part.line) +
                part.height -
                part.line -
                8,
            child: beside(suffix),
          ),
        ),
      },
      child: Padding(
        padding: EdgeInsets.symmetric(
          // The box has 2 of it, its edge's.
          vertical: oneLine ? 0 : (part.height - part.line) / 2 - 2,
        ),
        child: spectrumEntry(
          details,
          part,
          words,
          hintText: widget.hintText,
          oneLine: oneLine,
        ),
      ),
    );
  }
}

/// A field's text with the words that show while it is empty. Not exported.
Widget spectrumEntry(
  RawTextFieldDetails details,
  SpectrumPart part,
  TextStyle words, {
  required String? hintText,
  Color? hintColor,
  required bool oneLine,
}) => RawCapCenter(
  child: Stack(
    children: [
      // Suggested words stand where the hint would.
      if (details.isEmpty && details.suggested == null && hintText != null)
        Positioned.fill(
          child: ExcludeSemantics(
            child: Text(
              hintText,
              style: words.copyWith(
                color:
                    hintColor ??
                    (part.isDisabled
                        ? part.colors.disabled
                        : part.colors.detail),
              ),
              maxLines: oneLine ? 1 : null,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      details.editableText,
    ],
  ),
);

// What takes the suggestion: the key's name, or an arrow under a finger.
class _TakeButton extends StatefulWidget {
  const _TakeButton({required this.take});

  final VoidCallback take;

  @override
  State<_TakeButton> createState() => _TakeButtonState();
}

class _TakeButtonState extends State<_TakeButton> {
  bool _over = false;

  @override
  Widget build(BuildContext context) {
    final theme = SpectrumTheme.of(context);
    final c = theme.colors;
    final touch = switch (RawPlatformScope.of(context)) {
      TargetPlatform.iOS || TargetPlatform.android => true,
      _ => false,
    };
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _over = true),
      onExit: (_) => setState(() => _over = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.take,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 8),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c.gray[_over ? 200 : 100],
              borderRadius: BorderRadius.circular(4),
            ),
            child: SizedBox(
              // No taller than a line of the text.
              height: 18,
              width: touch ? 36 : null,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: touch ? 0 : 6),
                child: Center(
                  widthFactor: touch ? null : 1,
                  child: touch
                      ? SpectrumMark(
                          SpectrumMarks.arrow100,
                          width: 10,
                          color: c.body,
                        )
                      : MediaQuery.withNoTextScaling(
                          child: Text(
                            'Tab',
                            style: theme.textTheme.ui.xs.copyWith(
                              color: c.subdued,
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A small button at the end of a field: it clears, shows or copies what is in
/// it.
///
/// ```dart
/// SpectrumTextField(
///   labelText: 'Address',
///   suffix: SpectrumFieldButton(
///     icon: const SpectrumIcon(SpectrumIcons.copy),
///     semanticLabel: 'Copy',
///     onPressed: copy,
///   ),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumFieldButton extends StatelessWidget {
  /// A button that shows [icon].
  const SpectrumFieldButton({
    super.key,
    required Widget this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.isSelected,
    this.size,
    this.style,
  }) : _isInTag = false;

  /// A cross that clears the field.
  const SpectrumFieldButton.clear({
    super.key,
    required this.semanticLabel,
    required this.onPressed,
    this.size,
    this.style,
  }) : icon = null,
       isSelected = null,
       _isInTag = false;

  const SpectrumFieldButton._inTag({
    required this.semanticLabel,
    required this.onPressed,
    required this.size,
    required this.style,
  }) : icon = null,
       isSelected = null,
       _isInTag = true;

  final bool _isInTag;

  /// The icon; a cross when null.
  final Widget? icon;

  /// What it does, for a screen reader.
  final String semanticLabel;

  /// Called on a press; null turns it off.
  final VoidCallback? onPressed;

  /// Whether it is on, for one that toggles; null for one that acts.
  final bool? isSelected;

  /// The size of its field; its form's when null, and medium outside one.
  final SpectrumSize? size;

  /// Its look over [SpectrumThemeData.actionButtonStyle]: the icon.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    semanticLabel: semanticLabel,
    semanticSelected: isSelected,
    selected: isSelected ?? false,
    mouseCursor: SystemMouseCursors.basic,
    builder: (context, states, _) {
      final part = SpectrumPart(
        context,
        [style, spectrumItemStyle(SpectrumTheme.of(context).actionButtonStyle)],
        states,
        size: SpectrumFormScope.sizeOf(context, size),
      );
      final ink = part.iconInk(
        part.isDisabled ? part.colors.disabled : part.colors.body,
      );
      final sign = icon;
      return SpectrumSink(
        pressed: part.isPressed,
        child: SpectrumSurface(
          face: SpectrumFace(
            radius: double.infinity,
            focus: part.isFocused,
            focusGap: -4,
          ),
          child: SizedBox.square(
            dimension: _isInTag ? part.height : part.height - 2,
            child: Center(
              child: sign == null
                  ? SpectrumMark(
                      switch (part.size) {
                        SpectrumSize.xs ||
                        SpectrumSize.s => SpectrumMarks.cross75,
                        SpectrumSize.m => SpectrumMarks.cross100,
                        SpectrumSize.l => SpectrumMarks.cross200,
                        SpectrumSize.xl => SpectrumMarks.cross300,
                      },
                      width: part.px(switch (part.size) {
                        SpectrumSize.l => 10,
                        SpectrumSize.xl => 12,
                        _ => 8,
                      }),
                      color: ink,
                    )
                  : IconTheme.merge(
                      data: IconThemeData(
                        color: ink,
                        size: part.look.iconSize ?? part.line,
                      ),
                      child: sign,
                    ),
            ),
          ),
        ),
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed));
  }
}

/// The cross at the end of a tag. Not exported.
Widget spectrumTagCross({
  required String semanticLabel,
  required VoidCallback? onPressed,
  required SpectrumSize size,
  required SpectrumStyle? style,
}) => SpectrumFieldButton._inTag(
  semanticLabel: semanticLabel,
  onPressed: onPressed,
  size: size,
  style: style,
);

/// Only the text of a field, for one with keys or several entries in a box of
/// its own. Not exported.
class SpectrumEntry extends StatelessWidget {
  /// The entry.
  const SpectrumEntry({
    super.key,
    required this.layers,
    required this.size,
    this.controller,
    this.focusNode,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.hintText,
    this.enabled = true,
    this.autofocus = false,
    this.semanticLabel,
    this.leading,
    this.trailing,
    this.isHigh = true,
  });

  /// The field's styles, the first wins.
  final List<SpectrumStyle?> layers;

  /// How large the field is.
  final SpectrumSize size;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The keyboard it asks for.
  final TextInputType? keyboardType;

  /// The key at the keyboard's end.
  final TextInputAction? textInputAction;

  /// What may be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Called with the text as it changes, and on Enter.
  final ValueChanged<String>? onChanged, onSubmitted;

  /// Called as the entry is done.
  final VoidCallback? onEditingComplete;

  /// Shown while it is empty.
  final String? hintText;

  /// Whether it can be used, and takes the focus as the page opens.
  final bool enabled, autofocus;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// What stands before and after the words; a press on it writes as well.
  final Widget? leading, trailing;

  /// Whether it is as high as the field, so that a press anywhere in it writes.
  final bool isHigh;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, layers, {
      if (!enabled) WidgetState.disabled,
    }, size: size);
    final words = part.text(part.words, part.ink(part.inkOwn));
    final entry = RawTextField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      onEditingComplete: onEditingComplete,
      hintText: hintText,
      enabled: enabled,
      autofocus: autofocus,
      style: words,
      cursorColor: part.ink(part.colors.body),
      cursorWidth: 1,
      builder: (context, details) => Padding(
        padding: EdgeInsets.symmetric(
          vertical: isHigh ? (part.height - part.line) / 2 : 0,
        ),
        child: Row(
          children: [
            ?leading,
            Expanded(
              child: spectrumEntry(
                details,
                part,
                words,
                hintText: hintText,
                oneLine: true,
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
    final name = semanticLabel;
    return name == null ? entry : Semantics(label: name, child: entry);
  }
}

/// Marks a [SpectrumFieldKey] given as a text field's suffix. Not exported.
class SpectrumFieldKeySlot extends StatelessWidget {
  /// [child] at the field's end.
  const SpectrumFieldKeySlot({super.key, required this.child});

  /// The key.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}
