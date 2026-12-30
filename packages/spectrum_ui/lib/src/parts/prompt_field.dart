import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/colors.dart';
import '../theme/scale.dart';
import '../theme/static_color.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'action_group.dart';
import 'button.dart';
import 'common.dart';
import 'prompt_light.dart';
import 'text_field.dart';

/// A text field for a message to an AI, with a button to send it.
///
/// Enter sends the text and Shift+Enter starts a new line. On an on-screen
/// keyboard, Enter starts a new line.
///
/// ```dart
/// SpectrumPromptField(
///   hintText: 'Ask about the film',
///   sendLabel: 'Send',
///   onSubmitted: ask,
///   stopLabel: 'Stop',
///   onStop: stop,
///   isGenerating: isWriting,
/// )
/// ```
///
/// {@category Inputs}
class SpectrumPromptField extends StatefulWidget {
  /// A field that sends its text to [onSubmitted].
  const SpectrumPromptField({
    super.key,
    required this.onSubmitted,
    required this.sendLabel,
    this.isGenerating = false,
    this.onStop,
    this.stopLabel,
    this.controller,
    this.focusNode,
    this.hintText,
    this.leading,
    this.attachments,
    this.actions = const [],
    this.trailing = const [],
    this.isCompact = false,
    this.maxLines = 8,
    this.autofocus = false,
    this.semanticLabel,
    this.style,
  }) : assert(
         onStop == null || stopLabel != null,
         'A field that can stop needs a stopLabel.',
       );

  /// Called with the text when it is sent, which also empties the field; null
  /// disables it.
  final ValueChanged<String>? onSubmitted;

  /// The name of the button to send, for a screen reader.
  final String sendLabel;

  /// Whether an answer is being written. The field then glows, and while it is
  /// empty its button stops the answer.
  final bool isGenerating;

  /// Called to stop the answer; null means it can't be stopped. It needs a
  /// [stopLabel].
  final VoidCallback? onStop;

  /// The name of the button to stop, for a screen reader.
  final String? stopLabel;

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Shown while it is empty.
  final String? hintText;

  /// Something before the text, such as a [SpectrumPixelLoader].
  final Widget? leading;

  /// Something above the text that is sent with it, such as files. The field
  /// can then be sent without text.
  final Widget? attachments;

  /// Buttons at the start, below the text.
  final List<Widget> actions;

  /// Buttons before the one to send.
  final List<Widget> trailing;

  /// Whether it is smaller and has no ring around it.
  final bool isCompact;

  /// The most lines before the text scrolls.
  final int maxLines;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader; [hintText] when null.
  final String? semanticLabel;

  /// Its style, over [SpectrumThemeData.promptFieldStyle].
  ///
  /// Uses only `foregroundColor` and `textStyle`.
  final SpectrumStyle? style;

