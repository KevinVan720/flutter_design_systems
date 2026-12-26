part of '../stint_minimal.dart';

extension _Assistant on _WorkspaceState {
  Widget assistant() => KeyboardInPage(
    child: MinimalScaffold(
      scroll: c.state != DataState.ready,
      topBar: MinimalAppBar(
        title: w.assistant,
        large: false,
        actions: [
          ListenableBuilder(
            listenable: c.assistant,
            builder: (context, _) => c.assistant.entries.isEmpty
                ? const SizedBox.shrink()
                : MinimalTooltip(
                    message: w.newChat,
                    child: icon(
                      LucideIcons.squarePen,
                      w.newChat,
                      c.assistant.newChat,
                    ),
                  ),
          ),
          commandKey,
        ],
      ),
      body: dataBody(
        () => AssistantPage(model: c, kit: const _MinimalAssistant()),
      ),
    ),
  );
}

/// The Assistant page in Minimal's parts.
class _MinimalAssistant extends AssistantKit {
  const _MinimalAssistant();

  static const _gutter = 18.0;

  @override
  TextStyle body(BuildContext context) => context.minimalTheme.bodyLarge;
  @override
  TextStyle quiet(BuildContext context) => context.minimalTheme.bodySmall
      .copyWith(color: context.minimalTheme.mutedForeground);
  @override
  TextStyle strong(BuildContext context) => context.minimalTheme.h3;
  @override
  TextStyle greeting(BuildContext context) => context.minimalTheme.h1;

