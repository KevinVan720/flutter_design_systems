part of '../stint_ledger.dart';

extension _Assistant on _BookState {
  Widget assistant() => AboveKeyboard(
    child: LedgerScreen(
      scrollable: c.state != DataState.ready,
      topBar: ListenableBuilder(
        listenable: c.assistant,
        builder: (context, _) => bar(
          w.assistant,
          slim: true,
          newChat: c.assistant.entries.isEmpty ? null : c.assistant.newChat,
        ),
      ),
      body: load(
        () => LayoutBuilder(
          builder: (_, box) => AssistantPage(
            model: c,
            kit: _LedgerAssistant(room: box.maxWidth),
          ),
        ),
      ),
    ),
  );
}

/// The Assistant page in Ledger's parts: the talk runs down the page's own
/// column from its start line, [room] wide.
class _LedgerAssistant extends AssistantKit {
  const _LedgerAssistant({required this.room});

  final double room;

  // What the column leaves free after it.
  double get _rest => math.max(0, room - AssistantPage.maxWidth);

  EdgeInsetsDirectional _sides({double top = 0, double foot = 0}) =>
      EdgeInsetsDirectional.fromSTEB(0, top, _rest, foot);

  @override
  TextStyle body(BuildContext context) => context.ledgerTheme.body;
  @override
  TextStyle quiet(BuildContext context) =>
      context.ledgerTheme.bodySmall.colored(context.ledgerTheme.textSecondary);
  @override
  TextStyle strong(BuildContext context) => context.ledgerTheme.rowTitle;
  @override
  TextStyle greeting(BuildContext context) => context.ledgerTheme.sheetTitle;

