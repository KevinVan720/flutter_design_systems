part of '../stint_material_expressive.dart';

extension _Assistant on _WorkspaceState {
  Widget assistant() => AboveKeyboard(
    child: _Page(
      scroll: c.state != DataState.ready,
      topBar: ExpressiveAppBar(
        title: Text(w.assistant),
        actions: [
          ListenableBuilder(
            listenable: c.assistant,
            builder: (context, _) => c.assistant.entries.isEmpty
                ? const SizedBox.shrink()
                : icon(ExpressiveSymbols.edit, w.newChat, c.assistant.newChat),
          ),
          commandKey,
        ],
      ),
      body: data(
        () => AssistantPage(model: c, kit: const _ExpressiveAssistant()),
      ),
    ),
  );
}

/// The Assistant page in Material 3 Expressive's parts.
class _ExpressiveAssistant extends AssistantKit {
  const _ExpressiveAssistant();

  @override
  TextStyle body(BuildContext context) => context.expressiveTheme.type.bodyLarge
      .copyWith(color: context.expressiveTheme.colors.onSurface);
  @override
  TextStyle quiet(BuildContext context) => context
      .expressiveTheme
      .type
      .bodySmall
      .copyWith(color: context.expressiveTheme.colors.onSurfaceVariant);
  @override
  TextStyle strong(BuildContext context) => context
      .expressiveTheme
      .type
      .titleMediumEmphasized
      .copyWith(color: context.expressiveTheme.colors.onSurface);
  @override
  TextStyle greeting(BuildContext context) => context
      .expressiveTheme
      .type
      .headlineSmallEmphasized
      .copyWith(color: context.expressiveTheme.colors.onSurface);

