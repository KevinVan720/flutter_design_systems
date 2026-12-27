import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/lamps.dart';
import '../light/surface.dart';
import '../light/touch.dart';
import '../theme/effects.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'well.dart' show BacklitFieldButton;

/// A text field: an opening in the wall, with light round its rim while it has
/// the caret.
///
/// With an [errorText] (or a [validator]'s) its light is red and the words say
/// what to do. Without light, a line goes round a field that has the caret, and
/// a red one round a field that is wrong.
///
/// ```dart
/// BacklitTextField(
///   labelText: 'Email',
///   keyboardType: TextInputType.emailAddress,
///   errorText: missing ? 'Add the part after the dot' : null,
///   onChanged: check,
/// )
/// ```
///
/// {@category Inputs}
class BacklitTextField extends StatefulWidget {
  /// A field for a line of text, or for more with [maxLines].
  const BacklitTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.leading,
    this.trailing,
    this.prefixText,
    this.suffixText,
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

  /// Its text; its own when null.
  final TextEditingController? controller;

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// Its name, over it.
  final String? labelText;

  /// What stands in it while it is empty.
  final String? hintText;

  /// A line of help under it.
  final String? helperText;

  /// What is wrong, in place of [helperText].
  final String? errorText;

  /// What a screen reader calls it when it has no [labelText].
  final String? semanticLabel;

  /// An icon before the text.
  final Widget? leading;

  /// An icon or a small button after it.
  final Widget? trailing;

  /// Words before the text that are not part of it, such as a currency.
  final String? prefixText;

  /// Words after the text that are not part of it, such as a unit.
  final String? suffixText;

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

  /// Whether it takes the focus when the page opens.
  final bool autofocus;

  /// The most lines it shows; null grows with the text.
  final int? maxLines;

  /// The least lines it shows.
  final int? minLines;

  /// The most characters it takes.
  final int? maxLength;

  /// How the text could go on, whole, from its first letter: while the caret is
  /// at the end, what it adds stands after it, fainter. Tab takes it all, Alt
  /// (Ctrl on Windows) with the arrow key one word, Escape hides it; typing the
  /// same letters goes on with it. On a phone a small button beside it takes it.
  /// Null: none.
  final String? suggestion;

  /// The menu over a selection.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [BacklitThemeData.textFieldStyle]: the light, the opening, the
  /// text, the icons, the corner, the padding and the least size.
  final BacklitStyle? style;

  /// Says what is wrong with the text, or null, in a [Form].
  final FormFieldValidator<String>? validator;

  /// Called with the text when the [Form] is saved.
  final FormFieldSetter<String>? onSaved;

  /// When [validator] runs by itself.
  final AutovalidateMode? autovalidateMode;

  /// Whether it has to be filled in.
  final bool required;

  @override
  State<BacklitTextField> createState() => _BacklitTextFieldState();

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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

class _BacklitTextFieldState extends State<BacklitTextField> {
  TextEditingController? _ownText;
  FocusNode? _ownFocus;
  final ScrollController _scroll = ScrollController();

  TextEditingController get _text =>
      widget.controller ?? (_ownText ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'BacklitTextField'));

  @override
  void didUpdateWidget(BacklitTextField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller ||
        old.focusNode != widget.focusNode) {
      if (widget.controller != null) {
        _ownText?.dispose();
        _ownText = null;
      }
      if (widget.focusNode != null) {
        _ownFocus?.dispose();
        _ownFocus = null;
      }
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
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
    final theme = BacklitTheme.of(context);
    final c = theme.colors;
    final layers = [widget.style, theme.textFieldStyle];
    final steady = BacklitPart(context, layers, {
      if (!widget.enabled) WidgetState.disabled,
    });
    final words = steady.text(theme.textTheme.body, steady.ink(c.ink));
    final raw = RawTextField(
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
      suggestionStyle: TextStyle(color: c.inkFaint),
      suggestionButtonBuilder: (context, take) => _TakeButton(take: take),
      onChanged: onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      contextMenuBuilder: widget.contextMenuBuilder,
      scrollController: _scroll,
      style: words,
      cursorColor: c.ink,
      cursorWidth: 1.5,
      builder: (context, details) => _opening(context, details, layers, words),
    );
    return backlitField(
      // One node for the name and the entry: it stays the same node as a
      // button comes and goes at the end of the field.
      labelText: widget.labelText ?? widget.semanticLabel,
      showsLabel: widget.labelText != null,
      helperText: widget.helperText,
      errorText: errorText,
      required: widget.required,
      enabled: widget.enabled,
      focusNode: _focus,
      child: raw,
    );
  }

