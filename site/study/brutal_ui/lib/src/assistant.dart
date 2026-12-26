part of '../stint_brutal.dart';

extension _Assistant on _StudioState {
  // The page ends above the keyboard, so the screen needn't.
  Widget assistant() => AboveKeyboard(
    child: MediaQuery.removeViewInsets(
      context: context,
      removeBottom: true,
      child: BrutalScreen(
        topBar: WideBar(
          strip: const BrutalAppBar(title: SizedBox.shrink()),
          child: ListenableBuilder(
            listenable: c.assistant,
            builder: (_, _) => bar(
              w.assistant,
              actions: [
                if (c.assistant.entries.isNotEmpty)
                  BrutalAppBarAction(
                    icon: const Icon(LucideIcons.squarePen),
                    semanticLabel: w.newChat,
                    onPressed: c.assistant.newChat,
                  ),
              ],
            ),
          ),
        ),
        scroll: false,
        fullBleed: true,
        body: c.state == DataState.ready
            ? AssistantPage(model: c, kit: const _BrutalAssistant())
            : Padding(
                padding: EdgeInsets.all(_BrutalAssistant.margin(context)),
                child: loaded(SizedBox.shrink),
              ),
      ),
    ),
  );
}

/// The Assistant page in Brutal's parts.
class _BrutalAssistant extends AssistantKit {
  const _BrutalAssistant();

  BrutalThemeData _t(BuildContext context) => context.brutalTheme;

  static double margin(BuildContext context) =>
      BrutalSpacing.pageMargin(MediaQuery.sizeOf(context).width);

  @override
  TextStyle body(BuildContext context) => _t(context).textTheme.body;
  @override
  TextStyle quiet(BuildContext context) => _t(context).textTheme.secondary;
  @override
  TextStyle strong(BuildContext context) => _t(context).textTheme.title;
  @override
  TextStyle greeting(BuildContext context) => _t(context).textTheme.headline;

