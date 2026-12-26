part of '../stint_gloss.dart';

extension _Assistant on _WorkspaceState {
  // The page ends above the keyboard, so the screen needn't.
  Widget assistant() => AboveKeyboard(
    child: MediaQuery.removeViewInsets(
      context: context,
      removeBottom: true,
      child: GlossScreen(
        topBar: WideBar(
          strip: const GlossTopBar(title: SizedBox.shrink()),
          child: ListenableBuilder(
            listenable: c.assistant,
            builder: (_, _) => GlossTopBar(
              title: Text(w.assistant),
              actions: [
                if (c.assistant.entries.isNotEmpty)
                  GlossIconButton(
                    tooltip: w.newChat,
                    icon: const Icon(LucideIcons.squarePen, size: 18),
                    onPressed: c.assistant.newChat,
                  ),
                command,
              ],
            ),
          ),
        ),
        scroll: false,
        fullBleed: true,
        body: c.state == DataState.ready
            ? AssistantPage(model: c, kit: const _GlossAssistant())
            : Padding(
                padding: EdgeInsets.all(_GlossAssistant.margin(context)),
                child: dataBody(SizedBox.shrink),
              ),
      ),
    ),
  );
}

/// The Assistant page in Gloss's parts.
class _GlossAssistant extends AssistantKit {
  const _GlossAssistant();

  GlossThemeData _t(BuildContext context) => GlossTheme.of(context);

  static double margin(BuildContext context) =>
      GlossSpacing.pageMargin(MediaQuery.sizeOf(context).width);

  @override
  TextStyle body(BuildContext context) => _t(context).textTheme.body;
  @override
  TextStyle quiet(BuildContext context) => _t(context).textTheme.secondary;
  @override
  TextStyle strong(BuildContext context) => _t(context).textTheme.label;
  @override
  TextStyle greeting(BuildContext context) => _t(context).textTheme.headline;

