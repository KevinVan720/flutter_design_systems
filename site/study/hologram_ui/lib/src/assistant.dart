part of '../stint_hologram.dart';

extension _Assistant on _WorkspaceState {
  Widget assistant() => AboveKeyboard(
    child: _Screen(
      bleed: true,
      topBar: HologramAppBar(
        title: Text(w.assistant),
        actions: [
          ListenableBuilder(
            listenable: c.assistant,
            builder: (context, _) => c.assistant.entries.isEmpty
                ? const SizedBox.shrink()
                : glyphKey(
                    LucideIcons.squarePen,
                    w.newChat,
                    c.assistant.newChat,
                  ),
          ),
          command,
        ],
      ),
      body: c.state == DataState.ready
          ? AssistantPage(model: c, kit: const _HologramAssistant())
          : Padding(
              padding:
                  _HologramAssistant.sides(context) +
                  const EdgeInsets.symmetric(vertical: 24),
              child: dataBody(() => const SizedBox.shrink()),
            ),
    ),
  );
}

/// The Assistant page in Hologram's parts.
class _HologramAssistant extends AssistantKit {
  const _HologramAssistant();

  static HologramThemeData _t(BuildContext context) =>
      HologramTheme.of(context);

  /// The page's margins: 16 on a phone, 24 past it.
  static EdgeInsets sides(BuildContext context) => EdgeInsets.symmetric(
    horizontal: MediaQuery.sizeOf(context).width < 600 ? 16 : 24,
  );

  @override
  TextStyle body(BuildContext context) =>
      _t(context).textTheme.body.copyWith(height: 1.5);
  @override
  TextStyle quiet(BuildContext context) => _t(context).textTheme.caption;
  @override
  TextStyle strong(BuildContext context) => _t(context).textTheme.heading;
  @override
  TextStyle greeting(BuildContext context) => _t(context).textTheme.headline;

  // A disclosure has some room of its own.
  @override
  double get aroundWork => 8;
  @override
  double get quietInset => 12;

