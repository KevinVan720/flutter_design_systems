part of '../stint_backlit.dart';

extension _Assistant on _WorkspaceState {
  Widget assistant() => AboveKeyboard(
    child: LayoutBuilder(
      builder: (context, box) {
        final side = math.max(margin, (box.maxWidth - _measure) / 2);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                side,
                MediaQuery.paddingOf(context).top + (phone ? 22 : 34),
                side,
                0,
              ),
              child: ListenableBuilder(
                listenable: c.assistant,
                builder: (context, _) => _Head(
                  title: w.assistant,
                  actions: [
                    if (c.assistant.entries.isNotEmpty)
                      BacklitTooltip(
                        message: w.newChat,
                        child: BacklitIconButton.plain(
                          icon: const BacklitIcon(BacklitIcons.edit),
                          semanticLabel: w.newChat,
                          onPressed: c.assistant.newChat,
                        ),
                      ),
                    command,
                  ],
                ),
              ),
            ),
            Expanded(
              child: c.state == DataState.ready
                  ? AssistantPage(
                      model: c,
                      kit: _BacklitAssistant(chat: c.assistant, margin: margin),
                    )
                  : SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(side, 28, side, 56),
                      child: dataBody(SizedBox.shrink),
                    ),
            ),
          ],
        );
      },
    ),
  );
}

/// The Assistant page in Backlit's parts.
class _BacklitAssistant extends AssistantKit {
  const _BacklitAssistant({required this.chat, required this.margin});

  final StintAssistant chat;

  /// What a page leaves free at its sides.
  final double margin;

  BacklitTextTheme _type(BuildContext context) =>
      BacklitTheme.of(context).textTheme;

  @override
  TextStyle body(BuildContext context) => _type(context).reading;
  @override
  TextStyle quiet(BuildContext context) => _type(context).secondary;
  @override
  TextStyle strong(BuildContext context) => _type(context).heading;
  @override
  TextStyle greeting(BuildContext context) {
    final style = _type(context).headline;
    // On a phone the question stays on one line, with no word left alone.
    return MediaQuery.sizeOf(context).width < 600
        ? style.copyWith(fontSize: 26)
        : style;
  }

  @override
  TextStyle figureStyle(BuildContext context) => _type(context).title;

  // A disclosure has room of its own above and below.
  @override
  double get aroundWork => 4;
  @override
  double get quietInset => 20;