  @override
  Widget swap<T>(
    T value,
    RawSwapBuilder<T> builder, {
    AlignmentGeometry at = AlignmentDirectional.topStart,
  }) => MinimalSwap<T>(value: value, builder: builder, alignment: at);

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
    double spacing = 0,
  }) => MinimalAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: builder,
    spacing: spacing,
  );

  @override
  Widget mark(RawWorkState state, {String? label}) =>
      MinimalStatusIcon.work(state, semanticLabel: label);

  @override
  Widget count(int value, String Function(num value) format, TextStyle style) =>
      MinimalCounter(value, format: format, textStyle: style);

  @override
  Widget arriving(
    InlineSpan span, {
    required bool done,
    required bool isNew,
    required TextStyle style,
  }) => MinimalArrivingText.rich(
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
  }) => MinimalFollowEnd(
    keepInView: question,
    alignment: wayAt,
    style: const MinimalStyle(
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: _gutter, vertical: MinimalSpacing.s12),
      ),
    ),
    controller: controller,
    newCount: newCount,
    onFollowingChanged: onFollowing,
    child: child,
  );

  @override
  Widget change(BuildContext context, StintWords w, List<RawCodeLine> lines) =>
      MinimalCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: MinimalStyle(
          textStyle: WidgetStatePropertyAll(context.minimalTheme.body),
        ),
      );

  @override
  Widget sound(
    StintWords w,
    List<double> levels, {
    required Duration position,
    required Duration length,
    required ValueChanged<Duration> onSeek,
  }) => MinimalSoundBars(
    levels: levels,
    position: position,
    duration: length,
    onSeek: onSeek,
    semanticLabel: w.voiceMessage,
  );

  @override
  Widget recording(StintWords w, double level) =>
      MinimalSoundBars.recording(level);

  @override
  Widget said(BuildContext context, String text, {Widget? voice}) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: MinimalSpacing.s4,
    children: [
      if (voice != null)
        MinimalCard(
          padding: const EdgeInsetsDirectional.fromSTEB(
            MinimalSpacing.s4,
            MinimalSpacing.s4,
            MinimalSpacing.s12,
            MinimalSpacing.s4,
          ),
          child: voice,
        ),
      SizedBox(
        width: double.infinity,
        child: MinimalMessageBubble(
          text: text,
          outgoing: true,
          // The answer goes on from it.
          position: RawChatRunPosition.first,
        ),
      ),
    ],
  );

  @override
  Widget fold({
    required Widget title,
    required Widget mark,
    required Widget child,
  }) => MinimalDisclosure(icon: mark, title: title, child: child);

  @override
  Widget card(BuildContext context, Widget child) => MinimalCard(child: child);

  @override
  Widget bars(BuildContext context, StintWords w, List<AssistantBar> bars) =>
      Semantics(
        container: true,
        label: [for (final bar in bars) bar.spoken(w)].join(w.listSeparator),
        excludeSemantics: true,
        child: LayoutBuilder(
          builder: (context, box) {
            final style = context.minimalTheme.caption;
            final slot = box.maxWidth / bars.length - MinimalSpacing.s8;
            final narrow = bars.any(
              (bar) => textWidth(context, bar.label(w), style) > slot,
            );
            // The label says the bars: a Tab stop here would have no name.
            return ExcludeFocus(
              child: MinimalBarChart(
                [for (final bar in bars) bar.value],
                labels: [
                  for (final bar in bars) narrow ? bar.short(w) : bar.label(w),
                ],
                highlight: switch (bars.indexWhere((bar) => bar.now)) {
                  -1 => null,
                  final now => now,
                },
                height: 120,
              ),
            );
          },
        ),
      );

  @override
  Widget figure(BuildContext context, String label, Widget value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: MinimalSpacing.s2,
    children: [
      Text(label, style: quiet(context)),
      value,
    ],
  );

  @override
  TextStyle figureStyle(BuildContext context) => context.minimalTheme.h2;

  @override
  Widget row(
    BuildContext context, {
    required bool first,
    required Widget child,
  }) => DecoratedBox(
    decoration: BoxDecoration(
      border: first ? null : Border(top: context.minimalTheme.rule),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: MinimalSpacing.s8),
      child: child,
    ),
  );

  @override
  Widget button(String label, VoidCallback onPressed, {bool main = false}) =>
      MinimalButton(
        variant: main
            ? MinimalButtonVariant.primary
            : MinimalButtonVariant.secondary,
        onPressed: onPressed,
        child: Text(label),
      );

  @override
  double get quietInset => MinimalSpacing.s12;

  @override
  Widget quietButton(
    String label,
    VoidCallback onPressed, {
    Widget? icon,
    FocusNode? focusNode,
  }) => MinimalButton(
    variant: MinimalButtonVariant.ghost,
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
  }) => large
      ? MinimalCard(
          onPressed: onPressed,
          padding: const EdgeInsets.all(MinimalSpacing.s12),
          child: Row(
            spacing: MinimalSpacing.s12,
            children: [
              MinimalIconTile(Icon(_glyphs[thing])),
              Expanded(
                child: Text(label, style: context.minimalTheme.body.medium),
              ),
            ],
          ),
        )
      : MinimalButton(
          variant: MinimalButtonVariant.secondary,
          size: AssistantPage.onPhone(context)
              ? MinimalButtonSize.large
              : MinimalButtonSize.medium,
          icon: Icon(_glyphs[thing]),
          onPressed: onPressed,
          child: Text(label),
        );

  Widget _icon(IconData glyph, String label, VoidCallback onPressed) =>
      MinimalTooltip(
        message: label,
        child: MinimalIconButton(
          swap<IconData>(
            glyph,
            (context, glyph) => Icon(glyph),
            at: Alignment.center,
          ),
          semanticLabel: label,
          variant: MinimalIconButtonVariant.ghost,
          onPressed: onPressed,
        ),
      );

  @override
  Widget remove(String label, VoidCallback onPressed) =>
      _icon(LucideIcons.x, label, onPressed);

  @override
  Widget play(
    StintWords w, {
    required bool playing,
    required VoidCallback onPressed,
  }) => _icon(
    playing ? LucideIcons.pause : LucideIcons.play,
    playing ? w.pause : w.play,
    onPressed,
  );

  @override
  Widget copyIcon({required bool copied}) =>
      Icon(copied ? LucideIcons.check : LucideIcons.copy);

  @override
  Widget waiting() =>
      const ExcludeSemantics(child: MinimalSkeleton.text(lines: 2));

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
  }) => Localizations.override(
    context: context,
    // Stint's names for its buttons, in English too.
    delegates: [
      MinimalLocalizations.delegateOf(
        _StintControls(RawWidgetsLocalizations.forLocale(w.language.locale), w),
      ),
    ],
    child: MinimalComposer(
      controller: controller,
      focusNode: focusNode,
      hintText: w.assistantHint,
      busy: busy,
      onSend: onSend,
      onStop: onStop,
      onVoice: onVoice,
    ),
  );

  @override
  Widget speaking(
    BuildContext context,
    StintWords w, {
    required Widget bars,
    required String length,
    required VoidCallback onCancel,
    required VoidCallback onSend,
  }) => MinimalCard(
    padding: const EdgeInsets.all(MinimalSpacing.s4),
    child: Row(
      spacing: MinimalSpacing.s8,
      children: [
        _icon(LucideIcons.x, w.cancel, onCancel),
        Expanded(child: bars),
        Text(length, style: context.minimalTheme.mono),
        MinimalComposerAction(semanticLabel: w.send, onPressed: onSend),
      ],
    ),
  );

  @override
  EdgeInsets talkPadding(BuildContext context) => const EdgeInsets.symmetric(
    horizontal: _gutter,
    vertical: MinimalSpacing.s24,
  );

  // The talk ends at a rule over the field, as a page does over its footer.
  @override
  Widget frame(
    BuildContext context, {
    required Widget talk,
    required Widget field,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(child: talk),
      DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: context.minimalTheme.rule),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            _gutter,
            MinimalSpacing.s12,
            _gutter,
            MinimalSpacing.s8,
          ),
          child: field,
        ),
      ),
    ],
  );
}