  @override
  Widget swap<T>(
    T value,
    RawSwapBuilder<T> builder, {
    AlignmentGeometry at = AlignmentDirectional.topStart,
  }) => HologramSwap<T>(value: value, builder: builder, alignment: at);

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
    double spacing = 0,
  }) => HologramAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: builder,
    spacing: spacing,
  );

  @override
  Widget mark(RawWorkState state, {String? label}) =>
      HologramWorkMark(state: state, semanticLabel: label);

  @override
  Widget count(int value, String Function(num value) format, TextStyle style) =>
      HologramCounter(value: value, format: format, textStyle: style);

  @override
  Widget arriving(
    InlineSpan span, {
    required bool done,
    required bool isNew,
    required TextStyle style,
  }) => HologramArrivingText.rich(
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
    required ScrollController controller,
    required int newCount,
    required ValueChanged<bool> onFollowing,
    required Widget child,
  }) => Builder(
    builder: (context) => HologramFollowEnd(
      keepInView: question,
      alignment: wayAt,
      style: RawStyle.from(
        padding: sides(context) + const EdgeInsets.symmetric(vertical: 12),
      ),
      controller: controller,
      newCount: newCount,
      onFollowingChanged: onFollowing,
      child: child,
    ),
  );

  @override
  Widget change(BuildContext context, StintWords w, List<RawCodeLine> lines) =>
      HologramCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: RawStyle.from(textStyle: body(context)),
      );

  @override
  Widget sound(
    StintWords w,
    List<double> levels, {
    required Duration position,
    required Duration length,
    required ValueChanged<Duration> onSeek,
  }) => HologramSoundBars(
    levels: levels,
    position: position,
    duration: length,
    onSeek: onSeek,
    semanticLabel: w.voiceMessage,
  );

  @override
  Widget recording(StintWords w, double level) =>
      HologramSoundBars.recording(level);

  @override
  Widget said(BuildContext context, String text, {Widget? voice}) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: 8,
    children: [
      if (voice != null)
        HologramCard(
          padding: const EdgeInsetsDirectional.fromSTEB(6, 6, 14, 6),
          child: voice,
        ),
      SizedBox(
        width: double.infinity,
        child: HologramChatBubble(side: HologramChatSide.outgoing, text: text),
      ),
    ],
  );

  @override
  Widget fold({
    required Widget title,
    required Widget mark,
    required Widget child,
  }) => SetOut(
    // Its arrow stands over the text under it.
    by: 15,
    child: HologramDisclosure(
      title: Row(
        spacing: beside,
        children: [
          mark,
          Expanded(child: title),
        ],
      ),
      child: child,
    ),
  );

  @override
  Widget card(BuildContext context, Widget child) => HologramCard(child: child);

  @override
  Widget bars(BuildContext context, StintWords w, List<AssistantBar> bars) =>
      _CardBars(w: w, bars: bars);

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
  TextStyle figureStyle(BuildContext context) =>
      _t(context).textTheme.title
          .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  @override
  Widget row(
    BuildContext context, {
    required bool first,
    required Widget child,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (!first) const HologramDivider(),
      Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: child),
    ],
  );

  @override
  Widget button(String label, VoidCallback onPressed, {bool main = false}) =>
      main
      ? HologramButton.primary(onPressed: onPressed, child: Text(label))
      : HologramButton(onPressed: onPressed, child: Text(label));

  @override
  Widget quietButton(
    String label,
    VoidCallback onPressed, {
    Widget? icon,
    FocusNode? focusNode,
  }) => HologramButton.text(
    style: RawStyle.from(minimumSize: const Size(0, 32)),
    icon: icon,
    focusNode: focusNode,
    onPressed: onPressed,
    child: Text(label),
  );

  static const _glyphs = {
    AssistantThing.week: LucideIcons.chartColumn,
    AssistantThing.monday: LucideIcons.calendarPlus,
    AssistantThing.brief: LucideIcons.scissorsLineDashed,
    AssistantThing.reminder: LucideIcons.bell,
  };

  @override
  Widget offer(
    BuildContext context,
    AssistantThing thing,
    String label,
    VoidCallback onPressed, {
    required bool large,
  }) => HologramButton(
    icon: Icon(_glyphs[thing]),
    onPressed: onPressed,
    style: RawStyle.from(
      minimumSize: large
          ? const Size(double.infinity, 52)
          : Size(0, MediaQuery.sizeOf(context).width < 600 ? 40 : 32),
    ),
    child: large
        ? SizedBox(
            width: double.infinity,
            child: Text(label, textAlign: TextAlign.start, maxLines: 3),
          )
        : Text(label),
  );

  @override
  Widget remove(String label, VoidCallback onPressed) => HologramTooltip(
    message: label,
    child: HologramIconButton(
      icon: const Icon(LucideIcons.x),
      semanticLabel: label,
      onPressed: onPressed,
    ),
  );

  @override
  Widget play(
    StintWords w, {
    required bool playing,
    required VoidCallback onPressed,
  }) => HologramIconButton(
    icon: swap<bool>(
      playing,
      (context, playing) =>
          Icon(playing ? LucideIcons.pause : LucideIcons.play),
      at: Alignment.center,
    ),
    semanticLabel: playing ? w.pause : w.play,
    onPressed: onPressed,
  );

  @override
  Widget copyIcon({required bool copied}) =>
      Icon(copied ? LucideIcons.check : LucideIcons.copy);

  @override
  Widget waiting() => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      HologramSkeleton(),
      HologramSkeleton(),
      FractionallySizedBox(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: .6,
        child: HologramSkeleton(),
      ),
    ],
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
  }) {
    final empty = controller.text.trim().isEmpty;
    final (glyph, label, act) = busy
        ? (LucideIcons.circleStop, w.stopTimer, onStop)
        : empty
        ? (LucideIcons.mic, w.speak, onVoice)
        : (LucideIcons.arrowUp, w.send, () => onSend(controller.text));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 8,
      children: [
        Expanded(
          child: HologramTextField(
            controller: controller,
            focusNode: focusNode,
            hintText: w.assistantHint,
            semanticLabel: w.assistantHint,
            minLines: 1,
            maxLines: 5,
          ),
        ),
        HologramIconButton(
          icon: swap<IconData>(
            glyph,
            (context, glyph) => Icon(glyph),
            at: Alignment.center,
          ),
          semanticLabel: label,
          onPressed: act,
        ),
      ],
    );
  }

  @override
  Widget speaking(
    BuildContext context,
    StintWords w, {
    required Widget bars,
    required String length,
    required VoidCallback onCancel,
    required VoidCallback onSend,
  }) => Row(
    spacing: 12,
    children: [
      HologramIconButton(
        icon: const Icon(LucideIcons.x),
        semanticLabel: w.cancel,
        onPressed: onCancel,
      ),
      Expanded(child: bars),
      Text(
        length,
        style: quiet(context)
            .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      ),
      HologramIconButton(
        icon: const Icon(LucideIcons.arrowUp),
        semanticLabel: w.send,
        onPressed: onSend,
      ),
    ],
  );

  @override
  EdgeInsets talkPadding(BuildContext context) =>
      sides(context) + const EdgeInsets.symmetric(vertical: 24);

  // The talk goes out under the bar, and at the foot every page has.
  @override
  Widget frame(
    BuildContext context, {
    required Widget talk,
    required Widget field,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(child: talk),
      const HologramDivider(space: 1),
      Padding(
        padding: sides(context) + const EdgeInsets.symmetric(vertical: 12),
        child: field,
      ),
    ],
  );
}

/// A card's bars as Today's: each over its name, [AssistantBar.now] in the
/// look's light. They rise as the card comes.
class _CardBars extends StatelessWidget {
  const _CardBars({required this.w, required this.bars});

  final StintWords w;
  final List<AssistantBar> bars;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final style = theme.textTheme.caption;
    final top = bars.fold<double>(1, (top, bar) => max(top, bar.value));
    return Semantics(
      container: true,
      label: [for (final bar in bars) bar.spoken(w)].join(w.listSeparator),
      excludeSemantics: true,
      child: SizedBox(
        height: 120 * scaler.scale(1).clamp(1.0, 1.4),
        child: LayoutBuilder(
          builder: (context, box) {
            final slot = box.maxWidth / bars.length;
            final narrow = bars.any(
              (bar) => textWidth(context, bar.label(w), style) > slot - 6,
            );
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final bar in bars)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 6,
                      children: [
                        Expanded(
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: bar.value / top),
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 400),
                            curve: Curves.easeOutCubic,
                            builder: (context, share, _) =>
                                _DaySlot(share: share, today: bar.now),
                          ),
                        ),
                        Text(
                          narrow ? bar.short(w) : bar.label(w),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          style: style.copyWith(
                            color: bar.now
                                ? theme.colors.ink
                                : theme.colors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