  @override
  State<SpectrumPromptField> createState() => _SpectrumPromptFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(StringProperty('sendLabel', sendLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'isGenerating',
          value: isGenerating,
          ifTrue: 'isGenerating',
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onStop', onStop))
      ..add(StringProperty('stopLabel', stopLabel, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(IntProperty('actions', actions.length))
      ..add(IntProperty('trailing', trailing.length))
      ..add(FlagProperty('isCompact', value: isCompact, ifTrue: 'isCompact'))
      ..add(IntProperty('maxLines', maxLines, defaultValue: null))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

class _SpectrumPromptFieldState extends State<SpectrumPromptField> {
  TextEditingController? _ownText;
  FocusNode? _ownFocus;
  bool _isHovered = false;

  TextEditingController get _text =>
      widget.controller ?? (_ownText ??= TextEditingController());
  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'SpectrumPromptField'));

  bool get _isEmpty => _text.text.trim().isEmpty && widget.attachments == null;

  @override
  void dispose() {
    _ownText?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  void _send() {
    final send = widget.onSubmitted;
    if (send == null || _isEmpty) return;
    final words = _text.text;
    _text.clear();
    send(words);
    _focus.requestFocus();
  }

  // Enter sends, but not one that ends a word being put together.
  KeyEventResult _key(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.enter &&
            event.logicalKey != LogicalKeyboardKey.numpadEnter ||
        HardwareKeyboard.instance.isShiftPressed ||
        HardwareKeyboard.instance.isAltPressed ||
        _text.value.isComposingRangeValid) {
      return KeyEventResult.ignored;
    }
    _send();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final compact = widget.isCompact;
    final layers = [widget.style, SpectrumTheme.of(context).promptFieldStyle];
    final enabled = widget.onSubmitted != null;
    return RawWholeInView(
      child: ListenableBuilder(
        listenable: Listenable.merge([_text, _focus]),
        builder: (context, _) {
          final part = SpectrumPart(context, layers, {
            if (!enabled) WidgetState.disabled,
            if (_isHovered) WidgetState.hovered,
            if (_focus.hasFocus) WidgetState.focused,
          }, size: compact ? SpectrumSize.s : SpectrumSize.m);
          final c = part.colors;
          final written = _focus.hasFocus || _text.text.isNotEmpty;
          final type = part.type.body;
          final words = part.text(
            compact ? type.s : type.m,
            part.ink(enabled ? c.body : c.disabled),
          );
          final line =
              MediaQuery.textScalerOf(context).scale(words.fontSize!) *
              words.height!;
          // A finger finds one line as well.
          final finger = RawTapTargets.of(context).sizeOn().height;
          final under = (finger - line).clamp(0.0, 20.0);
          // What a finger needs round the buttons lies in the field's own room.
          final round = ((finger - part.height) / 2).clamp(0.0, 8.0);
          return MouseRegion(
            onEnter: (_) => setState(() => _isHovered = true),
            onExit: (_) => setState(() => _isHovered = false),
            cursor: enabled ? SystemMouseCursors.text : MouseCursor.defer,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: enabled ? _focus.requestFocus : null,
              child: SpectrumPromptGlow(
                isBusy: widget.isGenerating,
                hasRing: !compact,
                radius: part.corners.panel * (compact ? 1 : 1.5),
                outline: _focus.hasFocus && MediaQuery.highContrastOf(context)
                    ? c.body
                    : null,
                light: SpectrumPromptLight.of(
                  isDark: c.isDark,
                  isBusy: widget.isGenerating,
                  isFocused: _focus.hasFocus,
                  isHovered: _isHovered && enabled,
                ),
                child: Padding(
                  padding: EdgeInsets.only(top: 14, bottom: 16 - round),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.attachments case final more?)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: more,
                        ),
                      Padding(
                        padding: EdgeInsetsDirectional.only(
                          start: compact ? 18 : 21,
                          end: 16,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (widget.leading case final mark?) ...[
                              SizedBox(
                                height: line,
                                child: Center(
                                  widthFactor: 1,
                                  child: IconTheme.merge(
                                    data: IconThemeData(
                                      color: _over(c, written ? 1 : 0.64),
                                      size: 21,
                                    ),
                                    child: mark,
                                  ),
                                ),
                              ),
                              SizedBox(width: compact ? 8 : 12),
                            ],
                            Expanded(
                              child: _entry(part, words, enabled, under),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: (compact ? 31 : 30) - under - round),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16 - round),
                        child: _foot(part, enabled, round),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _entry(
    SpectrumPart part,
    TextStyle words,
    bool enabled,
    double under,
  ) => Focus(
    onKeyEvent: _key,
    canRequestFocus: false,
    skipTraversal: true,
    // A stop of its own: words beside the field don't run into its name.
    child: Semantics(
      container: true,
      label: widget.semanticLabel,
      child: RawTextField(
        controller: _text,
        focusNode: _focus,
        enabled: enabled,
        autofocus: widget.autofocus,
        hintText: widget.semanticLabel == null ? widget.hintText : null,
        minLines: 1,
        maxLines: widget.maxLines,
        textInputAction: TextInputAction.newline,
        textCapitalization: TextCapitalization.sentences,
        style: words,
        cursorColor: part.ink(part.colors.body),
        cursorWidth: 1,
        builder: (context, details) => Padding(
          padding: EdgeInsets.only(bottom: under),
          child: spectrumEntry(
            details,
            part,
            words,
            hintText: widget.hintText,
            hintColor: MediaQuery.highContrastOf(context) || !enabled
                ? null
                : _over(part.colors, _focus.hasFocus ? 0.8 : 0.56),
            oneLine: true,
          ),
        ),
      ),
    ),
  );

  Widget _foot(SpectrumPart part, bool enabled, double round) {
    final stops = widget.isGenerating && _isEmpty && widget.onStop != null;
    // Its buttons let the light through.
    final own = part.colors.isDark
        ? SpectrumStaticColor.white
        : SpectrumStaticColor.black;
    Widget tool(Widget button) => SpectrumToolSpot(
      size: part.size,
      staticColor: own,
      quiet: true,
      child: button,
    );
    return Row(
      children: [
        // Large text goes on under itself.
        Expanded(
          child: RawWrap(
            spacing: 4,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [for (final button in widget.actions) tool(button)],
          ),
        ),
        for (final button in widget.trailing) ...[
          tool(button),
          SizedBox(width: 8 - round),
        ],
        SpectrumButton.icon(
          size: part.size,
          staticColor: own,
          // On the light it is filled in every theme.
          fillStyle: SpectrumFillStyle.fill,
          semanticLabel: stops ? widget.stopLabel! : widget.sendLabel,
          onPressed: stops
              ? widget.onStop
              : enabled && !_isEmpty
              ? _send
              : null,
          icon: SpectrumIcon(
            stops ? SpectrumIcons.stopProcessing : SpectrumIcons.arrowUpSend,
          ),
        ),
      ],
    );
  }
}

// Black on light, white on dark, let through as the light under it.
Color _over(SpectrumColors c, double share) =>
    (c.isDark ? const Color(0xFFFFFFFF) : const Color(0xFF000000)).withValues(
      alpha: share,
    );