  Widget _opening(
    BuildContext context,
    RawTextFieldDetails details,
    List<BacklitStyle?> layers,
    TextStyle words,
  ) {
    final states = {
      ...details.states,
      if (details.hovered) WidgetState.hovered,
      if (details.isError) WidgetState.error,
    };
    final part = BacklitPart(context, layers, states);
    final c = part.colors;
    final oneLine = widget.maxLines == 1;
    final quiet = words.copyWith(
      color: part.isDisabled ? c.inkOff : c.inkMuted,
    );
    final glyphs = IconThemeData(color: part.iconInk(c.inkMuted), size: 18);
    final least = part.look.minimumSize;
    final button = widget.trailing is BacklitFieldButton;
    final room = part.padding(
      EdgeInsetsDirectional.fromSTEB(16, 12, button ? 6 : 16, 12),
    );
    final tall = EdgeInsets.only(top: room.top, bottom: room.bottom);
    // Beside a line: in its middle. Beside several: at the first.
    Widget beside(Widget child) =>
        oneLine ? child : Padding(padding: tall, child: child);
    return BacklitTouch(
      child: BacklitSurface(
        states: states,
        effects: part.effects,
        face: backlitWellFace(part),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: least?.width ?? 0,
            minHeight: least?.height ?? backlitFieldHeight,
          ),
          child: Padding(
            padding: EdgeInsets.only(left: room.left, right: room.right),
            child: Row(
              crossAxisAlignment: oneLine
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              children: [
                if (widget.leading case final lead?) ...[
                  beside(IconTheme.merge(data: glyphs, child: lead)),
                  const SizedBox(width: 10),
                ],
                if (widget.prefixText case final before?) ...[
                  beside(Text(_apart(before), style: quiet)),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Padding(
                    padding: tall,
                    child: backlitEntry(
                      details,
                      part,
                      words,
                      hintText: widget.hintText,
                      oneLine: oneLine,
                    ),
                  ),
                ),
                if (widget.suffixText case final after?) ...[
                  const SizedBox(width: 6),
                  beside(Text(_apart(after), style: quiet)),
                ],
                if (widget.trailing case final end?) ...[
                  SizedBox(width: end is BacklitFieldButton ? 4 : 10),
                  if (end is BacklitFieldButton)
                    end
                  else
                    beside(IconTheme.merge(data: glyphs, child: end)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// What takes the suggested words, behind them: the Tab key's cap, or on a phone
// a small button with an arrow.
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
    final theme = BacklitTheme.of(context);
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
          child: BacklitSurface(
            effects: BacklitEffects.plain,
            face: BacklitFace(
              fill: _over ? c.raisedOver : c.raised,
              radius: 7,
              touch: 0,
            ),
            child: SizedBox(
              // No taller than a line of the text.
              height: 20,
              width: touch ? 36 : null,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: touch ? 0 : 7),
                child: Center(
                  widthFactor: touch ? null : 1,
                  child: touch
                      ? IconTheme.merge(
                          data: IconThemeData(
                            color: c.ink,
                            size: 16,
                            applyTextScaling: false,
                          ),
                          child: BacklitTheme.glyph(context, RawGlyph.forward),
                        )
                      : MediaQuery.withNoTextScaling(
                          child: Text(
                            'Tab',
                            style: theme.textTheme.caption.copyWith(
                              color: c.inkMuted,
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

/// A field's text with the words that show while it is empty. Not exported.
Widget backlitEntry(
  RawTextFieldDetails details,
  BacklitPart part,
  TextStyle words, {
  required String? hintText,
  required bool oneLine,
}) => Stack(
  children: [
    // Suggested words stand where the hint would.
    if (details.isEmpty && details.suggested == null && hintText != null)
      Positioned.fill(
        child: ExcludeSemantics(
          child: Text(
            hintText,
            style: words.copyWith(
              color: part.isDisabled
                  ? part.colors.inkOff
                  : part.colors.inkFaint,
            ),
            maxLines: oneLine ? 1 : null,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    details.editableText,
  ],
);

// [words] in the direction of their own first letter, whatever the field's:
// "https://" stays as written from right to left.
String _apart(String words) => '${Unicode.FSI}$words${Unicode.PDI}';

/// How tall a field is.
const double backlitFieldHeight = 46;

/// The opening of a part that takes something in: a text field, a select.
BacklitFace backlitWellFace(BacklitPart part) {
  final c = part.colors;
  final focused = part.isFocused && !part.isDisabled;
  final over = part.isOver && part.fillSaysOver;
  final own = part.face(
    BacklitFace.opening(
      fill: over ? Color.lerp(c.open, c.ink, 0.1)! : c.open,
      radius: 15,
      lamps: part.isError ? BacklitLamps.danger : null,
      lamp: part.isPlain || part.isDisabled || !(focused || part.isError)
          ? null
          : BacklitLamp(power: focused ? 0.8 : 0.45, gap: 11),
    ),
  );
  if (part.isDisabled) return own;
  return own.copyWith(
    line: focused ? 1 : 0,
    edge: part.isError && part.isPlain ? c.danger : null,
  );
}
