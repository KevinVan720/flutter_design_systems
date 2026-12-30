import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'compact.dart';
import 'field.dart';
import 'in_field.dart';

/// A field for text: a white box with a grey line, which turns blue under a
/// pointer and gets a pale band while it is typed in.
///
/// On a phone it is a row without a box: its name small over the entry. Several
/// belong in an [AntForm].
///
/// ```dart
/// AntInput(
///   labelText: 'Email',
///   keyboardType: TextInputType.emailAddress,
///   errorText: missing ? 'Add the part after the @' : null,
///   onChanged: check,
/// )
/// ```
///
/// {@category Inputs}
class AntInput extends StatefulWidget {
  /// A field for a line of text, or for more with [maxLines].
  const AntInput({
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
    this.allowClear = false,
    this.showCount = false,
    this.size,
    this.variant,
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

  /// What stands after the text and is not part of it: a unit, an icon.
  final Widget? suffix;

  /// Whether a cross empties it once there is something in it.
  final bool allowClear;

  /// Whether it shows how many characters are in it.
  final bool showCount;

  /// How large it is; its form's size when null, and the middle one outside
  /// one. A phone's field has one size.
  final AntSize? size;

  /// How its box looks; as its form says when null.
  final AntFieldVariant? variant;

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

  /// How the text could read: what it has beyond the text typed stands after the
  /// cursor in grey. Tab takes it, or the small button behind it.
  final String? suggestion;

  /// The menu over a selection.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [AntThemeData.inputStyle]: the box, its line, the text, the
  /// icons, the corner, the padding and the least size.
  final AntStyle? style;

  /// Says what is wrong with the text, or null, in a [Form].
  final FormFieldValidator<String>? validator;

  /// Called with the text when the [Form] is saved.
  final FormFieldSetter<String>? onSaved;

  /// When [validator] runs by itself.
  final AutovalidateMode? autovalidateMode;

  /// Whether it has to be filled in.
  final bool required;

  @override
  State<AntInput> createState() => _AntInputState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'read only'))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _AntInputState extends State<AntInput> {
  TextEditingController? _ownText;
  FocusNode? _ownFocus;

  TextEditingController get _text =>
      widget.controller ?? (_ownText ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ?? (_ownFocus ??= FocusNode(debugLabel: 'AntInput'));

  @override
  void didUpdateWidget(AntInput old) {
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
    final size = AntFormScope.sizeOf(context, widget.size);
    final variant = AntFormScope.variantOf(context, widget.variant);
    final layers = antFieldLayers(
      widget.style,
      AntTheme.of(context).inputStyle,
      variant,
    );
    final part = AntPart(context, layers, {
      if (!widget.enabled) WidgetState.disabled,
    }, size: size);
    final style = antEntryStyle(part);
    return antField(
      size: size,
      // One node for the name and the entry: it stays the same node as a
      // cross comes and goes at the end of the field.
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
        suggestionStyle: TextStyle(color: part.colors.textTertiary),
        suggestionButtonBuilder: (context, take) => AntTakeButton(take: take),
        onChanged: onChanged,
        onSubmitted: widget.onSubmitted,
        onEditingComplete: widget.onEditingComplete,
        contextMenuBuilder: widget.contextMenuBuilder,
        style: style,
        cursorColor: part.isMobile ? part.colors.primary.base : style.color!,
        cursorWidth: part.isMobile ? 2 : 1,
        builder: (context, details) => AntEntryBox(
          details: details,
          layers: layers,
          size: size,
          variant: variant,
          hintText: widget.hintText,
          multiline: widget.maxLines != 1,
          prefix: widget.prefix,
          suffix: widget.suffix,
          count: widget.showCount
              ? ListenableBuilder(
                  listenable: _text,
                  builder: (context, _) {
                    final used = _text.text.characters.length;
                    final most = widget.maxLength;
                    return Text(most == null ? '$used' : '$used / $most');
                  },
                )
              : null,
          onClear: !widget.allowClear || widget.readOnly
              ? null
              : () {
                  _text.clear();
                  onChanged?.call('');
                },
        ),
      ),
    );
  }
}

/// The words in a field. Not exported.
TextStyle antEntryStyle(AntPart part) {
  // A phone's fields are pale as a whole when they are off.
  final phone = part.isMobile;
  return part.text(
    phone ? part.type.large : part.words,
    part.ink(phone ? part.colors.text : part.inkOwn),
  );
}

/// A field's text in its box, with what stands beside it. Not exported.
class AntEntryBox extends StatefulWidget {
  /// The box round [details]' text.
  const AntEntryBox({
    super.key,
    required this.details,
    required this.layers,
    required this.size,
    required this.variant,
    required this.hintText,
    this.multiline = false,
    this.prefix,
    this.suffix,
    this.count,
    this.onClear,
    this.corners,
    this.textAlign = TextAlign.start,
  });

