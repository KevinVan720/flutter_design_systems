/// A text field with a text before or after it.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';
import 'package:flutter/widgets.dart';

import '../../editing.dart';
import '../../parts/cap_center.dart';
import '../../parts/face.dart';
import '../../parts/field_frame.dart';
import '../../theme.dart';
import '../text-field/text_field.dart';
import '../../parts/content.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// A text field with a fixed text or a button in the same frame, such as
/// "https://".
///
/// ```dart
/// LedgerInputGroup(labelText: 'Shop address', before: Text('https://'), after: Text('.ledger.app'), hintText: 'your-shop')
/// ```
class LedgerInputGroup extends StatefulWidget {
  /// A field with what is [before] and [after] it.
  const LedgerInputGroup({
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.before,
    this.after,
    this.action,
    this.controller,
    this.focusNode,
    this.keyboardType,
    this.inputFormatters,
    this.isRequired = false,
    this.enabled = true,
    this.onChanged,
    this.style,
    super.key,
  });

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// What is before the text.
  final Widget? before;

  /// What is after the text.
  final Widget? after;

  /// A button at the end, such as one to copy the text.
  final Widget? action;

  /// The text controller; null creates one.
  final TextEditingController? controller;

  /// {@macro ledger.focusNode}
  final FocusNode? focusNode;

  /// The kind of keyboard.
  final TextInputType? keyboardType;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether something must be typed.
  final bool isRequired;

  /// Whether it can be used.
  final bool enabled;

  /// Called with the new text.
  final ValueChanged<String>? onChanged;

  /// Its style, over [LedgerComponentThemes.textField].
  ///
  /// Doesn't use `overlayColor` and `iconSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(ledgerSlotProperty('before', before, defaultValue: null))
      ..add(ledgerSlotProperty('after', after, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextInputType>(
          'keyboardType',
          keyboardType,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<TextInputFormatter>(
          'inputFormatters',
          inputFormatters,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('isRequired', value: isRequired, ifTrue: 'isRequired'))
      ..add(FlagProperty('enabled', value: enabled, ifTrue: 'enabled'))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      );
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  State<LedgerInputGroup> createState() => _LedgerInputGroupState();
}

class _LedgerInputGroupState extends State<LedgerInputGroup> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void dispose() {
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final enabled = widget.enabled;
    final so = LedgerStyleOf(
      [widget.style, t.components.textField],
      {
        if (!enabled) WidgetState.disabled,
        if (widget.errorText != null || RawInputDecorator.isErrorOf(context))
          WidgetState.error,
      },
    );
    final words = so.textStyleOver(LedgerTextField.textStyleOf(t));
    final height = ledgerGrownHeight(context, LedgerTextField.heightOf(t));
    final hint = widget.hintText;
    final box = RawTextEntryBox(
      minHeight: height,
      controller: hint == null ? null : _controller,
      hint: hint == null
          ? null
          : Text(
              hint,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: words
                  .copyWith(fontWeight: FontWeight.w400)
                  .colored(t.textTertiary),
            ),
      child: RawTextField(
        controller: _controller,
        focusNode: _focus,
        // What Material's field laid under the look's words, the words winning.
        style: _materialBody.merge(
          words.colored(
            so.foregroundColor ?? (enabled ? t.textPrimary : t.textTertiary),
          ),
        ),
        cursorColor: so.foregroundColor ?? t.textPrimary,
        cursorWidth: 1.5,
        enabled: enabled,
        maxLines: 1,
        keyboardType: widget.keyboardType,
        inputFormatters: widget.inputFormatters,
        onChanged: widget.onChanged,
        keyboardAppearance: t.brightness,
        contextMenuBuilder: LedgerTextContextMenu.editable,
        selectionControls: LedgerTextSelectionControls.of(
          RawPlatformScope.of(context),
        ),
        magnifierConfiguration: LedgerTextMagnifier.configuration,
      ),
    );
    final entry = ledgerCapCenter(words, box);
    final typed = hint == null ? entry : Semantics(hint: hint, child: entry);
    // The add-ons' words: the mono at 14, upright. Each takes at most
    // [_share] of the line, set smaller past it (at a large text size on a
    // phone), never cut, so the typed words keep their room.
    final mono = t.amount.copyWith(fontWeight: FontWeight.w400).tracked(0);
    final rule = so.sideColor ?? t.hairline;
    // Heard after the field's name, as the words it is read with.
    Widget addOn(Widget text, Color ink, double most) => ConstrainedBox(
      constraints: BoxConstraints(maxWidth: most),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: ledgerCapCenter(
          mono,
          ledgerText(
            text,
            maxLines: 1,
            softWrap: false,
            style: mono.colored(ink),
          ),
        ),
      ),
    );
    final group = RawInputGroup(
      focusNode: _focus,
      enabled: enabled,
      isError: widget.errorText != null || RawInputDecorator.isErrorOf(context),
      builder: (context, states, field) => LedgerSurface(
        style: LedgerSurfaceStyle(
          foregroundColor: !enabled
              ? t.textTertiary
              : states.contains(WidgetState.focused) ||
                    states.contains(WidgetState.hovered)
              ? t.textPrimary
              : t.textSecondary,
        ),
        builder: (context, s, field) => LayoutBuilder(
          builder: (context, box) => IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.before case final before?) ...[
                  addOn(before, s.foregroundColor, box.maxWidth * _share),
                  const SizedBox(width: _pad),
                  _Column(ink: rule),
                  const SizedBox(width: _pad),
                ],
                Expanded(child: field!),
                if (widget.after case final after?) ...[
                  const SizedBox(width: _pad),
                  _Column(ink: rule),
                  const SizedBox(width: _pad),
                  addOn(after, s.foregroundColor, box.maxWidth * _share),
                ],
                if (widget.action case final action?) ...[
                  const SizedBox(width: _pad),
                  _Column(ink: rule),
                  const SizedBox(width: _actionGap),
                  Center(widthFactor: 1, child: action),
                ],
              ],
            ),
          ),
        ),
        child: field,
      ),
      child: typed,
    );
    return RawInputDecorator(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      required: widget.isRequired,
      enabled: enabled,
      focusNode: _focus,
      builder: (context, parts) => LedgerFieldFrame(
        parts: parts,
        focusNode: _focus,
        labelCursor: SystemMouseCursors.text,
        line: parts.control,
        style: widget.style,
      ),
      child: group,
    );
  }

  // An add-on 10 off its column rule; an action 4 past its rule.
  static const double _pad = 10;
  static const double _actionGap = 4;

  /// The most of the width that what is before or after the text takes.
  static const double _share = .3;
}

/// The line between the text and what is before or after it.
class _Column extends StatelessWidget {
  const _Column({required this.ink});

  final Color ink;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: _clear),
    child: SizedBox(width: 1, child: ColoredBox(color: ink)),
  );

  static const double _clear = 12;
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