  @override
  Widget swap<T>(
    T value,
    RawSwapBuilder<T> builder, {
    AlignmentGeometry at = AlignmentDirectional.topStart,
  }) => BrutalSwap<T>(value: value, builder: builder, alignment: at);

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
    double spacing = 0,
  }) => BrutalAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: builder,
    spacing: spacing,
  );

  @override
  Widget mark(RawWorkState state, {String? label}) =>
      BrutalWorkMark(state: state, semanticLabel: label);

  @override
  Widget count(int value, String Function(num value) format, TextStyle style) =>
      BrutalCounter(value: value, format: format, textStyle: style);

  @override
  Widget arriving(
    InlineSpan span, {
    required bool done,
    required bool isNew,
    required TextStyle style,
  }) =>
      BrutalArrivingText.rich(span, done: done, isNew: isNew, textStyle: style);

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
    // The way back stands on the page's own edge.
    builder: (context) => BrutalFollowEnd(
      style: RawStyle.from(
        padding: EdgeInsets.symmetric(
          horizontal: margin(context),
          vertical: 12,
        ),
      ),
      keepInView: question,
      alignment: wayAt,
      controller: controller,
      newCount: newCount,
      onFollowingChanged: onFollowing,
      child: child,
    ),
  );

  @override
  Widget change(BuildContext context, StintWords w, List<RawCodeLine> lines) =>
      BrutalCodeBlock.lines(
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
  }) => BrutalSoundBars(
    levels: levels,
    position: position,
    duration: length,
    onSeek: onSeek,
    semanticLabel: w.voiceMessage,
  );

  @override
  Widget recording(StintWords w, double level) =>
      BrutalSoundBars.recording(level);

  @override
  Widget said(BuildContext context, String text, {Widget? voice}) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: BrutalSpacing.small,
    children: [
      if (voice != null)
        BrutalBlock(
          padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 12, 4),
          child: voice,
        ),
      SizedBox(
        width: double.infinity,
        child: BrutalMessageBubble(
          side: RawChatSide.outgoing,
          // What it asked for follows close under it.
          position: RawChatRunPosition.first,
          text: text,
        ),
      ),
    ],
  );

  // A disclosure has no place for a mark before its heading.
  @override
  Widget fold({
    required Widget title,
    required Widget mark,
    required Widget child,
  }) => BrutalDisclosureGroup(
    children: [
      BrutalDisclosure(
        title: Row(
          spacing: beside,
          children: [
            mark,
            Expanded(child: title),
          ],
        ),
        child: child,
      ),
    ],
  );

  @override
  Widget card(BuildContext context, Widget child) => BrutalBlock(child: child);

  @override
  Widget bars(BuildContext context, StintWords w, List<AssistantBar> bars) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return BrutalBarChart(
      labels: [for (final bar in bars) bar.label(w)],
      series: [
        BrutalSeries(w.logged, [
          for (final bar in bars) bar.value,
        ], color: _t(context).colors.blue),
      ],
      valueFormat: RawChartValueFormat.custom(
        (hours, _, _) => w.duration((hours * 60).round()),
      ),
      semanticLabel: w.logged,
      height: 132 + 56 * (scale - 1).clamp(0, 1),
    );
  }

  @override
  Widget figure(BuildContext context, String label, Widget value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(label, style: quiet(context)),
      value,
    ],
  );

  @override
  TextStyle figureStyle(BuildContext context) => _t(context).textTheme.headline;

  @override
  Widget row(
    BuildContext context, {
    required bool first,
    required Widget child,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (!first) const BrutalRule(),
      Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: child),
    ],
  );

  @override
  Widget button(String label, VoidCallback onPressed, {bool main = false}) =>
      main
      ? BrutalButton.filled(onPressed: onPressed, child: Text(label))
      : BrutalButton(onPressed: onPressed, child: Text(label));

  @override
  Widget quietButton(
    String label,
    VoidCallback onPressed, {
    Widget? icon,
    FocusNode? focusNode,
  }) => BrutalButton.text(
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

  // At the start each stands on a colour block of its own.
  @override
  Widget offer(
    BuildContext context,
    AssistantThing thing,
    String label,
    VoidCallback onPressed, {
    required bool large,
  }) {
    final c = _t(context).colors;
    final wide = !AssistantPage.onPhone(context);
    final button = BrutalButton(
      icon: Icon(_glyphs[thing]),
      onPressed: onPressed,
      style: large
          ? BrutalButton.styleFrom(
              fill: switch (thing) {
                AssistantThing.week => c.lead,
                AssistantThing.monday => c.blue,
                AssistantThing.brief => c.pink,
                AssistantThing.reminder => c.violet,
              },
              foreground: c.onBlock,
              alignment: AlignmentDirectional.centerStart,
              minimumSize: const Size(0, 64),
              padding: const EdgeInsets.symmetric(
                horizontal: BrutalSpacing.regular,
                vertical: BrutalSpacing.medium,
              ),
              iconSize: 24,
            )
          : BrutalButton.styleFrom(
              minimumSize: Size(0, wide ? 32 : 40),
              padding: EdgeInsets.symmetric(horizontal: wide ? 10 : 14),
              textStyle: const TextStyle(fontSize: 14),
              iconSize: 16,
            ),
      child: Text(label, maxLines: large ? 4 : 1),
    );
    // Its shadow stands clear of the next one.
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 4, bottom: 4),
      child: button,
    );
  }

  @override
  Widget remove(String label, VoidCallback onPressed) => BrutalIconButton.plain(
    icon: const Icon(LucideIcons.x),
    tooltip: label,
    onPressed: onPressed,
  );

  @override
  Widget play(
    StintWords w, {
    required bool playing,
    required VoidCallback onPressed,
  }) => BrutalIconButton.plain(
    icon: swap<bool>(
      playing,
      (context, playing) =>
          Icon(playing ? LucideIcons.pause : LucideIcons.play),
      at: Alignment.center,
    ),
    tooltip: playing ? w.pause : w.play,
    onPressed: onPressed,
  );

  @override
  Widget copyIcon({required bool copied}) =>
      Icon(copied ? LucideIcons.check : LucideIcons.copy);

  @override
  Widget waiting() => const Align(
    alignment: AlignmentDirectional.centerStart,
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: 5),
      child: BrutalSkeleton(width: 240, height: 14),
    ),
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
    final words = controller.text.trim();
    final (glyph, name, act) = busy
        ? (null, w.stopTimer, onStop)
        : words.isEmpty
        ? (LucideIcons.mic, w.speak, onVoice)
        : (LucideIcons.arrowUp, w.send, () => onSend(words));
    return _Line(
      field: BrutalTextField(
        controller: controller,
        focusNode: focusNode,
        hintText: w.assistantHint,
        semanticLabel: w.assistantHint,
        minLines: 1,
        maxLines: 6,
      ),
      act: BrutalIconButton(
        icon: swap<IconData?>(
          glyph,
          (context, glyph) => glyph == null ? const _Stop() : Icon(glyph),
          at: Alignment.center,
        ),
        tooltip: name,
        onPressed: act,
      ),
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
  }) => _Line(
    field: BrutalBlock(
      padding: const EdgeInsetsDirectional.only(end: BrutalSpacing.medium),
      child: Row(
        spacing: BrutalSpacing.small,
        children: [
          BrutalIconButton.plain(
            icon: const Icon(LucideIcons.x),
            tooltip: w.cancel,
            onPressed: onCancel,
          ),
          Expanded(child: bars),
          Text(
            length,
            style: quiet(context)
                .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ],
      ),
    ),
    act: BrutalIconButton(
      icon: const Icon(LucideIcons.arrowUp),
      tooltip: w.send,
      onPressed: onSend,
    ),
  );

  // The talk ends where the bar and the field begin, on a rule at each.
  @override
  EdgeInsets talkPadding(BuildContext context) => EdgeInsets.symmetric(
    horizontal: margin(context),
    vertical: BrutalSpacing.large,
  );

  @override
  Widget frame(
    BuildContext context, {
    required Widget talk,
    required Widget field,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(child: ClipRect(child: talk)),
      const BrutalRule(),
      Padding(
        padding: EdgeInsets.fromLTRB(
          margin(context),
          BrutalSpacing.regular,
          margin(context),
          BrutalSpacing.medium,
        ),
        child: field,
      ),
    ],
  );
}

/// Stop, as solid as the sign on a recorder.
class _Stop extends StatelessWidget {
  const _Stop();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: IconTheme.of(context).color ?? context.brutalTheme.colors.foreground,
    child: const SizedBox.square(dimension: 12),
  );
}

/// The field, or what stands in its place, and the one button after it.
class _Line extends StatelessWidget {
  const _Line({required this.field, required this.act});

  final Widget field, act;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: BrutalSpacing.medium,
    children: [
      Expanded(child: field),
      act,
    ],
  );
}
