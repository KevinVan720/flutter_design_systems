import '../helpers/slots.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../glyphs.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/field.dart';
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../helpers/text_entry.dart';
import '../localizations.dart';
import '../shapes.dart';
import '../internal/material_text.dart';
import '../theme.dart';
import 'button.dart';
import 'icon_button.dart';
import 'pressable.dart';
import 'screen.dart';

/// What a [MinimalComposer] is for.
enum MinimalComposerVariant {
  /// A chat: one line, with the buttons beside it.
  messages,

  /// An assistant or a comment: a taller field, with the buttons in a row
  /// below.
  assistant,
}

/// A field to write a message, with a send button. It gets taller with the
/// text, and is empty again after sending.
///
/// While [busy] the send button is a stop button.
///
/// ```dart
/// MinimalComposer(controller: draft, onSend: send)
/// ```
class MinimalComposer extends StatefulWidget {
  /// A field for a message.
  const MinimalComposer({
    super.key,
    this.controller,
    this.hintText,
    this.onSend,
    this.sendOnEnter = true,
    this.onAttach,
    this.onVoice,
    this.onDictate,
    this.onStop,
    this.onModel,
    this.onRemoveAttachment,
    this.attachment,
    this.model,
    this.busy = false,
    this.enabled = true,
    this.autofocus = false,
    this.variant = MinimalComposerVariant.messages,
    this.action,
    this.onChanged,
    this.focusNode,
    this.suggestion,
    this.style,
  });

  /// The text controller; null creates one.
  final TextEditingController? controller;

  /// Shown while it is empty; [MinimalLocalizations.composerHint] when null.
  final String? hintText;

  /// The whole text as it could go on, as [MinimalTextField.suggestion].
  final String? suggestion;

  /// The name of a file that goes with the message, shown above the text.
  final String? attachment;

  /// The label of a button below the text, such as the name of a model. It
  /// needs [onModel] and [MinimalComposerVariant.assistant].
  final String? model;

  /// Called with the text when it is sent; null disables the send button. With
  /// an [attachment] the text can be empty.
  final ValueChanged<String>? onSend;

  /// Whether Enter on a computer's keyboard sends the message, and Shift+Enter
  /// starts a new line. Cmd+Enter and Ctrl+Enter always send it, and Enter on a
  /// phone's keyboard never does.
  final bool sendOnEnter;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called by a button to add a file; null leaves the button out.
  final VoidCallback? onAttach;

  /// Called by a microphone button, which stands in place of the send button
  /// while there is no text; null leaves it out.
  final VoidCallback? onVoice;

  /// Called by a button for dictation; null leaves the button out. Only with
  /// [MinimalComposerVariant.assistant].
  final VoidCallback? onDictate;

  /// Called by the stop button while [busy]; null disables it.
  final VoidCallback? onStop;

  /// Called by the button labelled [model]; null leaves the button out.
  final VoidCallback? onModel;

  /// Called by the button that removes the [attachment]; null disables it.
  final VoidCallback? onRemoveAttachment;

  /// Whether an answer is being written: the send button is then a stop button.
  final bool busy;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether it is for a chat or for an assistant.
  final MinimalComposerVariant variant;

  /// Its style, over [MinimalComponentThemes.composer]. `foregroundColor` and
  /// `textStyle` are for the text, `iconColor` and `iconSize` for the
  /// microphone button. The send button uses
  /// [MinimalComponentThemes.composerAction].
  ///
  /// Doesn't use `padding`, `overlayColor` and `tapTargetSize`. Also uses
  /// `iconColor`.
  final MinimalStyle? style;