  @override
  Widget swap<T>(
    T value,
    RawSwapBuilder<T> builder, {
    AlignmentGeometry at = AlignmentDirectional.topStart,
  }) => LedgerSwap<T>(value: value, builder: builder, alignment: at);

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
    double spacing = 0,
  }) => LedgerAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: builder,
    spacing: spacing,
  );

  @override
  Widget mark(RawWorkState state, {String? label}) =>
      LedgerWorkMark(state: state, semanticLabel: label);

  @override
  Widget count(int value, String Function(num value) format, TextStyle style) =>
      LedgerCounter(value, format: format, style: style);

  @override
  Widget arriving(
    InlineSpan span, {
    required bool done,
    required bool isNew,
    required TextStyle style,
  }) =>
      LedgerArrivingText.rich(span, done: done, isNew: isNew, textStyle: style);

  @override
  Widget follow(
    StintWords w, {
    required GlobalKey? question,
    required AlignmentGeometry wayAt,
    required ScrollController controller,
    required int newCount,
    required ValueChanged<bool> onFollowing,
    required Widget child,
  }) => LedgerFollowEnd(
    keepInView: question,
    alignment: wayAt,
    // On the column's edges, not on those of the room beside it.
    style: LedgerStyle(padding: WidgetStatePropertyAll(_sides(foot: 16))),
    controller: controller,
    newCount: newCount,
    onFollowingChanged: onFollowing,
    child: child,
  );

  @override
  Widget change(BuildContext context, StintWords w, List<RawCodeLine> lines) =>
      LedgerCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: LedgerStyle(textStyle: WidgetStatePropertyAll(body(context))),
      );

  @override
  Widget sound(
    StintWords w,
    List<double> levels, {
    required Duration position,
    required Duration length,
    required ValueChanged<Duration> onSeek,
  }) => LedgerSoundBars(
    levels: levels,
    position: position,
    duration: length,
    onSeek: onSeek,
    semanticLabel: w.voiceMessage,
  );

  @override
  Widget recording(StintWords w, double level) =>
      LedgerSoundBars.recording(level);

  @override
  Widget said(BuildContext context, String text, {Widget? voice}) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: 8,
    children: [
      if (voice != null)
        LedgerSlip(
          padding: const EdgeInsetsDirectional.fromSTEB(8, 4, 16, 4),
          child: voice,
        ),
      SizedBox(
        width: double.infinity,
        child: LedgerMessageBubble(
          outgoing: true,
          // The answer goes on from it.
          position: RawChatRunPosition.first,
          text: text,
        ),
      ),
    ],
  );

  @override
  Widget fold({
    required Widget title,
    required Widget mark,
    required Widget child,
  }) => LedgerDisclosure(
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
  Widget card(BuildContext context, Widget child) =>
      LedgerSlip(padding: const EdgeInsets.all(18), child: child);

  @override
  Widget bars(BuildContext context, StintWords w, List<AssistantBar> bars) =>
      _CardBars(w: w, bars: bars);

  @override
  Widget figure(BuildContext context, String label, Widget value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: 4,
    children: [
      Text(label, style: quiet(context)),
      value,
    ],
  );

  @override
  TextStyle figureStyle(BuildContext context) =>
      context.ledgerTheme.figureSmall;

  @override
  Widget row(
    BuildContext context, {
    required bool first,
    required Widget child,
  }) => DecoratedBox(
    decoration: BoxDecoration(
      border: first
          ? null
          : Border(top: BorderSide(color: context.ledgerTheme.hairline)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: child,
    ),
  );

  @override
  Widget button(String label, VoidCallback onPressed, {bool main = false}) =>
      main
      ? LedgerButton.filled(
          Text(label),
          size: LedgerButtonSize.medium,
          onPressed: onPressed,
        )
      : LedgerButton(
          Text(label),
          size: LedgerButtonSize.medium,
          onPressed: onPressed,
        );

  @override
  double get quietInset => 12;

  @override
  Widget quietButton(
    String label,
    VoidCallback onPressed, {
    Widget? icon,
    FocusNode? focusNode,
  }) => LedgerButton.text(
    Text(label),
    icon: icon,
    size: LedgerButtonSize.small,
    focusNode: focusNode,
    onPressed: onPressed,
  );

  static const _glyphs = {
    AssistantThing.week: LucideIcons.chartColumn,
    AssistantThing.monday: LucideIcons.calendarPlus,
    AssistantThing.brief: LucideIcons.scissors,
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
    final ink = context.ledgerTheme;
    if (!large) {
      return LedgerButton(
        Text(label),
        icon: Icon(_glyphs[thing]),
        size: AssistantPage.onPhone(context)
            ? LedgerButtonSize.medium
            : LedgerButtonSize.small,
        onPressed: onPressed,
      );
    }
    // A slip to press, as the rows of a page are.
    return LedgerSlip(
      padding: EdgeInsets.zero,
      child: LedgerPressable(
        role: LedgerPressRole.button,
        borderRadius: _PressRow._corners(ink),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            spacing: 12,
            children: [
              Icon(_glyphs[thing], size: 20, color: ink.accentText),
              Expanded(child: Text(label, style: ink.rowTitle)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _icon(IconData glyph, String label, VoidCallback onPressed) =>
      LedgerTooltip(
        message: label,
        child: LedgerIconButton(
          swap<IconData>(
            glyph,
            (context, glyph) => Icon(glyph),
            at: Alignment.center,
          ),
          semanticLabel: label,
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
  Widget waiting() => const ExcludeSemantics(child: LedgerSkeleton(lines: 2));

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
  }) => LedgerComposer(
    controller: controller,
    focusNode: focusNode,
    hintText: w.assistantHint,
    semanticLabel: w.assistantHint,
    sendLabel: w.send,
    sending: busy,
    onStopPressed: onStop,
    onVoicePressed: onVoice,
    onSubmitted: () {
      final words = controller.text.trim();
      if (busy || words.isEmpty) return;
      controller.clear();
      onSend(words);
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
  }) => LedgerSlip(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    child: Row(
      spacing: 8,
      children: [
        _icon(LucideIcons.x, w.cancel, onCancel),
        Expanded(child: bars),
        Text(length, style: context.ledgerTheme.meta),
        _icon(LucideIcons.arrowUp, w.send, onSend),
      ],
    ),
  );

  @override
  EdgeInsets talkPadding(BuildContext context) => _sides(
    top: 8 + _toBar(context),
    foot: 24,
  ).resolve(Directionality.of(context));

  // What a phone's page leaves free under its bar: the talk goes up to the
  // bar's own line there.
  double _toBar(BuildContext context) =>
      AssistantPage.onPhone(context) ? LedgerChromeMetrics.firstSectionGap : 0;

  // The talk ends at a hairline over the field, as a page does over its foot.
  @override
  Widget frame(
    BuildContext context, {
    required Widget talk,
    required Widget field,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: AssistantPage.onPhone(context)
            ? LayoutBuilder(
                builder: (context, box) {
                  final height = box.maxHeight + _toBar(context);
                  return OverflowBox(
                    alignment: Alignment.bottomCenter,
                    minHeight: height,
                    maxHeight: height,
                    child: talk,
                  );
                },
              )
            : TalkRule(color: context.ledgerTheme.hairline, talk: talk),
      ),
      DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: context.ledgerTheme.hairline)),
        ),
        child: Padding(padding: _sides(top: 12, foot: 4), child: field),
      ),
    ],
  );
}

/// A card's bars, as Today's week: hatched columns on the floor's rule.
class _CardBars extends StatelessWidget {
  const _CardBars({required this.w, required this.bars});

  final StintWords w;
  final List<AssistantBar> bars;

  static const _height = 88.0;

  @override
  Widget build(BuildContext context) {
    final ink = context.ledgerTheme;
    final meta = w.arabic ? ink.meta.copyWith(letterSpacing: 0) : ink.meta;
    final top = bars.fold<double>(1, (top, bar) => math.max(top, bar.value));
    return Semantics(
      container: true,
      label: [for (final bar in bars) bar.spoken(w)].join(w.listSeparator),
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, box) {
          final slot = box.maxWidth / bars.length;
          final width = math.min(30.0, slot * .56);
          final narrow = bars.any(
            (bar) => textWidth(context, bar.label(w), meta) > slot - 8,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: _height,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final bar in bars)
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: bar.value / top),
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : LedgerMotion.of(context).baseDuration * 2,
                            curve: LedgerMotion.of(context).baseCurve,
                            builder: (context, share, _) => bar.value == 0
                                ? SizedBox(
                                    width: width,
                                    height: 2,
                                    child: ColoredBox(color: ink.textSecondary),
                                  )
                                : CustomPaint(
                                    size: Size(
                                      width,
                                      math.max(4, _height * share),
                                    ),
                                    painter: _Hatch(
                                      edge: ink.textPrimary,
                                      hatch: bar.now
                                          ? ink.textPrimary
                                          : ink.textSecondary,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Container(height: 1, color: ink.headRule),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final bar in bars)
                    Expanded(
                      child: Text(
                        narrow ? bar.short(w) : bar.label(w),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        style: bar.now
                            ? meta.colored(ink.textPrimary).medium
                            : meta,
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