  /// What the field knows.
  final RawTextFieldDetails details;

  /// Its styles, the first wins.
  final AntLayers layers;

  /// How large it is.
  final AntSize size;

  /// How its box looks.
  final AntFieldVariant variant;

  /// Shown while it is empty.
  final String? hintText;

  /// Whether it holds several lines.
  final bool multiline;

  /// What stands before the text.
  final Widget? prefix;

  /// What stands after it.
  final Widget? suffix;

  /// How much is in it, in words.
  final Widget? count;

  /// Empties it; no cross when null.
  final VoidCallback? onClear;

  /// Its corners where they are not its size's: a field joined to a button.
  final BorderRadius? corners;

  /// Where [hintText] stands in it.
  final TextAlign textAlign;

  @override
  State<AntEntryBox> createState() => _AntEntryBoxState();
}

class _AntEntryBoxState extends State<AntEntryBox> {
  // Whether the keyboard brought the focus: a phone's field without a box
  // shows a ring then.
  late final RawFocusShown _ring;
  bool _was = false;

  bool get _focused =>
      widget.details.states.contains(WidgetState.focused) &&
      !widget.details.states.contains(WidgetState.disabled);

  @override
  void initState() {
    super.initState();
    _ring = RawFocusShown((_) {
      if (mounted) setState(() {});
    });
    _was = _focused;
    if (_was) _ring.onFocusChange(true);
  }