  /// Your own button in place of the send button, usually a
  /// [MinimalComposerAction].
  final Widget? action;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  @override
  State<MinimalComposer> createState() => _MinimalComposerState();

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
      ..add(StringProperty('attachment', attachment, defaultValue: null))
      ..add(StringProperty('model', model, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<String>>.has('onSend', onSend))
      ..add(
        FlagProperty(
          'sendOnEnter',
          value: sendOnEnter,
          ifFalse: 'sendOnEnter: false',
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onAttach', onAttach))
      ..add(ObjectFlagProperty<VoidCallback>.has('onVoice', onVoice))
      ..add(ObjectFlagProperty<VoidCallback>.has('onDictate', onDictate))
      ..add(ObjectFlagProperty<VoidCallback>.has('onStop', onStop))
      ..add(ObjectFlagProperty<VoidCallback>.has('onModel', onModel))
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onRemoveAttachment',
          onRemoveAttachment,
        ),
      )
      ..add(FlagProperty('busy', value: busy, ifTrue: 'busy'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        EnumProperty<MinimalComposerVariant>(
          'variant',
          variant,
          defaultValue: MinimalComposerVariant.messages,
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
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

class _MinimalComposerState extends State<MinimalComposer> {
  late TextEditingController _controller =
      widget.controller ?? TextEditingController();
  bool _focused = false;

  /// The focus node of the text field.
  FocusNode? _ownedDraft;
  FocusNode get _draft =>
      widget.focusNode ??
      (_ownedDraft ??= FocusNode(debugLabel: 'MinimalComposer draft'));

  @override
  void initState() {
    super.initState();
    _draft.addListener(_rebuild);
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant MinimalComposer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownedDraft)?.removeListener(_rebuild);
      _draft.addListener(_rebuild);
    }
    if (oldWidget.controller == widget.controller) return;
    final value = _controller.value;
    if (oldWidget.controller == null) _controller.dispose();
    _controller = widget.controller ?? TextEditingController.fromValue(value);
  }

  @override
  void dispose() {
    _draft.removeListener(_rebuild);
    _ownedDraft?.dispose();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  bool get _live => widget.enabled && !widget.busy;

  /// Does nothing: a disabled composer is dimmed as a whole, so its buttons
  /// don't dim as well.
  static void _inert() {}

  /// [onPressed], or [_inert] in a disabled composer.
  VoidCallback? _wire(VoidCallback? onPressed) =>
      widget.enabled || onPressed == null ? onPressed : _inert;

  /// [control], hidden from a screen reader in a disabled composer.
  Widget _quiet(Widget control) =>
      widget.enabled ? control : ExcludeSemantics(child: control);

  void _send() {
    final value = _controller.value;
    final onSend = widget.onSend;
    if (onSend == null ||
        !_live ||
        (value.composing.isValid && !value.composing.isCollapsed)) {
      return;
    }
    final text = value.text.trim();
    if (text.isEmpty && widget.attachment == null) return;
    _controller.clear();
    onSend(text);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final assistant = widget.variant == MinimalComposerVariant.assistant;
    final enabled = widget.enabled;
    final so = RawStyleOf([
      widget.style,
      t.components.composer,
    ], minimalStates(enabled: enabled, focused: _focused && enabled));
    final frame = so.outlineOr(
      t,
      assistant ? RawCorner.medium : RawCorner.small,
      assistant ? t.shapes.medium : t.shapes.small,
    );

    // One node whose reach is its outline, outermost: a tap past the line
    // lands on the line.
    final field = MinimalFieldTarget(
      child: RawEnterToSend(
        controller: _controller,
        onSend: _send,
        sendOnEnter: widget.sendOnEnter,
        child: MinimalBareTextField(
          controller: _controller,
          focusNode: _draft,
          onChanged: widget.onChanged,
          suggestion: widget.suggestion,
          enabled: enabled,
          autofocus: widget.autofocus,
          minLines: assistant ? 3 : 1,
          maxLines: assistant ? 10 : 6,
          style: so.text(t.body, so.foregroundColor ?? t.foreground),
          textCapitalization: TextCapitalization.sentences,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          hint:
              widget.hintText ??
              MinimalLocalizations.of(context)
                  .composerHint(assistant: assistant),
          hintStyle: so.text(t.body, t.mutedForeground),
          // A chat's box starts one line tall, so its hint is one line, cut
          // with an ellipsis: a wrapped hint would hold the box at two.
          hintMaxLines: assistant ? null : 1,
        ),
      ),
    );

    // One line's band inside the rims: the large control's height at rest,
    // more when larger text needs it. Every child of the messages row takes
    // it as its height, so at one line their centres are one centre; the
    // air above the text puts a first line of several where the one was.
    final rim = t.hairline;
    final line = minimalLineHeight(context, t.body);
    final band = math.max(
      t.density.height(MinimalChromeMetrics.controlLg) - 2 * rim,
      line + 2 * MinimalSpacing.s4,
    );
    final air = minimalLinePadding(
      height: band + 2 * rim,
      borderWidth: rim,
      line: line,
    );
    Widget seat(Widget control) => SizedBox(
      height: band,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: MinimalSpacing.s4 - rim),
        child: Center(child: control),
      ),
    );

    final attach = widget.onAttach == null
        ? null
        : _quiet(
            MinimalIconButton(
              const Icon(LucideIcons.paperclip),
              semanticLabel: MinimalLocalizations.of(context).addAttachment,
              // The assistant's toolbar is a row of small controls; the
              // messages box seats standard ones.
              size: assistant
                  ? MinimalButtonSize.small
                  : MinimalButtonSize.medium,
              variant: MinimalIconButtonVariant.ghost,
              onPressed: _wire(widget.onAttach),
            ),
          );

    final attachment = widget.attachment;
    final chip = attachment == null
        ? null
        : Padding(
            padding: const EdgeInsets.fromLTRB(
              MinimalSpacing.s8,
              MinimalSpacing.s8,
              MinimalSpacing.s8,
              0,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: _AttachmentChip(
                name: attachment,
                onRemove: _wire(widget.onRemoveAttachment),
                quiet: !enabled,
              ),
            ),
          );

    final box = ValueListenableBuilder<TextEditingValue>(
      valueListenable: _controller,
      builder: (context, value, _) {
        final ready = value.text.trim().isNotEmpty || attachment != null;
        final send = _quiet(
          widget.action ??
              (widget.busy
                  ? MinimalComposerAction(
                      icon: const Icon(MinimalComposerAction.stop),
                      semanticLabel: MinimalLocalizations.of(context)
                          .stopResponse,
                      variant: widget.variant,
                      onPressed: _wire(widget.onStop),
                    )
                  : !ready && widget.onVoice != null
                  ? _Seat(
                      icon: const Icon(LucideIcons.mic),
                      label: MinimalLocalizations.of(context).voiceMessage,
                      onPressed: _wire(widget.onVoice),
                      glyph: so.iconColor,
                      glyphSize: so.iconSize,
                    )
                  : MinimalComposerAction(
                      variant: widget.variant,
                      onPressed: !enabled
                          ? (widget.onSend == null ? null : _inert)
                          : ready && _live && widget.onSend != null
                          ? _send
                          : null,
                    )),
        );

        if (!assistant) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ?chip,
              // Bottom-aligned so the seats stay by the last line as the
              // draft grows; at one line every child is the band's height,
              // so bottom and centre are one place. The row's air over a
              // seat (beside a grown draft's first lines) is the nearest
              // part's; under a chip the row stands at least the tap floor,
              // so the seats and the draft reach a finger's height without
              // running into the chip's own key.
              ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: chip == null
                      ? 0
                      : math.max(band, minimalTapTargetHeight(context)),
                ),
                child: MinimalTapReach(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (attach != null) seat(attach),
                      Expanded(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: band),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: MinimalSpacing.s8,
                                vertical: air,
                              ),
                              // By its line (ui_core keeps an entry that may
                              // wrap where it is laid out: it moves as lines
                              // come and go), on the seats' middle.
                              child: field,
                            ),
                          ),
                        ),
                      ),
                      seat(send),
                    ],
                  ),
                ),
              ),
            ],
          );
        }

        final onModel = widget.onModel;
        final model = widget.model;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?chip,
            // Several lines from the top: the first where the messages
            // box's one line stands.
            Padding(
              padding: EdgeInsets.fromLTRB(
                MinimalSpacing.s12,
                air,
                MinimalSpacing.s12,
                MinimalSpacing.s4,
              ),
              child: field,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                MinimalSpacing.s4,
                0,
                MinimalSpacing.s4,
                MinimalSpacing.s4,
              ),
              child: Row(
                children: [
                  ?attach,
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: onModel == null || model == null
                          ? const SizedBox.shrink()
                          : _quiet(
                              _ModelPill(
                                label: model,
                                onPressed: _wire(onModel),
                              ),
                            ),
                    ),
                  ),
                  if (widget.onDictate != null)
                    _quiet(
                      MinimalIconButton(
                        const Icon(LucideIcons.mic),
                        semanticLabel: MinimalLocalizations.of(context)
                            .dictateMessage,
                        size: MinimalButtonSize.small,
                        variant: MinimalIconButtonVariant.ghost,
                        onPressed: _wire(widget.onDictate),
                      ),
                    ),
                  const SizedBox.square(dimension: MinimalSpacing.s4),
                  send,
                ],
              ),
            ),
          ],
        );
      },
    );

    return DefaultTextStyle(
      style: minimalMaterialBody(context.minimalTheme),
      child: RawWholeInView(
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onFocusChange: (focused) => setState(() => _focused = focused),
          // Disabled, the box says so round all it holds.
          child: Semantics(
            enabled: enabled ? null : false,
            child: AnimatedOpacity(
              opacity: enabled ? 1 : t.disabledOpacity,
              duration: MinimalMotion.of(context).fast,
              // Disabled, the box is the one dimmed thing: nothing inside it
              // takes a tap or a focus, and its controls say nothing.
              child: IgnorePointer(
                ignoring: !enabled,
                child: ExcludeFocus(
                  excluding: !enabled,
                  // At a finger the box stands in a band as tall as the floor:
                  // a tap in it, or on the box's rim, lands just inside, where
                  // a seat or the draft takes it.
                  child: MinimalTapBand(
                    // The messages box's room is reckoned from its last line, so
                    // a grown box keeps it too: a seat's and the draft's targets
                    // reach as far under the last line as at one line.
                    childHeight: assistant ? null : band + 2 * rim,
                    // Past the rim and the toolbar's foot, onto a seat or the
                    // draft.
                    inset: MinimalSpacing.s8,
                    child: AnimatedContainer(
                      duration: MinimalMotion.of(context).fast,
                      constraints: so.boxConstraints(
                        BoxConstraints(minHeight: band + 2 * rim),
                      ),
                      decoration: minimalFrame(
                        frame,
                        fill: so.backgroundColor ?? t.card,
                        side: so.borderSide(
                          _focused && enabled ? t.ring : t.border,
                          t.hairline,
                        ),
                        shadows: so.lift(t, null),
                      ),
                      foregroundDecoration: minimalFocusEdge(
                        t,
                        shown: enabled && _draft.hasFocus,
                        shape: frame,
                      ),
                      child: box,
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

/// The send button of a [MinimalComposer], for a [MinimalComposer.action] of
/// your own.
///
/// ```dart
/// MinimalComposerAction(onPressed: send)
/// ```
class MinimalComposerAction extends StatelessWidget {
  /// A send button.
  const MinimalComposerAction({
    super.key,
    this.onPressed,
    this.icon = const Icon(LucideIcons.arrowUp),
    this.semanticLabel,
    this.variant = MinimalComposerVariant.messages,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// The icon.
  final Widget icon;

  /// The name for a screen reader; [MinimalLocalizations.sendMessage] when
  /// null.
  final String? semanticLabel;

  /// The variant of its composer, which gives its size.
  final MinimalComposerVariant variant;

  /// The icon of a stop button: pass `const Icon(MinimalComposerAction.stop)`
  /// as [icon].
  static const IconData stop = LucideIcons.square;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  /// Its style, over [MinimalComponentThemes.composerAction].
  ///
  /// Doesn't use `padding` and `textStyle`. Also uses `iconColor`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    // Send is the act to take in either register, so it wears the accent
    // in both; only its side follows the controls beside it.
    return _Seat(
      style: RawStyleOf([
        style,
        t.components.composerAction,
      ], minimalStates(enabled: onPressed != null)),
      focusNode: focusNode,
      autofocus: autofocus,
      icon: icon,
      label: semanticLabel ?? MinimalLocalizations.of(context).sendMessage,
      onPressed: onPressed,
      fill: t.primary,
      glyph: t.primaryForeground,
      small: variant == MinimalComposerVariant.assistant,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        EnumProperty<MinimalComposerVariant>(
          'variant',
          variant,
          defaultValue: MinimalComposerVariant.messages,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A button in the composer, with a background when [fill] is given.
class _Seat extends StatelessWidget {
  const _Seat({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.fill,
    this.glyph,
    this.glyphSize,
    this.small = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  final FocusNode? focusNode;
  final bool autofocus;
  final Widget icon;
  final String label;
  final VoidCallback? onPressed;
  final Color? fill;
  final Color? glyph;
  final double? glyphSize;
  final bool small;

  /// The style of the send button; null for the other buttons.
  final RawStyleOf? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final base = Size.square(
      t.density.height(
        small ? MinimalChromeMetrics.controlSm : MinimalChromeMetrics.control,
      ),
    );
    final size = style?.boxSize(base) ?? base;
    // Concentric inside the messages box's small step, 4 px in; the
    // toolbar's small seat keeps its own corners 2 px in.
    final inset = MinimalShapes.inset(
      t.shapes.small,
      small ? 2 : MinimalSpacing.s4,
    );
    final seat = style?.outlineOr(t, RawCorner.small, inset) ?? inset;
    final face = style?.backgroundColor ?? fill;
    final ink = style?.iconColor ?? style?.foregroundColor ?? glyph;
    return MinimalPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      enabled: onPressed != null,
      shape: seat,
      style: style?.press,
      semanticLabel: label,
      backgroundColor: face,
      foregroundColor: face == null ? null : ink,
      child: Container(
        width: size.width,
        height: size.height,
        decoration: minimalFrame(
          seat,
          fill: face,
          side: style?.borderSide(null, t.hairline) ?? BorderSide.none,
          shadows: style?.lift(t, null),
        ),
        alignment: Alignment.center,
        child: _stops
            ? Container(
                width: _stop,
                height: _stop,
                decoration: BoxDecoration(
                  color: ink ?? t.mutedForeground,
                  borderRadius: BorderRadius.circular(t.smallRadius / 2),
                ),
              )
            : minimalGlyph(
                icon,
                size: style?.iconSize ?? glyphSize ?? MinimalIconSize.i16,
                color: ink ?? t.mutedForeground,
              ),
      ),
    );
  }

  /// Whether [icon] is the stop icon, which is shown as a filled square.
  bool get _stops => switch (icon) {
    Icon(icon: MinimalComposerAction.stop) => true,
    _ => false,
  };

  /// The width and height of that square.
  static const double _stop = 10;
}

/// The attached file: its name and a button to remove it.
class _AttachmentChip extends StatelessWidget {
  const _AttachmentChip({
    required this.name,
    required this.onRemove,
    required this.quiet,
  });

  final String name;
  final VoidCallback? onRemove;

  /// Whether to hide the button from a screen reader, as in a disabled
  /// composer.
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    return Container(
      padding: const EdgeInsetsDirectional.only(start: MinimalSpacing.s8),
      decoration: minimalFrame(
        t.shapes.mark,
        fill: t.muted,
        side: minimalLineSide(t.border, t.hairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MinimalIcon(LucideIcons.fileText, size: MinimalIconSize.i14),
          const SizedBox.square(dimension: MinimalChromeMetrics.iconGap),
          Flexible(
            // A file's name is a name, in the sans, as the upload list
            // prints it; only its size would be a figure.
            child: Text(
              name,
              style: t.bodySmall.c(t.foreground),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          ExcludeSemantics(
            excluding: quiet,
            child: MinimalIconButton(
              const MinimalGlyph(RawGlyph.close),
              semanticLabel: MinimalLocalizations.of(context).removeAttachment,
              size: MinimalButtonSize.small,
              variant: MinimalIconButtonVariant.ghost,
              onPressed: onRemove,
            ),
          ),
        ],
      ),
    );
  }
}

/// The button with the name of the model.
class _ModelPill extends StatelessWidget {
  const _ModelPill({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    return MinimalPressable(
      onPressed: onPressed,
      enabled: onPressed != null,
      semanticLabel: label,
      child: ExcludeSemantics(
        child: Container(
          // The toolbar's small squares' height, at the theme's density.
          constraints: BoxConstraints(
            minHeight: t.density.height(MinimalChromeMetrics.controlSm),
          ),
          padding: const EdgeInsets.symmetric(horizontal: MinimalSpacing.s8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: minimalCapLabel(
                  Text(
                    label,
                    style: t.bodySmall.c(t.mutedForeground),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox.square(dimension: MinimalSpacing.s4),
              const MinimalGlyph(RawGlyph.expand, size: MinimalIconSize.i14),
            ],
          ),
        ),
      ),
    );
  }
}

/// A page with a conversation: the messages, and the [composer] at the bottom.
///
/// ```dart
/// MinimalComposerLayout(composer: MinimalComposer(onSend: send), bodyBuilder: (context, bottomInset) => ListView(padding: EdgeInsets.only(bottom: bottomInset), children: messages))
/// ```
class MinimalComposerLayout extends StatelessWidget {
  /// A page with [composer] below its messages.
  const MinimalComposerLayout({
    super.key,
    required this.composer,
    required this.bodyBuilder,
    this.topBar,
    this.fullBleed = false,
  });

  /// The field at the bottom, usually a [MinimalComposer].
  final Widget composer;

  /// Builds the messages. Give their list a bottom padding of `bottomInset`, so
  /// that the last one stays clear of the [composer].
  final Widget Function(BuildContext context, double bottomInset) bodyBuilder;

  /// The bar at the top, usually a [MinimalAppBar].
  final Widget? topBar;

  /// Whether the messages also stand behind the status bar and the [topBar], as
  /// [MinimalScaffold.fullBleed].
  final bool fullBleed;

  @override
  Widget build(BuildContext context) => MinimalScaffold(
    scroll: false,
    padding: EdgeInsets.zero,
    topBar: topBar,
    fullBleed: fullBleed,
    footer: composer,
    body: Builder(
      builder: (context) => bodyBuilder(
        context,
        MediaQuery.paddingOf(context).bottom + MinimalSpacing.s12,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, double bottomInset)
        >.has('bodyBuilder', bodyBuilder),
      )
      ..add(FlagProperty('fullBleed', value: fullBleed, ifTrue: 'fullBleed'));
  }
}