  @override
  Widget swap<T>(
    T value,
    RawSwapBuilder<T> builder, {
    AlignmentGeometry at = AlignmentDirectional.topStart,
  }) => ExpressiveSwap<T>(value: value, builder: builder, alignment: at);

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
    double spacing = 0,
  }) => ExpressiveAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: builder,
    spacing: spacing,
  );

  @override
  Widget mark(RawWorkState state, {String? label}) =>
      ExpressiveWorkMark(state: state, semanticLabel: label);

  @override
  Widget count(int value, String Function(num value) format, TextStyle style) =>
      ExpressiveCounter(value, format: format, style: style);

  @override
  Widget arriving(
    InlineSpan span, {
    required bool done,
    required bool isNew,
    required TextStyle style,
  }) => ExpressiveArrivingText.rich(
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
  }) => ExpressiveFollowEnd(
    keepInView: question,
    alignment: wayAt,
    // On the page's own margin.
    style: ExpressiveComponentThemeData(
      padding: WidgetStatePropertyAll(
        wayIn.copyWith(bottom: ExpressiveSpacing.s16),
      ),
    ),
    controller: controller,
    newCount: newCount,
    onFollowingChanged: onFollowing,
    child: child,
  );

  @override
  Widget change(BuildContext context, StintWords w, List<RawCodeLine> lines) =>
      ExpressiveCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: ExpressiveComponentThemeData(
          textStyle: WidgetStatePropertyAll(
            context.expressiveTheme.type.bodyMedium,
          ),
        ),
      );

  @override
  Widget sound(
    StintWords w,
    List<double> levels, {
    required Duration position,
    required Duration length,
    required ValueChanged<Duration> onSeek,
  }) => ExpressiveSoundBars(
    levels: levels,
    position: position,
    duration: length,
    onSeek: onSeek,
    semanticLabel: w.voiceMessage,
  );

  @override
  Widget recording(StintWords w, double level) =>
      ExpressiveSoundBars.recording(level);

  @override
  Widget said(BuildContext context, String text, {Widget? voice}) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: ExpressiveSpacing.s8,
    children: [
      if (voice != null)
        ExpressiveCard(
          padding: const EdgeInsetsDirectional.fromSTEB(
            ExpressiveSpacing.s8,
            ExpressiveSpacing.s4,
            ExpressiveSpacing.s16,
            ExpressiveSpacing.s4,
          ),
          child: voice,
        ),
      SizedBox(
        width: double.infinity,
        child: ExpressiveMessageBubble(
          side: ExpressiveMessageSide.outgoing,
          // The answer goes on from it.
          position: ExpressiveMessagePosition.first,
          text: Text(text),
        ),
      ),
    ],
  );

  @override
  Widget fold({
    required Widget title,
    required Widget mark,
    required Widget child,
  }) => ExpressiveDisclosure(leading: mark, title: title, child: child);

  // On Today's container, which the pale buttons stand out from.
  static ExpressiveComponentThemeData _ground(BuildContext context) =>
      ExpressiveComponentThemeData(
        backgroundColor: WidgetStatePropertyAll(
          context.expressiveTheme.colors.surfaceContainer,
        ),
      );

  @override
  Widget card(BuildContext context, Widget child) => ExpressiveCard(
    style: _ground(context),
    padding: const EdgeInsets.all(ExpressiveSpacing.s16),
    child: child,
  );

  @override
  Widget bars(BuildContext context, StintWords w, List<AssistantBar> bars) =>
      LayoutBuilder(
        builder: (context, box) {
          final style = context.expressiveTheme.type.labelSmall;
          final slot = box.maxWidth / bars.length - ExpressiveSpacing.s8;
          final narrow = bars.any(
            (bar) => textWidth(context, bar.label(w), style) > slot,
          );
          return ExpressiveBarChart(
            points: [
              for (final bar in bars)
                ExpressiveChartPoint(
                  narrow ? bar.short(w) : bar.label(w),
                  bar.value,
                ),
            ],
            highlight: switch (bars.indexWhere((bar) => bar.now)) {
              -1 => null,
              final now => now,
            },
            aspectRatio: box.maxWidth / 120,
            // The figures under the bars say it; pointing at a bar adds
            // nothing.
            interaction: RawChartInteraction.hoverOnly,
            semanticLabel: [for (final bar in bars) bar.spoken(w)]
                .join(w.listSeparator),
          );
        },
      );

  @override
  Widget figure(BuildContext context, String label, Widget value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: ExpressiveSpacing.s2,
    children: [
      Text(label, style: quiet(context)),
      value,
    ],
  );

  @override
  TextStyle figureStyle(BuildContext context) => context
      .expressiveTheme
      .type
      .titleLargeEmphasized
      .copyWith(color: context.expressiveTheme.colors.onSurface);

  // Rows of a card stand apart by their room, not by a line.
  @override
  Widget row(
    BuildContext context, {
    required bool first,
    required Widget child,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: ExpressiveSpacing.s6),
    child: child,
  );

  @override
  Widget button(String label, VoidCallback onPressed, {bool main = false}) =>
      main
      ? ExpressiveFilledButton(onPressed: onPressed, child: Text(label))
      : ExpressiveFilledButton.tonal(onPressed: onPressed, child: Text(label));

  @override
  double get quietInset => ExpressiveSpacing.s16;

  @override
  Widget quietButton(
    String label,
    VoidCallback onPressed, {
    Widget? icon,
    FocusNode? focusNode,
  }) => ExpressiveTextButton(
    icon: icon,
    focusNode: focusNode,
    onPressed: onPressed,
    child: Text(label),
  );

  static const _glyphs = {
    AssistantThing.week: ExpressiveSymbols.insights,
    AssistantThing.monday: ExpressiveSymbols.calendarToday,
    AssistantThing.brief: ExpressiveSymbols.compress,
    AssistantThing.reminder: ExpressiveSymbols.notifications,
  };

  @override
  Widget offer(
    BuildContext context,
    AssistantThing thing,
    String label,
    VoidCallback onPressed, {
    required bool large,
  }) => large
      ? ExpressiveCard(
          style: _ground(context),
          onPressed: onPressed,
          padding: const EdgeInsets.all(ExpressiveSpacing.s16),
          child: Row(
            spacing: ExpressiveSpacing.s12,
            children: [
              _Mark(
                size: 36,
                color: context.expressiveTheme.colors.secondaryContainer,
                child: ExpressiveIcon(
                  _glyphs[thing]!,
                  color: context.expressiveTheme.colors.onSecondaryContainer,
                  size: 20,
                ),
              ),
              Expanded(
                child: Text(
                  label,
                  style: context.expressiveTheme.type.titleSmall.copyWith(
                    color: context.expressiveTheme.colors.onSurface,
                  ),
                ),
              ),
            ],
          ),
        )
      : ExpressiveChip.suggestion(
          Text(label),
          icon: Icon(_glyphs[thing]),
          onPressed: onPressed,
        );

  Widget _icon(
    IconData glyph,
    String label,
    VoidCallback onPressed, {
    bool filled = false,
  }) {
    final mark = swap<IconData>(
      glyph,
      (context, glyph) => Icon(glyph),
      at: Alignment.center,
    );
    return ExpressiveTooltip.plain(
      message: Text(label),
      child: filled
          ? ExpressiveIconButton.filled(
              mark,
              semanticLabel: label,
              onPressed: onPressed,
            )
          : ExpressiveIconButton(
              mark,
              semanticLabel: label,
              onPressed: onPressed,
            ),
    );
  }

  @override
  Widget remove(String label, VoidCallback onPressed) =>
      _icon(ExpressiveSymbols.close, label, onPressed);

  @override
  Widget play(
    StintWords w, {
    required bool playing,
    required VoidCallback onPressed,
  }) => _icon(
    playing ? ExpressiveSymbols.pause : ExpressiveSymbols.playArrow,
    playing ? w.pause : w.play,
    onPressed,
  );

  @override
  Widget copyIcon({required bool copied}) =>
      Icon(copied ? ExpressiveSymbols.check : ExpressiveSymbols.contentCopy);

  @override
  Widget waiting() =>
      const ExcludeSemantics(child: ExpressiveSkeleton.text(lines: 2));

  // Material has no composer: a round field, and one button beside it that
  // sends, stops or listens.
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
    final (label, glyph, act) = busy
        ? (w.stopTimer, ExpressiveSymbols.stop, onStop)
        : words.isEmpty
        ? (w.speak, ExpressiveSymbols.mic, onVoice)
        : (
            w.send,
            ExpressiveSymbols.arrowUpward,
            () {
              controller.clear();
              onSend(words);
            },
          );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: ExpressiveSpacing.s8,
      children: [
        Expanded(
          child: ExpressiveTextArea(
            controller: controller,
            focusNode: focusNode,
            rounded: true,
            tonal: true,
            hintText: w.assistantHint,
            semanticLabel: w.assistantHint,
            minLines: 1,
            maxLines: 6,
          ),
        ),
        // On the middle of the field's one line, 56 high.
        SizedBox(
          height: 56,
          child: Center(child: _icon(glyph, label, act, filled: true)),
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
    spacing: ExpressiveSpacing.s8,
    children: [
      Expanded(
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            color: context.expressiveTheme.colors.surfaceContainerHighest,
          ),
          padding: const EdgeInsetsDirectional.only(
            start: ExpressiveSpacing.s4,
            end: ExpressiveSpacing.s16,
          ),
          child: Row(
            spacing: ExpressiveSpacing.s8,
            children: [
              _icon(ExpressiveSymbols.close, w.cancel, onCancel),
              Expanded(child: bars),
              Text(
                length,
                style: quiet(
                  context,
                ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ],
          ),
        ),
      ),
      _icon(ExpressiveSymbols.arrowUpward, w.send, onSend, filled: true),
    ],
  );

  @override
  EdgeInsets talkPadding(BuildContext context) => const EdgeInsets.symmetric(
    horizontal: ExpressiveSpacing.s16,
    vertical: ExpressiveSpacing.s24,
  );

  // The talk is cut at the field, as a list is at a docked bar.
  @override
  Widget frame(
    BuildContext context, {
    required Widget talk,
    required Widget field,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(child: talk),
      Padding(
        padding: const EdgeInsets.fromLTRB(
          ExpressiveSpacing.s16,
          ExpressiveSpacing.s8,
          ExpressiveSpacing.s16,
          0,
        ),
        child: field,
      ),
    ],
  );
}