  @override
  Widget swap<T>(
    T value,
    RawSwapBuilder<T> builder, {
    AlignmentGeometry at = AlignmentDirectional.topStart,
  }) => GlossSwap<T>(value: value, builder: builder, alignment: at);

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
    double spacing = 0,
  }) => GlossAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: builder,
    spacing: spacing,
  );

  @override
  Widget mark(RawWorkState state, {String? label}) =>
      GlossWorkMark(state: state, semanticLabel: label);

  @override
  Widget count(int value, String Function(num value) format, TextStyle style) =>
      GlossCounter(value: value, format: format, textStyle: style);

  @override
  Widget arriving(
    InlineSpan span, {
    required bool done,
    required bool isNew,
    required TextStyle style,
  }) =>
      GlossArrivingText.rich(span, done: done, isNew: isNew, textStyle: style);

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
    builder: (context) => GlossFollowEnd(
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
      GlossCodeBlock.lines(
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
  }) => GlossSoundBars(
    levels: levels,
    position: position,
    duration: length,
    onSeek: onSeek,
    semanticLabel: w.voiceMessage,
  );

  @override
  Widget recording(StintWords w, double level) =>
      GlossSoundBars.recording(level);

  @override
  Widget said(BuildContext context, String text, {Widget? voice}) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: GlossSpacing.small,
    children: [
      if (voice != null)
        GlossCard(
          padding: const EdgeInsetsDirectional.fromSTEB(6, 6, 14, 6),
          child: voice,
        ),
      SizedBox(
        width: double.infinity,
        child: GlossMessageBubble(
          side: RawChatSide.outgoing,
          // What it asked for follows close under it.
          position: RawChatRunPosition.first,
          text: text,
        ),
      ),
    ],
  );

  // A disclosure has no place for a mark before its title.
  @override
  Widget fold({
    required Widget title,
    required Widget mark,
    required Widget child,
  }) => GlossDisclosure(
    title: Row(
      spacing: beside,
      children: [
        mark,
        Expanded(child: title),
      ],
    ),
    child: child,
  );

  @override
  Widget card(BuildContext context, Widget child) => GlossCard(child: child);

  @override
  Widget bars(BuildContext context, StintWords w, List<AssistantBar> bars) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return GlossBarChart(
      labels: [for (final bar in bars) bar.label(w)],
      series: [
        GlossSeries(w.logged, [
          for (final bar in bars) bar.value,
        ], color: _t(context).colors.jadeText),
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
      if (!first) const GlossDivider(),
      Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: child),
    ],
  );

  @override
  Widget button(String label, VoidCallback onPressed, {bool main = false}) =>
      main
      ? GlossButton.filled(onPressed: onPressed, child: Text(label))
      : GlossButton(onPressed: onPressed, child: Text(label));

  @override
  Widget quietButton(
    String label,
    VoidCallback onPressed, {
    Widget? icon,
    FocusNode? focusNode,
  }) => GlossButton.text(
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
  }) {
    final wide = !AssistantPage.onPhone(context);
    return GlossButton(
      icon: Icon(_glyphs[thing]),
      onPressed: onPressed,
      style: large
          ? RawStyle.from(
              minimumSize: const Size(0, 64),
              padding: const EdgeInsets.symmetric(
                horizontal: GlossSpacing.regular,
                vertical: GlossSpacing.medium,
              ),
            )
          : RawStyle.from(
              minimumSize: Size(0, wide ? 32 : 40),
              padding: EdgeInsets.symmetric(horizontal: wide ? 12 : 14),
              iconSize: 16,
            ),
      child: Text(label, maxLines: large ? 4 : 1),
    );
  }

  @override
  Widget remove(String label, VoidCallback onPressed) => GlossIconButton.plain(
    icon: const Icon(LucideIcons.x),
    tooltip: label,
    onPressed: onPressed,
  );

  @override
  Widget play(
    StintWords w, {
    required bool playing,
    required VoidCallback onPressed,
  }) => GlossIconButton.plain(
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
      child: GlossSkeleton(width: 240, height: 14),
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
      field: GlossTextField(
        controller: controller,
        focusNode: focusNode,
        hintText: w.assistantHint,
        semanticLabel: w.assistantHint,
        minLines: 1,
        maxLines: 6,
      ),
      act: GlossIconButton(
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
    before: GlossIconButton(
      icon: const Icon(LucideIcons.x),
      tooltip: w.cancel,
      onPressed: onCancel,
    ),
    field: Row(
      spacing: GlossSpacing.medium,
      children: [
        Expanded(child: bars),
        Text(
          length,
          style: quiet(context)
              .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
      ],
    ),
    act: GlossIconButton(
      icon: const Icon(LucideIcons.arrowUp),
      tooltip: w.send,
      onPressed: onSend,
    ),
  );

  // The talk ends where the bar and the foot's hairline begin.
  @override
  EdgeInsets talkPadding(BuildContext context) => EdgeInsets.symmetric(
    horizontal: margin(context),
    vertical: GlossSpacing.large,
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
      const GlossDivider(),
      Padding(
        padding: EdgeInsets.fromLTRB(
          margin(context),
          GlossSpacing.medium,
          margin(context),
          GlossSpacing.small,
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
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: IconTheme.of(context).color ?? GlossTheme.of(context).colors.text,
      borderRadius: BorderRadius.circular(3),
    ),
    child: const SizedBox.square(dimension: 12),
  );
}

/// The field, or what stands in its place, and the button after it.
class _Line extends StatelessWidget {
  const _Line({this.before, required this.field, required this.act});

  final Widget? before;
  final Widget field, act;

  @override
  Widget build(BuildContext context) => Row(
    // The button stays at the foot of a field that grows.
    crossAxisAlignment: before == null
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.center,
    spacing: GlossSpacing.small,
    children: [
      ?before,
      Expanded(child: field),
      // In the middle of one line.
      Padding(
        padding: EdgeInsets.only(bottom: before == null ? 4 : 0),
        child: act,
      ),
    ],
  );
}