  @override
  Widget swap<T>(
    T value,
    RawSwapBuilder<T> builder, {
    AlignmentGeometry at = AlignmentDirectional.topStart,
  }) => BacklitSwap<T>(value: value, builder: builder, alignment: at);

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
    double spacing = 0,
  }) => BacklitAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: builder,
    spacing: spacing,
  );

  @override
  Widget mark(RawWorkState state, {String? label}) =>
      BacklitWorkMark(state: state, semanticLabel: label);

  @override
  Widget count(int value, String Function(num value) format, TextStyle style) =>
      BacklitCounter(value: value, format: format, textStyle: style);

  @override
  Widget arriving(
    InlineSpan span, {
    required bool done,
    required bool isNew,
    required TextStyle style,
  }) => BacklitArrivingText.rich(
    span,
    done: done,
    isNew: isNew,
    textStyle: style,
  );

  @override
  Widget follow(
    StintWords w, {
    required GlobalKey? question,
    required AlignmentGeometry wayAt,
    required EdgeInsetsDirectional wayIn,
    required ScrollController controller,
    required int newCount,
    required ValueChanged<bool> onFollowing,
    required Widget child,
  }) => BacklitFollowEnd(
    keepInView: question,
    alignment: wayAt,
    style: BacklitStyle(
      padding: WidgetStatePropertyAll(wayIn.copyWith(bottom: 12)),
    ),
    controller: controller,
    newCount: newCount,
    onFollowingChanged: onFollowing,
    // Under the way back, whose light lies over the field too.
    child: _Faded(top: true, child: child),
  );

  @override
  Widget change(BuildContext context, StintWords w, List<RawCodeLine> lines) =>
      BacklitCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: BacklitStyle(
          textStyle: WidgetStatePropertyAll(_type(context).body),
        ),
      );

  @override
  Widget sound(
    StintWords w,
    List<double> levels, {
    required Duration position,
    required Duration length,
    required ValueChanged<Duration> onSeek,
  }) => BacklitSoundBars(
    levels: levels,
    position: position,
    duration: length,
    onSeek: onSeek,
    semanticLabel: w.voiceMessage,
  );

  @override
  Widget recording(StintWords w, double level) =>
      BacklitSoundBars.recording(level);

  @override
  Widget said(BuildContext context, String text, {Widget? voice}) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: 8,
    children: [
      if (voice != null)
        BacklitCard(
          style: const BacklitStyle(
            padding: WidgetStatePropertyAll(
              EdgeInsetsDirectional.fromSTEB(8, 8, 16, 8),
            ),
          ),
          child: voice,
        ),
      SizedBox(
        width: double.infinity,
        child: BacklitChatBubble(side: BacklitChatSide.outgoing, text: text),
      ),
    ],
  );

  // Its mark stands on the edge of the words round it.
  @override
  Widget fold({
    required Widget title,
    required Widget mark,
    required Widget child,
  }) => _Outset(
    start: _row,
    end: _row,
    child: BacklitDisclosure(title: title, leading: mark, child: child),
  );

  @override
  Widget card(BuildContext context, Widget child) => BacklitCard(child: child);

  @override
  Widget bars(BuildContext context, StintWords w, List<AssistantBar> bars) =>
      _CardBars(words: w, bars: bars);

  @override
  Widget figure(BuildContext context, String label, Widget value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: 2,
    children: [
      Text(label, style: quiet(context)),
      value,
    ],
  );

  @override
  Widget row(
    BuildContext context, {
    required bool first,
    required Widget child,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (!first) const BacklitDivider(),
      Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: child),
    ],
  );

  @override
  Widget button(String label, VoidCallback onPressed, {bool main = false}) =>
      main
      ? BacklitButton.primary(onPressed: onPressed, child: Text(label))
      : BacklitButton(onPressed: onPressed, child: Text(label));

  @override
  Widget quietButton(
    String label,
    VoidCallback onPressed, {
    Widget? icon,
    FocusNode? focusNode,
  }) => BacklitButton.text(
    icon: icon,
    focusNode: focusNode,
    onPressed: onPressed,
    child: Text(label),
  );

  static const _icons = {
    AssistantThing.week: BacklitIcons.chart,
    AssistantThing.monday: BacklitIcons.calendar,
    AssistantThing.brief: BacklitIcons.edit,
    AssistantThing.reminder: BacklitIcons.bell,
  };

  @override
  Widget offer(
    BuildContext context,
    AssistantThing thing,
    String label,
    VoidCallback onPressed, {
    required bool large,
  }) {
    final icon = BacklitIcon(_icons[thing]!);
    if (!large) {
      return BacklitButton(
        icon: icon,
        onPressed: onPressed,
        child: Text(label),
      );
    }
    return BacklitCard(
      onTap: onPressed,
      semanticLabel: label,
      style: const BacklitStyle(
        padding: WidgetStatePropertyAll(EdgeInsets.all(18)),
      ),
      child: Row(
        spacing: 14,
        children: [
          icon,
          Expanded(child: Text(label, style: _type(context).bodyStrong)),
        ],
      ),
    );
  }

  @override
  Widget remove(String label, VoidCallback onPressed) =>
      BacklitIconButton.plain(
        icon: const BacklitIcon(BacklitIcons.close),
        semanticLabel: label,
        onPressed: onPressed,
      );

  @override
  Widget play(
    StintWords w, {
    required bool playing,
    required VoidCallback onPressed,
  }) => BacklitIconButton(
    icon: BacklitSwap<bool>(
      value: playing,
      builder: (context, playing) =>
          BacklitIcon(playing ? BacklitIcons.pause : BacklitIcons.play),
    ),
    semanticLabel: playing ? w.pause : w.play,
    onPressed: onPressed,
  );

  @override
  Widget copyIcon({required bool copied}) =>
      BacklitIcon(copied ? BacklitIcons.check : BacklitIcons.copy);

  @override
  Widget waiting() => const BacklitSkeleton.text();

  // A round button beside the field is as tall as a line of it.
  static BacklitStyle _round(BuildContext context) => BacklitStyle(
    minimumSize: WidgetStatePropertyAll(Size.square(_besideHeight(context))),
  );

  @override
  Widget field(
    BuildContext context,
    StintWords w, {
    required TextEditingController controller,
    required FocusNode focusNode,
    required bool busy,
    required ValueChanged<String> onSend,
    required VoidCallback onStop,
    required VoidCallback onVoice,
  }) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final text = controller.text.trim();
      final (icon, label, act) = busy
          ? (BacklitIcons.stop, w.stopTimer, onStop)
          : text.isEmpty
          ? (BacklitIcons.microphone, w.speak, onVoice)
          : (
              BacklitIcons.arrowUp,
              w.send,
              () {
                controller.clear();
                onSend(text);
              },
            );
      final glyph = BacklitSwap<BacklitIconData>(
        value: icon,
        builder: (context, icon) => BacklitIcon(icon),
      );
      final round = _round(context);
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 14,
        children: [
          Expanded(
            child: BacklitTextField(
              controller: controller,
              focusNode: focusNode,
              hintText: w.assistantHint,
              semanticLabel: w.assistantHint,
              minLines: 1,
              maxLines: 6,
            ),
          ),
          // One button to the keyboard, which keeps its focus as it changes.
          text.isEmpty && !busy
              ? BacklitIconButton(
                  icon: glyph,
                  style: round,
                  semanticLabel: label,
                  onPressed: act,
                )
              : BacklitIconButton.primary(
                  icon: glyph,
                  style: round,
                  semanticLabel: label,
                  onPressed: act,
                ),
        ],
      );
    },
  );

  @override
  Widget speaking(
    BuildContext context,
    StintWords w, {
    required Widget bars,
    required String length,
    required VoidCallback onCancel,
    required VoidCallback onSend,
  }) => Row(
    spacing: 14,
    children: [
      BacklitIconButton(
        icon: const BacklitIcon(BacklitIcons.close),
        style: _round(context),
        semanticLabel: w.cancel,
        onPressed: onCancel,
      ),
      Expanded(child: bars),
      Text(
        length,
        style: quiet(context)
            .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      ),
      BacklitIconButton.primary(
        icon: const BacklitIcon(BacklitIcons.arrowUp),
        style: _round(context),
        semanticLabel: w.send,
        onPressed: onSend,
      ),
    ],
  );

  // The talk runs to the window's sides, so that no light is cut there.
  @override
  EdgeInsets talkPadding(BuildContext context) =>
      EdgeInsets.fromLTRB(margin, 32, margin, 32);

  @override
  Widget frame(
    BuildContext context, {
    required Widget talk,
    required Widget field,
  }) {
    // The talk fades in [follow]; the greeting stands over it, and fades here.
    final isEmpty = chat.entries.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: _Faded(top: isEmpty, foot: isEmpty, child: talk),
        ),
        // The button's light lies over the talk that goes out above it.
        BacklitWall.clear(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              margin,
              12,
              margin,
              math.max(
                    0,
                    MediaQuery.paddingOf(context).bottom -
                        MediaQuery.viewInsetsOf(context).bottom,
                  ) +
                  14,
            ),
            child: field,
          ),
        ),
      ],
    );
  }
}

/// The bars of an answer's card, which fill as the card comes.
class _CardBars extends StatefulWidget {
  const _CardBars({required this.words, required this.bars});

  final StintWords words;
  final List<AssistantBar> bars;

  @override
  State<_CardBars> createState() => _CardBarsState();
}

class _CardBarsState extends State<_CardBars> {
  bool _come = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _come = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.words, bars = widget.bars;
    final most = bars.fold<double>(0, (most, b) => math.max(most, b.value));
    // The longest leaves a little of its opening dark.
    final full = most * 1.1;
    return _Levels(
      height: 112,
      levels: [
        for (final bar in bars)
          (
            share: _come && most > 0 ? bar.value / full : 0,
            now: bar.now,
            name: bar.label(w),
            short: bar.short(w),
            spoken: bar.spoken(w),
          ),
      ],
    );
  }
}
