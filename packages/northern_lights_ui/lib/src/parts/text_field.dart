import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/caret.dart';
import '../light/face.dart';
import '../light/lights.dart';
import '../light/surface.dart';
import '../light/touch.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'in_field.dart';
import 'well.dart' show AuroraFieldButton;

/// A text field: a dark well whose lower edge is lit under the caret, and
/// whose light follows it as the words come.
///
/// With an [errorText] (or a [validator]'s) its light is warm and the words
/// say what to do. Without light, a white line goes round a field that has the
/// caret.
///
/// ```dart
/// AuroraTextField(
///   labelText: 'Email',
///   keyboardType: TextInputType.emailAddress,
///   errorText: missing ? 'Add the part after the dot' : null,
///   onChanged: check,
/// )
/// ```
///
/// {@category Inputs}
class AuroraTextField extends StatefulWidget {
  /// A field for a line of text, or for more with [maxLines].
  const AuroraTextField({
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

  /// An icon before the text.
  final Widget? leading;

  /// An icon or a small button after it; in a field for several lines an
  /// [AuroraFieldButton] stands on the last.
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

  /// Whether it takes the focus when it first appears.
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

  /// Its look over [AuroraThemeData.textFieldStyle]: the light, the well, the
  /// text, the icons, the corner, the padding and the least size.
  final AuroraStyle? style;

  /// Says what is wrong with the text, or null, in a [Form].
  final FormFieldValidator<String>? validator;

  /// Called with the text when the [Form] is saved.
  final FormFieldSetter<String>? onSaved;

  /// When [validator] runs by itself.
  final AutovalidateMode? autovalidateMode;

  /// Whether it has to be filled in.
  final bool required;

  @override
  State<AuroraTextField> createState() => _AuroraTextFieldState();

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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

class _AuroraTextFieldState extends State<AuroraTextField> {
  TextEditingController? _ownText;
  FocusNode? _ownFocus;
  final ScrollController _scroll = ScrollController();
  late AuroraCaret _caret;

  TextEditingController get _text =>
      widget.controller ?? (_ownText ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'AuroraTextField'));

  @override
  void initState() {
    super.initState();
    _caret = AuroraCaret(controller: _text, focusNode: _focus);
    // A long line scrolls under the caret.
    _scroll.addListener(_moved);
  }

  @override
  void didUpdateWidget(AuroraTextField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller ||
        old.focusNode != widget.focusNode) {
      _caret.dispose();
      if (widget.controller != null) {
        _ownText?.dispose();
        _ownText = null;
      }
      if (widget.focusNode != null) {
        _ownFocus?.dispose();
        _ownFocus = null;
      }
      _caret = AuroraCaret(controller: _text, focusNode: _focus);
    }
  }

  @override
  void dispose() {
    _caret.dispose();
    _scroll.dispose();
    _ownText?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  void _moved() => _caret.update();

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
    final theme = AuroraTheme.of(context);
    final c = theme.colors;
    final layers = [widget.style, theme.textFieldStyle];
    final steady = AuroraPart(context, layers, {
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
      builder: (context, details) => _well(context, details, layers, words),
    );
    return auroraField(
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

  Widget _well(
    BuildContext context,
    RawTextFieldDetails details,
    List<AuroraStyle?> layers,
    TextStyle words,
  ) {
    final states = {
      ...details.states,
      if (details.hovered) WidgetState.hovered,
      if (details.isError) WidgetState.error,
    };
    final part = AuroraPart(context, layers, states);
    final c = part.colors;
    final oneLine = widget.maxLines == 1;
    final quiet = words.copyWith(
      color: part.isDisabled ? c.inkOff : c.inkMuted,
    );
    final glyphs = IconThemeData(color: part.iconInk(c.inkMuted), size: 18);
    final least = part.look.minimumSize;
    final button = widget.trailing is AuroraFieldButton;
    final room = part.padding(
      EdgeInsetsDirectional.fromSTEB(14, 11, button ? 6 : 14, 11),
    );
    final tall = EdgeInsets.only(top: room.top, bottom: room.bottom);
    // Beside a line: in its middle. Beside several: at the first.
    Widget beside(Widget child) =>
        oneLine ? child : Padding(padding: tall, child: child);
    final text = Row(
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
            child: auroraEntry(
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
      ],
    );
    // What is at the end stands on the last line, where the text goes on. A finger's
    // button is higher than that line, and has the room over and under the words then.
    final line =
        MediaQuery.textScalerOf(context).scale(words.fontSize!) *
            words.height! +
        room.vertical;
    final trailing = widget.trailing;
    final more = trailing != null
        ? math.max(
            0.0,
            (RawTapTargets.of(context).inputOn() == RawInput.touch ? 44 : 30) -
                line,
          )
        : 0.0;
    final row = Padding(
      padding: EdgeInsets.only(left: room.left, right: room.right),
      child: trailing != null
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: more / 2),
                    child: text,
                  ),
                ),
                SizedBox(width: button ? 4 : 10),
                // As high as the line, whatever it is itself: the words stay
                // where they are as it comes.
                SizedBox(
                  height: line + more,
                  child: button
                      ? OverflowBox(
                          fit: OverflowBoxFit.deferToChild,
                          minHeight: 0,
                          maxHeight: double.infinity,
                          child: trailing,
                        )
                      : Center(
                          widthFactor: 1,
                          child: AuroraInField(
                            most: line + more - 8,
                            child: IconTheme.merge(
                              data: glyphs,
                              child: trailing,
                            ),
                          ),
                        ),
                ),
              ],
            )
          : text,
    );
    final size = BoxConstraints(
      minWidth: least?.width ?? 0,
      minHeight: least?.height ?? part.height + (part.isTouch ? 2 : 4),
    );
    return AuroraTouch(
      child: AuroraSurface(
        // Its own face shows the focus.
        states: states.difference(const {WidgetState.focused}),
        effects: part.effects,
        caret: _caret,
        face: auroraWellFace(part),
        // Several lines begin at the top of a field an app makes taller; a first
        // line alone stands in the middle, as in a field for one line.
        child: oneLine
            ? ConstrainedBox(
                constraints: size,
                child: Align(heightFactor: 1, child: row),
              )
            : Align(
                alignment: AlignmentDirectional.topStart,
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: size,
                  child: Align(heightFactor: 1, child: row),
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
    final theme = AuroraTheme.of(context);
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
          child: AuroraSurface(
            face: AuroraFace(
              fill: _over ? c.raisedOver : c.raised,
              hairline: 0.12,
              radius: 6,
              reach: 0,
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
                          child: theme.glyphs.build(context, RawGlyph.forward),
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
Widget auroraEntry(
  RawTextFieldDetails details,
  AuroraPart part,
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

/// The face of a well that takes something in: a text field, a select.
AuroraFace auroraWellFace(AuroraPart part) {
  final c = part.colors;
  final focused = part.isFocused && !part.isDisabled;
  final wrong = part.isError && !part.hasErrorSide;
  final own = part.face(AuroraFace(fill: c.well, hairline: 0.11, radius: 13));
  if (part.isDisabled) return own.copyWith(hairline: 0.07);
  if (part.isPlain) {
    return own.copyWith(
      hairline: part.isPressed ? 0.34 : (part.isHovered ? 0.24 : null),
      line: focused ? 1 : 0,
      edge: wrong ? c.danger : null,
    );
  }
  return own.copyWith(
    line: 0,
    hairline: focused ? (c.isDark ? 0.34 : 0.62) : null,
    lights: part.isError ? AuroraLights.danger : null,
    flare: focused ? const AuroraFlare(width: 1, maxWidth: 240) : null,
    // What is wrong has a red line round it: light would read as in use.
    edge: wrong ? c.danger : null,
  );
}
