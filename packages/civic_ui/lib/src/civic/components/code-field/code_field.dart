import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../material.dart';
import '../../parts/corners.dart';
import '../../parts/field_frame.dart';
import '../../parts/style_slots.dart';
import '../../parts/words.dart';
import '../../theme.dart';

// A code's caller builds its controller and reads the code.
export 'package:ui_core/ui_core.dart' show RawOtpController;

/// A field for a code that was sent to the user. It is one field, so a code can
/// be pasted or filled in from a message.
///
/// ```dart
/// CivicCodeField(
///   labelText: 'Security code',
///   helperText: 'We sent a 6 digit code to 07700 900 123.',
///   onCompleted: (code) => confirm(code),
/// )
/// ```
class CivicCodeField extends StatefulWidget {
  /// A field for a code of [length] characters.
  const CivicCodeField({
    super.key,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.labelText,
    this.helperText,
    this.errorText,
    this.onChanged,
    this.onCompleted,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
    this.obscureText = false,
    this.keyboardType = TextInputType.number,
    this.inputFormatters = const [],
    this.style,
  }) : assert(length > 0);

  /// The number of characters. The one of a [controller] wins.
  final int length;

  /// The controller of the code; null creates one.
  final RawOtpController? controller;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// The label.
  final String? labelText;

  /// The help text under the label.
  final String? helperText;

  /// The error text; null when there is no error.
  final String? errorText;

  /// Called with the code while it changes.
  final ValueChanged<String>? onChanged;

  /// Called with the code when it is complete.
  final ValueChanged<String>? onCompleted;

  /// Called with the code when the user presses the button for done on the
  /// keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// {@macro civic.autofocus}
  final bool autofocus;

  /// Whether the characters are hidden, as for a PIN.
  final bool obscureText;

  /// The kind of keyboard; numbers unless you set it.
  final TextInputType keyboardType;

  /// Formats what is typed, such as to make letters large.
  final List<TextInputFormatter> inputFormatters;

  /// Its style, over [CivicThemeData.textFieldStyle].
  ///
  /// Doesn't use `side`, `iconSize` and `shadows`.
  final CivicStyle? style;

  @override
  State<CivicCodeField> createState() => _CivicCodeFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('length', length))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('obscureText', value: obscureText, ifTrue: 'hidden'))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

class _CivicCodeFieldState extends State<CivicCodeField> {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());
  bool _hovered = false;

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final hasError =
        widget.errorText != null || RawInputDecorator.isErrorOf(context);
    final field = MouseRegion(
      cursor: widget.enabled ? SystemMouseCursors.text : MouseCursor.defer,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: ListenableBuilder(
        listenable: _focus,
        builder: (context, _) {
          final states = {
            if (_focus.hasFocus) WidgetState.focused,
            if (_hovered) WidgetState.hovered,
            if (!widget.enabled) WidgetState.disabled,
            if (hasError) WidgetState.error,
          };
          final so = RawStyleOf([widget.style, t.textFieldStyle], states);
          final figures = text.code
              .copyWith(fontSize: text.headingM.fontSize, height: 1.2)
              .merge(so.textStyle)
              .copyWith(
                color:
                    so.foregroundColor ??
                    (widget.enabled ? t.textPrimary : t.textDisabled),
              );
          return RawOtpField(
            length: widget.length,
            controller: widget.controller,
            focusNode: _focus,
            autofocus: widget.autofocus,
            enabled: widget.enabled,
            isError: hasError,
            obscureText: widget.obscureText,
            keyboardType: widget.keyboardType,
            inputFormatters: widget.inputFormatters,
            semanticLabel:
                widget.labelText ??
                civicLocalizedText(
                  context,
                  'Code',
                  RawWidgetsLocalizations.of(context).oneTimeCodeLabel,
                ),
            onChanged: widget.onChanged,
            onCompleted: widget.onCompleted,
            onSubmitted: widget.onSubmitted,
            slotBuilder: (context, slot) =>
                _Place(slot: slot, style: figures, rule: t.textSecondary),
            layoutBuilder: (context, slots) => Align(
              alignment: AlignmentDirectional.centerStart,
              child: civicSized(
                so,
                CivicWell(
                  fill:
                      so.backgroundColor ??
                      (widget.enabled ? t.background : t.disabledFill),
                  stateSide: civicSignalSide(t, so),
                  edgeColor:
                      so.sideColor ??
                      (hasError
                          ? t.danger
                          : widget.enabled
                          ? t.border
                          : t.textDisabled),
                  shape: civicFieldOutline(
                    t,
                    so,
                    most: civicGrownControlHeightOf(context, so) / 2,
                  ),
                  focused: _focus.hasFocus,
                  child: Padding(
                    padding:
                        so.padding(Directionality.of(context)) ??
                        const EdgeInsets.symmetric(
                          horizontal: CivicMetrics.edge + CivicSpacing.s12,
                          vertical: CivicMetrics.edge + CivicSpacing.s8,
                        ),
                    child: Directionality(
                      // A code reads left to right in every language.
                      textDirection: TextDirection.ltr,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: CivicSpacing.s4,
                        children: slots,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
    if (widget.labelText == null &&
        widget.helperText == null &&
        widget.errorText == null) {
      return field;
    }
    return RawInputDecorator(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: widget.enabled,
      focusNode: _focus,
      builder: (context, parts) =>
          CivicFieldFrame(parts: parts, labelFocuses: true),
      child: field,
    );
  }
}

/// The place of one character.
class _Place extends StatelessWidget {
  const _Place({required this.slot, required this.style, required this.rule});

  final RawOtpSlot slot;
  final TextStyle style;
  final Color rule;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context);
    final size = style.fontSize ?? 27;
    final w = scale.scale(size * 0.72);
    final h = scale.scale(size * 1.2);
    final shown = slot.obscured && slot.character.isNotEmpty
        ? '•'
        : slot.character;
    return SizedBox(
      width: w,
      height: h + 6,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(shown, style: style, textAlign: TextAlign.center),
          if (slot.character.isEmpty)
            PositionedDirectional(
              start: 2,
              end: 2,
              bottom: 2,
              child: Container(height: 2, color: rule),
            ),
          if (slot.active && slot.focused)
            PositionedDirectional(
              start: slot.character.isEmpty ? w / 2 - 1 : w - 2,
              top: 4,
              bottom: 6,
              child: Container(width: 2, color: style.color),
            ),
        ],
      ),
    );
  }
}
