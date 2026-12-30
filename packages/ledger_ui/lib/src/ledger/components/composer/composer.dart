import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../chrome_metrics.dart';
import '../../parts/corners.dart';
import '../../parts/face.dart';
import '../../parts/text_input.dart';
import '../../theme.dart';
import '../chip/chip.dart';
import '../icon-button/icon_button.dart';
import '../pressable/pressable.dart';
import '../../localizations.dart';
import '../../parts/end_glyph.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// The form of a [LedgerComposer].
enum LedgerComposerKind {
  /// One line that grows to five, for a chat between people.
  messages,

  /// A larger box with a [LedgerComposer.toolbar], for a question to an
  /// assistant.
  assistant,
}

/// A field to write a message, with buttons to attach a file, to send and to
/// stop.
///
/// Put it into [LedgerScreen.footer]. [LedgerComposerKind.assistant] is the
/// larger form for questions to an assistant.
///
/// ```dart
/// LedgerComposer(controller: reply, hintText: 'Write a reply', onAttachPressed: pick, onSubmitted: () => send(reply.text))
/// ```
class LedgerComposer extends StatefulWidget {
  /// A composer that sends with [onSubmitted].
  const LedgerComposer({
    this.controller,
    this.hintText,
    this.suggestion,
    this.kind = LedgerComposerKind.messages,
    this.onSubmitted,
    this.sendOnEnter = true,
    this.onStopPressed,
    this.onAttachPressed,
    this.onVoicePressed,
    this.sending = false,
    this.toolbar = const [],
    this.sendLabel,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The text controller; null creates one.
  final TextEditingController? controller;

  /// Shown while it is empty; null takes [LedgerLocalizations.composerHint].
  final String? hintText;

  /// How the text could go on, written whole from its first letter; null for
  /// none.
  ///
  /// It is shown in grey after the text. Tab takes it, Alt (Ctrl on Windows)
  /// with the arrow key takes one word, and Escape hides it.
  final String? suggestion;

  /// Its form.
  final LedgerComposerKind kind;

  /// Called by the send button; null disables it.
  final VoidCallback? onSubmitted;

  /// Whether Enter on a computer's keyboard sends the message; Shift and Enter
  /// then starts a new line.
  ///
  /// If false, Enter starts a new line. Cmd or Ctrl with Enter always sends.
  final bool sendOnEnter;

  /// Called by the stop button, which is there while [sending] is true.
  final VoidCallback? onStopPressed;

  /// Called by the attach button; null shows none.
  final VoidCallback? onAttachPressed;

  /// Called by the voice message button, which is there while the field is
  /// empty; null shows none.
  final VoidCallback? onVoicePressed;

  /// Whether a message is being sent or an answer is coming: a stop button
  /// takes the place of the send button.
  final bool sending;

  /// What is below the text with [LedgerComposerKind.assistant], such as chips.
  final List<Widget> toolbar;

  /// The name of the send button; null takes [LedgerLocalizations.send].
  final String? sendLabel;

  /// The name for a screen reader; null reads the hint.
  final String? semanticLabel;

  /// {@macro ledger.focusNode}
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// Its style, over [LedgerComponentThemes.textField].
  ///
  /// Also uses `tapTargetSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
      ..add(EnumProperty<LedgerComposerKind>('kind', kind))
      ..add(ObjectFlagProperty<VoidCallback>.has('onSubmitted', onSubmitted))
      ..add(
        FlagProperty(
          'sendOnEnter',
          value: sendOnEnter,
          ifFalse: 'sendOnEnter: false',
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback>.has('onStopPressed', onStopPressed),
      )
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onAttachPressed',
          onAttachPressed,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback>.has('onVoicePressed', onVoicePressed),
      )
      ..add(FlagProperty('sending', value: sending, ifTrue: 'sending'))
      ..add(StringProperty('sendLabel', sendLabel, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  State<LedgerComposer> createState() => _LedgerComposerState();
}

class _LedgerComposerState extends State<LedgerComposer> {
  TextEditingController? _own;

  // Whether the text has the focus, not one of the actions beside it.
  bool _focused = false;

  void _onFocus(bool focused) {
    if (mounted && focused != _focused) setState(() => _focused = focused);
  }

  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void didUpdateWidget(LedgerComposer old) {
    super.didUpdateWidget(old);
    // Flutter's TextField's swap: the words carry over when the caller
    // takes its controller back, and the input's own goes when one comes.
    if (widget.controller == null && old.controller != null) {
      _own = TextEditingController.fromValue(old.controller!.value);
    } else if (widget.controller != null && old.controller == null) {
      _own?.dispose();
      _own = null;
    }
  }

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf(
      [widget.style, t.components.textField],
      {if (_focused) WidgetState.focused},
    );
    final direction = Directionality.of(context);
    final assistant = widget.kind == LedgerComposerKind.assistant;
    // The message box's own round: one line's, kept as the box grows.
    final round = ledgerOwnRadius(
      t,
      so,
      RawCorner.full,
      BorderRadius.circular(
        math.min(
          ledgerStep(t, RawCorner.full).topLeft.x,
          LedgerChromeMetrics.searchHeight / 2,
        ),
      ),
    );
    final slip = ledgerRadius(t, so, RawCorner.medium);
    // Corners the style gives reach the rings inside, each the corner less
    // its inset (rule 8); else the rings stay round.
    BorderRadius? within(BorderRadiusGeometry outer, double inset) =>
        ledgerGivesCorners(so)
        ? ledgerNested(outer, inset, direction).resolve(direction)
        : null;
    return RawWholeInView(
      child: Semantics(
        container: true,
        label:
            widget.semanticLabel ??
            (widget.hintText ?? LedgerLocalizations.of(context).composerHint),
        child: ValueListenableBuilder<TextEditingValue>(
          valueListenable: _controller,
          builder: (context, value, _) {
            // The room each ring's target takes round its 36 (4 for a finger, none
            // for a pointer), taken from the 5 round the rings.
            final room = math.min(
              _padEnd - 1,
              math.max(
                0.0,
                (RawTapTargets.of(context).sizeOn().height -
                        LedgerChromeMetrics.ringButton) /
                    2,
              ),
            );
            final words = value.text.trim().isNotEmpty;
            // A height the style pins (an app's 40 control) holds one line:
            // the line's room and the acts fitted in it, centred. The box
            // grows with the words otherwise.
            final box = so.sized(
              const BoxConstraints(minHeight: LedgerChromeMetrics.searchHeight),
            );
            final pad =
                so.padding(direction) ??
                EdgeInsetsDirectional.only(
                  start: widget.onAttachPressed == null
                      ? _pad
                      : _padAttach - room,
                  end: _padEnd - room,
                  top: _padEnd - room,
                  bottom: _padEnd - room,
                ).resolve(direction);
            final inner = assistant || !box.maxHeight.isFinite
                ? null
                : math.max(0.0, box.maxHeight - pad.vertical);
            final type = so.textStyleIn(
              t.body,
              so.foregroundColor ?? t.textPrimary,
            );
            final line =
                MediaQuery.textScalerOf(context).scale(type.fontSize ?? 16) *
                (type.height ?? 1.2);
            final lift = inner == null
                ? _lift + room
                : clampDouble((inner - line) / 2, 0, _lift + room);
            final act = inner == null
                ? null
                : math.min(
                    inner,
                    t.density.height(
                      LedgerChromeMetrics.ringButton,
                      least: LedgerChromeMetrics.minimumControlHeight,
                    ),
                  );
            // A box pinned to one line's height has no line to start.
            final oneLine = inner != null;
            void sendWords() {
              if (words && !widget.sending) widget.onSubmitted?.call();
            }

            final input = LedgerTextInput(
              controller: _controller,
              hintText:
                  (widget.hintText ??
                  LedgerLocalizations.of(context).composerHint),
              suggestion: widget.suggestion,
              style: type,
              hintStyle: so.textStyleIn(t.body, t.textTertiary),
              focusNode: widget.focusNode,
              autofocus: widget.autofocus,
              maxLines: assistant
                  ? _assistantLines
                  : oneLine
                  ? 1
                  : _messageLines,
              textInputAction: oneLine
                  ? TextInputAction.send
                  : TextInputAction.newline,
              keyboardType: TextInputType.multiline,
              // A phone's send key sends and the field keeps the focus for the next
              // message: in onEditingComplete,
              // never onSubmitted, whose submit restarts the text input of a
              // field that keeps the focus (a browser's then takes no typing).
              onEditingComplete: oneLine ? sendWords : null,
            );
            final field = RawEnterToSend(
              controller: _controller,
              onSend: sendWords,
              sendOnEnter: oneLine || widget.sendOnEnter,
              child: Focus(
                canRequestFocus: false,
                skipTraversal: true,
                includeSemantics: false,
                onFocusChange: _onFocus,
                child: input,
              ),
            );
            final ring = within(round, _padEnd);
            final end = _End(
              sending: widget.sending,
              words: words,
              sendLabel:
                  (widget.sendLabel ?? LedgerLocalizations.of(context).send),
              onSend: widget.onSubmitted,
              onStop: widget.onStopPressed,
              onVoice: widget.onVoicePressed,
              side: act,
              corners: ring,
              glyph: so.iconSize,
              target: so.tapTargetSize,
            );
            if (assistant) {
              final toolRing = within(slip, _slipFoot);
              return _paper(
                so,
                ledgerStep(t, RawCorner.medium),
                Padding(
                  padding:
                      so.padding(direction) ??
                      const EdgeInsetsDirectional.fromSTEB(
                        _slipPad,
                        _slipPad,
                        _slipFoot,
                        _slipFoot,
                      ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ConstrainedBox(
                        constraints: so.sized(
                          const BoxConstraints(minHeight: _slipMin),
                        ),
                        child: field,
                      ),
                      const SizedBox(height: _slipGap),
                      // The toolbar's rings stand at its chips' height, so
                      // the row shows one top and one bottom at every density.
                      Row(
                        spacing: _toolGap,
                        children: [
                          if (widget.onAttachPressed != null)
                            _attach(
                              side: LedgerChip.heightOf(t),
                              corners: toolRing,
                              glyph: so.iconSize,
                              target: so.tapTargetSize,
                            ),
                          Expanded(
                            child: Wrap(
                              spacing: _toolGap,
                              runSpacing: _toolGap,
                              children: widget.toolbar,
                            ),
                          ),
                          _End(
                            sending: widget.sending,
                            words: words,
                            sendLabel:
                                (widget.sendLabel ??
                                LedgerLocalizations.of(context).send),
                            onSend: widget.onSubmitted,
                            onStop: widget.onStopPressed,
                            onVoice: widget.onVoicePressed,
                            side: LedgerChip.heightOf(t),
                            corners: toolRing,
                            glyph: so.iconSize,
                            target: so.tapTargetSize,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }
            // Growing, the acts keep to the last line: on one line's middle, as the
            // box is one line tall at first.
            Widget onLastLine(Widget act) => inner != null
                ? act
                : ConstrainedBox(
                    constraints: BoxConstraints(minHeight: line + 2 * lift),
                    child: Align(widthFactor: 1, heightFactor: 1, child: act),
                  );
            return _paper(
              so,
              // The round of one line, kept as the box grows: its discs stay
              // concentric with the corners.
              round,
              ConstrainedBox(
                constraints: box,
                child: Padding(
                  padding: pad,
                  child: Row(
                    crossAxisAlignment: inner == null
                        ? CrossAxisAlignment.end
                        : CrossAxisAlignment.center,
                    spacing: _gap - room,
                    children: [
                      if (widget.onAttachPressed != null)
                        onLastLine(
                          _attach(
                            side: act,
                            corners: ring,
                            glyph: so.iconSize,
                            target: so.tapTargetSize,
                          ),
                        ),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: lift),
                          child: field,
                        ),
                      ),
                      onLastLine(end),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// The background and the border of the composer.
  Widget _paper(LedgerStyleOf so, BorderRadiusGeometry corners, Widget child) {
    final t = context.ledgerTheme;
    return LedgerEase(
      value: _focused ? 1 : 0,
      duration: LedgerTheme.of(context).motion.baseDuration,
      builder: (context, drawn, child) => DecoratedBox(
        decoration: so.paper(
          BoxDecoration(
            color: t.surface,
            borderRadius: corners,
            border: Border.all(
              color: Color.lerp(t.border, t.headRule, drawn)!,
              width: 1 + drawn,
            ),
          ),
        ),
        child: child,
      ),
      child: child,
    );
  }

  /// The attach button.
  Widget _attach({
    double? side,
    BorderRadius? corners,
    double? glyph,
    Size? target,
  }) => side == null
      ? LedgerIconButton.outlined(
          const Icon(LucideIcons.paperclip),
          semanticLabel: LedgerLocalizations.of(context).attach,
          size: LedgerIconButtonSize.small,
          onPressed: widget.onAttachPressed,
          style: _ringStyle(corners, glyph),
        )
      : _Disc(
          icon: const Icon(LucideIcons.paperclip),
          label: LedgerLocalizations.of(context).attach,
          ringed: true,
          side: side,
          corners: corners,
          glyph: glyph,
          target: target,
          onTap: widget.onAttachPressed,
        );

  // The message round is the search
  // field's 46, its acts the 36 rings and discs of the top bar, 5 round them.
  static const int _messageLines = 5;
  static const int _assistantLines = 6;
  static const double _pad = 16;
  static const double _round = 46;
  static const double _act = 36;
  // Each act centred in the round's height.
  static const double _padAttach = (_round - _act) / 2;
  static const double _padEnd = (_round - _act) / 2;
  static const double _gap = 8;
  static const double _lift = 10;
  static const double _slipPad = 16;
  static const double _slipFoot = 10;
  static const double _slipMin = 48;
  static const double _slipGap = 8;
  static const double _toolGap = 6;
}

/// The button at the end: send, voice message or stop.
class _End extends StatelessWidget {
  const _End({
    required this.sending,
    required this.words,
    required this.sendLabel,
    required this.onSend,
    required this.onStop,
    required this.onVoice,
    this.side,
    this.corners,
    this.glyph,
    this.target,
  });

  final bool sending;
  final bool words;
  final String sendLabel;
  final VoidCallback? onSend;
  final VoidCallback? onStop;
  final VoidCallback? onVoice;

  /// The size of the button; null takes that of a small icon button.
  final double? side;

  /// The corners of the button; null makes it round.
  final BorderRadius? corners;

  /// The size of the icon; null takes the button's own.
  final double? glyph;

  /// The size of the area that can be pressed; null takes the platform's.
  final Size? target;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    if (sending && onStop != null) {
      return _Disc(
        icon: const Icon(LucideIcons.square),
        label: LedgerLocalizations.of(context).stop,
        fill: t.textPrimary,
        ink: t.surface,
        side: side,
        corners: corners,
        glyph: glyph,
        target: target,
        onTap: onStop,
      );
    }
    if (!words && onVoice != null) {
      return side == null
          ? LedgerIconButton.outlined(
              const Icon(LucideIcons.mic),
              semanticLabel: LedgerLocalizations.of(context).voiceMessage,
              size: LedgerIconButtonSize.small,
              onPressed: onVoice,
              style: _ringStyle(corners, glyph),
            )
          : _Disc(
              icon: const Icon(LucideIcons.mic),
              label: LedgerLocalizations.of(context).voiceMessage,
              ringed: true,
              side: side,
              corners: corners,
              glyph: glyph,
              target: target,
              onTap: onVoice,
            );
    }
    // With nothing to send it is written in pencil, as any act out of
    // reach: no fill, the light rule round it, its arrow in the third ink.
    final live = words && onSend != null;
    return _Disc(
      icon: const Icon(LucideIcons.arrowUp),
      label: sendLabel,
      fill: live ? t.accent : null,
      ink: live ? t.onAccent : t.textTertiary,
      ringed: !live,
      side: side,
      corners: corners,
      glyph: glyph,
      target: target,
      onTap: words ? onSend : null,
    );
  }
}

/// A round button of the composer.
class _Disc extends StatelessWidget {
  const _Disc({
    required this.icon,
    required this.label,
    required this.onTap,
    this.fill,
    this.ink,
    this.ringed = false,
    this.side,
    this.corners,
    this.glyph,
    this.target,
  });

  final Widget icon;
  final String label;
  final Color? fill;
  final Color? ink;
  final bool ringed;
  final double? side;
  final BorderRadius? corners;
  final double? glyph;
  final Size? target;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final across =
        side ??
        t.density.height(
          LedgerChromeMetrics.ringButton,
          least: LedgerChromeMetrics.minimumControlHeight,
        );
    return RawTapTargetPadding(
      minSize: target,
      child: LedgerPressable(
        onTap: onTap,
        semanticLabel: label,
        borderRadius: corners ?? BorderRadius.circular(across / 2),
        child: Container(
          width: across,
          height: across,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fill,
            shape: corners == null ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: corners,
            border: ringed ? Border.all(color: t.border) : null,
          ),
          child: ledgerIcon(
            context,
            icon,
            size: glyph ?? LedgerChromeMetrics.ringGlyph,
            // A ringed way that cannot act is in pencil.
            color: onTap == null && ringed
                ? t.textTertiary
                : ink ?? t.textPrimary,
          ),
        ),
      ),
    );
  }
}

// The small icon button's style inside the composer: [corners] concentric with
// the composer's, [glyph] its glyph's size; null where neither is given.
LedgerStyle? _ringStyle(BorderRadius? corners, double? glyph) =>
    corners == null && glyph == null
    ? null
    : LedgerStyle(
        borderRadius: corners == null ? null : WidgetStatePropertyAll(corners),
        iconSize: glyph == null ? null : WidgetStatePropertyAll(glyph),
      );