  @override
  void didUpdateWidget(AntEntryBox old) {
    super.didUpdateWidget(old);
    if (_focused == _was) return;
    _was = _focused;
    // Outside the build that brought the news.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _ring.onFocusChange(_was);
    });
  }

  @override
  void dispose() {
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final part = AntPart(
      context,
      widget.layers,
      widget.details.states,
      size: widget.size,
    );
    final style = antEntryStyle(part);
    final entry = antEntry(
      widget.details,
      part,
      style,
      hintText: widget.hintText,
      oneLine: !widget.multiline,
      textAlign: widget.textAlign,
    );
    return part.isMobile
        ? _phone(context, part, style, entry)
        : _box(part, style, entry);
  }

  Widget _aside(AntPart part, TextStyle style, Widget child, {Color? color}) {
    final ink = part.iconInk(color ?? antAside(part));
    return AntWords(
      style: style.copyWith(color: ink),
      icon: ink,
      iconSize: part.look.iconSize ?? style.fontSize,
      child: child,
    );
  }

  Widget? _cross(AntPart part, {required double size, required Color color}) {
    final clear = widget.onClear;
    if (clear == null) return null;
    final shows = !widget.details.isEmpty && !part.isDisabled;
    // It keeps its room, so that the text does not move as it comes.
    return Visibility.maintain(
      visible: shows,
      child: AntClearCross(size: size, color: color, onPressed: clear),
    );
  }

  Widget _box(AntPart part, TextStyle style, Widget entry) {
    final c = part.colors;
    final active = _focused;
    final line = style.fontSize! * style.height!;
    final face = AntJoint.faceOf(
      part,
      antFieldFace(part, variant: widget.variant, active: active),
    );
    final corners = widget.corners;
    final count = widget.count;
    final note = style.copyWith(color: c.textTertiary);
    final least = part.look.minimumSize;
    final cross = _cross(
      part,
      size: part.type.small.fontSize!,
      color: c.textQuaternary,
    );
    final room = part.padding(
      EdgeInsets.symmetric(
        horizontal: antFieldEdge(part, widget.variant),
        vertical: (part.height - line).clamp(0, 99) / 2,
      ),
    );
    // What stands beside the words has the middle of their first line and is no
    // higher than a field of one line, a button too.
    final high =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) *
            style.height! +
        room.vertical;
    Widget beside(Widget child) => ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: widget.multiline ? high : 0,
        maxHeight: high,
      ),
      child: AntInField(
        most: high - 8,
        child: Center(widthFactor: 1, heightFactor: 1, child: child),
      ),
    );
    final box = AntSurface(
      face: corners == null || face.corners != null
          ? face
          : face.copyWith(corners: corners),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: least?.width ?? 0,
          minHeight: least?.height ?? part.height,
        ),
        child: Padding(
          padding: EdgeInsets.only(left: room.left, right: room.right),
          child: Row(
            crossAxisAlignment: widget.multiline
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              if (widget.prefix case final own?)
                beside(
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 4),
                    child: _aside(part, style, own),
                  ),
                ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: room.top, bottom: room.bottom),
                  child: entry,
                ),
              ),
              if (cross != null)
                AntReach(
                  child: beside(
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 4),
                      child: cross,
                    ),
                  ),
                ),
              if (count != null)
                beside(
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 4),
                    child: ExcludeSemantics(
                      child: DefaultTextStyle(style: note, child: count),
                    ),
                  ),
                ),
              if (widget.suffix case final own?)
                AntReach(
                  child: beside(
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 4),
                      child: _aside(part, style, own),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return antUnderline(
      part,
      variant: widget.variant,
      active: active,
      child: box,
    );
  }

  Widget _phone(
    BuildContext context,
    AntPart part,
    TextStyle style,
    Widget entry,
  ) {
    final c = part.colors;
    final count = widget.count;
    final cross = _cross(part, size: 15, color: c.textQuaternary);
    final row = Row(
      crossAxisAlignment: widget.multiline
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        if (widget.prefix case final own?)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: _aside(part, style, own),
          ),
        Expanded(child: entry),
        if (cross != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 8),
            child: cross,
          ),
        if (widget.suffix case final own?)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 8),
            child: _aside(part, style, own),
          ),
      ],
    );
    return antPale(
      part,
      AntSurface(
        face: part.rimmed(
          AntFace(
            fill: part.look.backgroundColor ?? c.container.withValues(alpha: 0),
            line: part.look.sideColor,
            radius: part.corners.base,
            corners: part.look.borderRadius?.resolve(part.direction),
            focus: _ring.value && _focused,
            focusGap: 3,
          ),
        ),
        child: Padding(
          padding: part.padding(EdgeInsets.zero),
          child: count == null
              ? row
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    row,
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        heightFactor: 1,
                        child: ExcludeSemantics(
                          child: DefaultTextStyle(
                            style: style.copyWith(color: c.textTertiary),
                            child: count,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// A field's text with the words that show while it is empty. Not exported.
Widget antEntry(
  RawTextFieldDetails details,
  AntPart part,
  TextStyle style, {
  required String? hintText,
  required bool oneLine,
  TextAlign textAlign = TextAlign.start,
}) => Stack(
  children: [
    if (details.isEmpty && hintText != null)
      Positioned.fill(
        child: ExcludeSemantics(
          child: Text(
            hintText,
            style: style.copyWith(color: part.colors.textQuaternary),
            textAlign: textAlign,
            maxLines: oneLine ? 1 : null,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    details.editableText,
  ],
);

/// What takes suggested words, behind them: the sign of the Tab key, or an arrow
/// under a finger. Not exported.
class AntTakeButton extends StatefulWidget {
  /// A button that calls [take].
  const AntTakeButton({super.key, required this.take});

  /// Takes the words.
  final VoidCallback take;

  @override
  State<AntTakeButton> createState() => _AntTakeButtonState();
}

class _AntTakeButtonState extends State<AntTakeButton> {
  bool _over = false;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, const [], const {});
    final c = part.colors;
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
              color: _over ? c.fillSecondary : c.fillTertiary,
              borderRadius: BorderRadius.circular(part.corners.sm),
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
                      ? AntIcon(
                          AntIcons.rightOutlined,
                          size: 12,
                          color: c.textSecondary,
                        )
                      : MediaQuery.withNoTextScaling(
                          child: Text(
                            'Tab',
                            style: part.type.small.copyWith(
                              fontSize: 11,
                              height: 1,
                              color: c.textSecondary,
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

/// The cross in a grey circle that empties a field. Not exported.
class AntClearCross extends StatelessWidget {
  /// A cross [size] wide.
  const AntClearCross({
    super.key,
    required this.size,
    required this.color,
    required this.onPressed,
  });

  /// How large it is.
  final double size;

  /// Its colour at rest.
  final Color color;

  /// Empties the field.
  final VoidCallback onPressed;

  @override
  // The field keeps the keyboard: Tab goes on to the next field, and Escape or
  // the backspace key empty this one.
  Widget build(BuildContext context) => ExcludeFocus(
    child: AntReach(
      child: RawButton(
        onPressed: onPressed,
        semanticLabel: RawWidgetsLocalizations.of(context).clearButtonTooltip,
        builder: (context, states, _) {
          final part = AntPart(context, const [], states);
          final c = part.colors;
          return AntWords(
            style: part.type.base.copyWith(
              color: part.isMobile
                  ? (part.isPressed ? c.textTertiary : color)
                  : part.pick(color, c.textTertiary, c.text),
            ),
            iconSize: size,
            child: Padding(
              padding: EdgeInsets.all(part.isMobile ? 4 : 0),
              child: AntIcon(
                part.isMobile
                    ? AntMarks.closeCircle
                    : AntIcons.closeCircleFilled,
              ),
            ),
          );
        },
      ),
    ),
  );
}

/// A field to search in, with a button at its end that does it; on a phone a
/// grey field with a glass in it.
///
/// ```dart
/// AntSearch(
///   hintText: 'Search tasks',
///   onSubmitted: search,
/// )
/// ```
///
/// {@category Inputs}
class AntSearch extends StatefulWidget {
  /// A field to search in.
  const AntSearch({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.semanticLabel,
    this.size,
    this.allowClear = true,
    this.showButton = true,
    this.enterButton = false,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// Its name for a screen reader, where no [labelText] shows one; "Search" in
  /// the reader's language when null.
  final String? semanticLabel;

  /// How large it is; its form's size when null, and the middle one outside
  /// one.
  final AntSize? size;

  /// Whether a cross empties it.
  final bool allowClear;

  /// Whether a computer's has a button at its end; without one a glass stands
  /// before the words.
  final bool showButton;

  /// Whether that button is filled with the main colour.
  final bool enterButton;

  /// Called with the text as it changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text on Enter and by the button.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its look over [AntThemeData.inputStyle].
  final AntStyle? style;

  @override
  State<AntSearch> createState() => _AntSearchState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'off'))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _AntSearchState extends State<AntSearch> {
  TextEditingController? _own;
  FocusNode? _ownFocus;

  TextEditingController get _text =>
      widget.controller ?? (_own ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ?? (_ownFocus ??= FocusNode(debugLabel: 'AntSearch'));

  @override
  void didUpdateWidget(AntSearch old) {
    super.didUpdateWidget(old);
    if (widget.focusNode != null) {
      _ownFocus?.dispose();
      _ownFocus = null;
    }
    if (widget.controller != null) {
      _own?.dispose();
      _own = null;
    }
  }

  @override
  void dispose() {
    _own?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  void _clear() {
    _text.clear();
    widget.onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final size = AntFormScope.sizeOf(context, widget.size);
    final variant = AntFormScope.variantOf(context, null);
    final theme = AntTheme.of(context);
    final phone = theme.isMobile;
    final layers = antFieldLayers(
      widget.style,
      theme.inputStyle,
      // A phone's always has its box.
      phone ? AntFieldVariant.outlined : variant,
    );
    final part = AntPart(context, layers, {
      if (!widget.enabled) WidgetState.disabled,
    }, size: size);
    final joined = !phone && widget.showButton;
    final round = Radius.circular(part.radius);
    final style = phone
        ? part.text(
            part.type.base.copyWith(height: 19 / 15),
            part.ink(part.colors.text),
          )
        : antEntryStyle(part);
    final field = ValueListenableBuilder<TextEditingValue>(
      valueListenable: _text,
      builder: (context, value, child) => CallbackShortcuts(
        bindings: {
          // With nothing to clear, Escape goes on to what holds the field.
          if (value.text.isNotEmpty && widget.enabled)
            const SingleActivator(LogicalKeyboardKey.escape): _clear,
        },
        child: child!,
      ),
      child: RawTextField(
        controller: _text,
        focusNode: _focus,
        hintText: widget.hintText,
        enabled: widget.enabled,
        autofocus: widget.autofocus,
        textInputAction: TextInputAction.search,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        style: style,
        cursorColor: phone ? part.colors.primary.base : style.color!,
        cursorWidth: phone ? 2 : 1,
        builder: (context, details) => phone
            ? _phoneBox(context, details, layers, style)
            : AntEntryBox(
                details: details,
                layers: layers,
                size: size,
                variant: variant,
                hintText: widget.hintText,
                prefix: joined ? null : const AntIcon(AntIcons.searchOutlined),
                onClear: widget.allowClear ? _clear : null,
                corners: joined
                    ? BorderRadiusDirectional.horizontal(start: round)
                          .resolve(part.direction)
                    : null,
              ),
      ),
    );
    final whole = !joined
        ? field
        : Row(
            children: [
              Expanded(child: field),
              // One line between them, not two.
              Transform.translate(
                offset: Offset(part.direction == TextDirection.ltr ? -1 : 1, 0),
                child: AntButton.icon(
                  type: widget.enterButton
                      ? AntButtonType.primary
                      : AntButtonType.standard,
                  size: size,
                  icon: const AntIcon(AntIcons.searchOutlined),
                  semanticLabel: words.searchFieldLabel,
                  style: AntStyle(
                    // It reaches the field's end, over the line it lies on.
                    minimumSize: WidgetStatePropertyAll(
                      Size(
                        part.height + (widget.enterButton ? 15 : 1),
                        part.height,
                      ),
                    ),
                    borderRadius: WidgetStatePropertyAll(
                      BorderRadiusDirectional.horizontal(end: round),
                    ),
                  ),
                  onPressed: !widget.enabled
                      ? null
                      : () => widget.onSubmitted?.call(_text.text),
                ),
              ),
            ],
          );
    return antField(
      size: size,
      labelText:
          widget.labelText ?? widget.semanticLabel ?? words.searchFieldLabel,
      showsLabel: widget.labelText != null,
      enabled: widget.enabled,
      focusNode: _focus,
      // The button is reached apart from the field.
      mergeSemantics: joined ? false : null,
      bare: true,
      child: whole,
    );
  }

  Widget _phoneBox(
    BuildContext context,
    RawTextFieldDetails details,
    AntLayers layers,
    TextStyle style,
  ) {
    final part = AntPart(context, layers, details.states);
    final c = part.colors;
    final active = part.isFocused && !part.isDisabled;
    return antPale(
      part,
      AntSurface(
        face: part.rimmed(
          AntFace(
            fill:
                part.look.backgroundColor ??
                (active ? c.container : c.fillTertiary),
            line: part.look.sideColor ?? (active ? c.primary.base : null),
            radius: part.corner(6),
            corners: part.look.borderRadius?.resolve(part.direction),
          ),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 32),
          child: Padding(
            padding: part.padding(
              const EdgeInsetsDirectional.only(start: 9, end: 9),
            ),
            child: Row(
              children: [
                AntIcon(
                  AntMarks.search,
                  size: part.look.iconSize ?? 16,
                  color: part.iconInk(c.textQuaternary),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Stack(
                    children: [
                      if (details.isEmpty && widget.hintText != null)
                        Positioned.fill(
                          child: ExcludeSemantics(
                            child: Text(
                              widget.hintText!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: style.copyWith(
                                color: active
                                    ? c.textQuaternary
                                    : c.textTertiary,
                              ),
                            ),
                          ),
                        ),
                      details.editableText,
                    ],
                  ),
                ),
                if (widget.allowClear && !details.isEmpty && widget.enabled)
                  AntClearCross(
                    size: 15,
                    color: c.textQuaternary,
                    onPressed: _clear,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
