import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'input.dart';
import 'spin.dart';

/// A field to write a message, such as to an AI agent, with a button that sends
/// it.
///
/// Enter sends it too, and Shift+Enter starts a new line. On an on-screen
/// keyboard Enter starts a new line.
///
/// ```dart
/// AntSender(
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
class AntSender extends StatefulWidget {
  /// A field that calls [onSubmitted] with its text.
  const AntSender({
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
    this.maxLines = 8,
    this.suggestion,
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

  /// Whether an answer is being written. While the field is empty, the button
  /// then stops it with [onStop].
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

  /// What is before the text, such as a button.
  final Widget? leading;

  /// Something above the text that is sent with it, such as files. The field
  /// can then be sent without text.
  final Widget? attachments;

  /// The buttons below the text.
  final List<Widget> actions;

  /// The largest number of lines; a longer text scrolls.
  final int maxLines;

  /// A suggested text. What it has beyond the typed text is shown in grey after
  /// the cursor, and Tab or the small button accepts it.
  final String? suggestion;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader; [hintText] when null.
  final String? semanticLabel;

  /// Its style, over [AntThemeData.senderStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize`, `minimumSize` and `mouseCursor`.
  final AntStyle? style;

  @override
  State<AntSender> createState() => _AntSenderState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(
        FlagProperty('isGenerating', value: isGenerating, ifTrue: 'generating'),
      )
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _AntSenderState extends State<AntSender> {
  TextEditingController? _ownText;
  FocusNode? _ownFocus;

  TextEditingController get _text =>
      widget.controller ?? (_ownText ??= TextEditingController());
  FocusNode get _focus =>
      widget.focusNode ?? (_ownFocus ??= FocusNode(debugLabel: 'AntSender'));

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

  @override
  Widget build(BuildContext context) {
    final layers = [widget.style, AntTheme.of(context).senderStyle];
    final enabled = widget.onSubmitted != null;
    return ListenableBuilder(
      listenable: Listenable.merge([_text, _focus]),
      builder: (context, _) {
        final part = AntPart(context, layers, {
          if (!enabled) WidgetState.disabled,
          if (_focus.hasFocus) WidgetState.focused,
        });
        final c = part.colors;
        final m = part.metrics;
        final words = part.text(part.type.base, part.ink(part.inkOwn));
        final more = widget.attachments, mark = widget.leading;
        final hasFoot = widget.actions.isNotEmpty;
        return MouseRegion(
          cursor: enabled ? SystemMouseCursors.text : MouseCursor.defer,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: enabled ? _focus.requestFocus : null,
            child: part.surface(
              AntFace(
                fill: enabled
                    ? c.container
                    : Color.alphaBlend(c.fillTertiary, c.container),
                line: !enabled
                    ? null
                    : _focus.hasFocus && MediaQuery.highContrastOf(context)
                    ? c.primary.base
                    : c.text.withValues(alpha: 0.1),
                radius: part.corners.base * 2,
                shadows: AntElevation.low.shadows(isDark: c.isDark),
                // The cursor says where the keyboard is.
                focus: false,
              ),
              ring: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (more != null) ...[
                    Padding(padding: EdgeInsets.all(m.sm), child: more),
                    AntHairline(color: c.text.withValues(alpha: 0.1)),
                  ],
                  Padding(
                    // The line round it takes its own room.
                    padding: part.padding(EdgeInsets.all(m.sm + 1)),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: m.sm,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          spacing: m.xs,
                          children: [
                            ?mark,
                            Expanded(child: _entry(part, words, enabled)),
                            if (!hasFoot) _button(enabled),
                          ],
                        ),
                        if (hasFoot)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            spacing: m.xs,
                            children: [
                              // Large text goes on under itself.
                              Expanded(
                                child: Wrap(
                                  spacing: m.xs,
                                  runSpacing: m.xs,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: widget.actions,
                                ),
                              ),
                              _button(enabled),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _entry(AntPart part, TextStyle words, bool enabled) {
    final line =
        MediaQuery.textScalerOf(context).scale(words.fontSize!) * words.height!;
    // One line stands in the middle of the button beside it.
    final beside = math.max(
      0.0,
      (math.max(part.height, RawTapTargets.of(context).sizeOn().height) -
              line) /
          2,
    );
    return RawEnterToSend(
      controller: _text,
      onSend: _send,
      child: Semantics(
        // One node with the field: not a part of what stands over it.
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
          suggestion: widget.suggestion,
          suggestionStyle: TextStyle(color: part.colors.textTertiary),
          suggestionButtonBuilder: (context, take) => AntTakeButton(take: take),
          textInputAction: TextInputAction.newline,
          textCapitalization: TextCapitalization.sentences,
          style: words,
          cursorColor: part.colors.primary.base,
          cursorWidth: part.isMobile ? 2 : 1,
          builder: (context, details) => Padding(
            padding: EdgeInsets.symmetric(vertical: beside),
            child: antEntry(
              details,
              part,
              words,
              hintText: widget.hintText,
              oneLine: true,
            ),
          ),
        ),
      ),
    );
  }

  Widget _button(bool enabled) {
    final stops = widget.isGenerating && _isEmpty && widget.onStop != null;
    if (stops) {
      return AntButton.icon(
        type: AntButtonType.text,
        shape: AntButtonShape.circle,
        semanticLabel: widget.stopLabel!,
        onPressed: widget.onStop,
        icon: const _Stop(),
      );
    }
    return AntButton.icon(
      type: AntButtonType.primary,
      shape: AntButtonShape.circle,
      semanticLabel: widget.sendLabel,
      onPressed: enabled && !_isEmpty ? _send : null,
      // Pale blue while there is nothing to send.
      style: AntStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? AntTheme.of(context).colors.primary.base.withValues(
                  // On a phone the whole button is pale.
                  alpha: AntTheme.of(context).isMobile ? null : 0.45,
                )
              : null,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? const Color(0xFFFFFFFF)
              : null,
        ),
        sideColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? const Color(0x00000000)
              : null,
        ),
      ),
      icon: const AntIcon(AntIcons.arrowUpOutlined),
    );
  }
}

// A square to stop at in a ring that a line runs round.
class _Stop extends StatelessWidget {
  const _Stop();

  @override
  Widget build(BuildContext context) {
    final ink = AntTheme.of(context).colors.primary.base;
    return AntTurning(
      duration: const Duration(seconds: 1),
      builder: (context, turn) => CustomPaint(
        size: const Size.square(32),
        painter: _StopPainter(ink, turn),
      ),
    );
  }
}

class _StopPainter extends CustomPainter {
  const _StopPainter(this.ink, this.turn);

  final Color ink;
  final double turn;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.1;
    final ring = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: s * 0.45,
    );
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: size.center(Offset.zero),
            width: s * 0.25,
            height: s * 0.25,
          ),
          Radius.circular(s * 0.024),
        ),
        Paint()..color = ink,
      )
      ..drawOval(ring, pen..color = ink.withValues(alpha: 0.45))
      ..drawArc(ring, turn * 2 * math.pi, 4 / 3, false, pen..color = ink);
  }

  @override
  bool shouldRepaint(_StopPainter old) => old.ink != ink || old.turn != turn;
}
