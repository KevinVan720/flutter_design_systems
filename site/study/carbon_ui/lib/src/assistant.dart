part of '../stint_carbon.dart';

extension _Assistant on _WorkspaceState {
  Widget assistant() => KeyboardInPage(
    child: CarbonScreen(
      scroll: c.state != DataState.ready,
      maxWidth: _measure,
      // The talk goes up to the bar's own line.
      style: c.state == DataState.ready
          ? CarbonStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsets.symmetric(
                  horizontal: CarbonSpacing.pageMargin(
                    MediaQuery.sizeOf(context).width,
                  ),
                ),
              ),
            )
          : null,
      topBar: CarbonAppBar(
        title: Text(w.assistant),
        actions: [
          ListenableBuilder(
            listenable: c.assistant,
            builder: (context, _) => c.assistant.entries.isEmpty
                ? const SizedBox.shrink()
                : glyphKey(CarbonIcons.edit, w.newChat, c.assistant.newChat),
          ),
          command,
        ],
      ),
      body: dataBody(
        () => LayoutBuilder(
          builder: (_, box) => AssistantPage(
            model: c,
            kit: _CarbonAssistant(room: box.maxWidth),
          ),
        ),
      ),
    ),
  );
}

/// The Assistant page in Carbon's parts: the talk runs down from the page's
/// start line, as every page here does, [room] wide.
class _CarbonAssistant extends AssistantKit {
  const _CarbonAssistant({required this.room});

  final double room;

  // What the column leaves free after it.
  double get _rest => max(0, room - AssistantPage.maxWidth);

  EdgeInsetsDirectional _sides({double top = 0, double foot = 0}) =>
      EdgeInsetsDirectional.fromSTEB(0, top, _rest, foot);

  static CarbonTextTheme _type(BuildContext context) =>
      CarbonTheme.of(context).textTheme;
  static CarbonColors _colors(BuildContext context) =>
      CarbonTheme.of(context).colors;

  @override
  TextStyle body(BuildContext context) => _type(context).body01;
  @override
  TextStyle quiet(BuildContext context) =>
      _type(context).label01.copyWith(color: _colors(context).textSecondary);
  @override
  TextStyle strong(BuildContext context) => _type(context).heading01;
  @override
  TextStyle greeting(BuildContext context) => _type(context).heading03;

  @override
  Widget swap<T>(
    T value,
    RawSwapBuilder<T> builder, {
    AlignmentGeometry at = AlignmentDirectional.topStart,
  }) => CarbonSwap<T>(value: value, builder: builder, alignment: at);

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
    double spacing = 0,
  }) => CarbonAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: builder,
    spacing: spacing,
  );

  @override
  Widget mark(RawWorkState state, {String? label}) =>
      CarbonWorkMark(state: state, size: 16, semanticLabel: label);

  @override
  Widget count(int value, String Function(num value) format, TextStyle style) =>
      CarbonCounter(value: value, format: format, textStyle: style);

  @override
  Widget arriving(
    InlineSpan span, {
    required bool done,
    required bool isNew,
    required TextStyle style,
  }) =>
      CarbonArrivingText.rich(span, done: done, isNew: isNew, textStyle: style);

  @override
  Widget follow(
    StintWords w, {
    required GlobalKey? question,
    required AlignmentGeometry wayAt,
    required ScrollController controller,
    required int newCount,
    required ValueChanged<bool> onFollowing,
    required Widget child,
  }) => CarbonFollowEnd(
    keepInView: question,
    alignment: wayAt,
    // On the column's edges, not on those of the room beside it.
    style: CarbonStyle(
      padding: WidgetStatePropertyAll(_sides(foot: CarbonSpacing.spacing05)),
    ),
    controller: controller,
    newCount: newCount,
    onFollowingChanged: onFollowing,
    child: child,
  );

  @override
  Widget change(BuildContext context, StintWords w, List<RawCodeLine> lines) =>
      CarbonCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: CarbonStyle(textStyle: WidgetStatePropertyAll(body(context))),
      );

  @override
  Widget sound(
    StintWords w,
    List<double> levels, {
    required Duration position,
    required Duration length,
    required ValueChanged<Duration> onSeek,
  }) => CarbonSoundBars(
    levels: levels,
    position: position,
    duration: length,
    onSeek: onSeek,
    semanticLabel: w.voiceMessage,
  );

  @override
  Widget recording(StintWords w, double level) =>
      CarbonSoundBars.recording(level);

  @override
  Widget said(BuildContext context, String text, {Widget? voice}) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: CarbonSpacing.spacing03,
    children: [
      if (voice != null)
        CarbonCard(
          padding: const EdgeInsetsDirectional.only(
            end: CarbonSpacing.spacing05,
          ),
          child: voice,
        ),
      SizedBox(
        width: double.infinity,
        child: CarbonMessageBubble(
          side: RawChatSide.outgoing,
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
  }) => CarbonDisclosure(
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
  Widget card(BuildContext context, Widget child) => CarbonCard(child: child);

  @override
  Widget bars(BuildContext context, StintWords w, List<AssistantBar> bars) =>
      _CardBars(w: w, bars: bars);

  @override
  Widget figure(BuildContext context, String label, Widget value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: CarbonSpacing.spacing02,
    children: [
      Text(label, style: quiet(context)),
      value,
    ],
  );

  @override
  TextStyle figureStyle(BuildContext context) => _type(context).heading03;

  @override
  Widget row(
    BuildContext context, {
    required bool first,
    required Widget child,
  }) => DecoratedBox(
    decoration: BoxDecoration(
      border: first
          ? null
          : Border(top: BorderSide(color: _colors(context).borderSubtle01)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: CarbonSpacing.spacing03),
      child: child,
    ),
  );

  @override
  Widget button(String label, VoidCallback onPressed, {bool main = false}) =>
      main
      ? CarbonButton.primary(onPressed: onPressed, child: Text(label))
      : CarbonButton.tertiary(onPressed: onPressed, child: Text(label));

  @override
  double get quietInset => CarbonSpacing.spacing05;

  @override
  Widget quietButton(
    String label,
    VoidCallback onPressed, {
    Widget? icon,
    FocusNode? focusNode,
  }) => CarbonButton.text(
    icon: icon,
    small: true,
    focusNode: focusNode,
    onPressed: onPressed,
    child: Text(label),
  );

  static const _glyphs = {
    AssistantThing.week: CarbonIcons.chartColumn,
    AssistantThing.monday: CarbonIcons.calendar,
    AssistantThing.brief: CarbonIcons.document,
    AssistantThing.reminder: CarbonIcons.notification,
  };

  @override
  Widget offer(
    BuildContext context,
    AssistantThing thing,
    String label,
    VoidCallback onPressed, {
    required bool large,
  }) => large
      ? CarbonCard(
          onTap: onPressed,
          semanticLabel: label,
          child: Row(
            spacing: CarbonSpacing.spacing05,
            children: [
              Icon(_glyphs[thing], size: 20),
              Expanded(child: Text(label, style: _type(context).bodyCompact01)),
            ],
          ),
        )
      : CarbonButton.tertiary(
          small: true,
          icon: Icon(_glyphs[thing]),
          style: AssistantPage.onPhone(context)
              ? const CarbonStyle(
                  minimumSize: WidgetStatePropertyAll(Size(0, 40)),
                )
              : null,
          onPressed: onPressed,
          child: Text(label),
        );

  Widget _icon(IconData glyph, String label, VoidCallback onPressed) =>
      CarbonTooltip(
        message: label,
        child: CarbonIconButton(
          icon: swap<IconData>(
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
      _icon(CarbonIcons.close, label, onPressed);

  @override
  Widget play(
    StintWords w, {
    required bool playing,
    required VoidCallback onPressed,
  }) => _icon(
    playing ? CarbonIcons.pause : CarbonIcons.play,
    playing ? w.pause : w.play,
    onPressed,
  );

  @override
  Widget copyIcon({required bool copied}) =>
      Icon(copied ? CarbonIcons.checkmark : CarbonIcons.copy);

  @override
  Widget waiting() => const ExcludeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CarbonSpacing.spacing03,
      children: [
        CarbonSkeleton(height: 16),
        FractionallySizedBox(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: .6,
          child: CarbonSkeleton(height: 16),
        ),
      ],
    ),
  );

  // Carbon has no composer: a field, and one key beside it that sends, stops
  // or listens.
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
        ? (w.stopTimer, CarbonIcons.close, onStop)
        : words.isEmpty
        ? (w.speak, CarbonIcons.microphone, onVoice)
        : (
            w.send,
            CarbonIcons.send,
            () {
              controller.clear();
              onSend(words);
            },
          );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: CarbonSpacing.spacing03,
      children: [
        Expanded(
          child: CarbonTextField(
            controller: controller,
            focusNode: focusNode,
            hintText: w.assistantHint,
            semanticLabel: w.assistantHint,
            minLines: 1,
            maxLines: 6,
          ),
        ),
        _icon(glyph, label, act),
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
  }) => ColoredBox(
    color: _colors(context).field01,
    child: Row(
      spacing: CarbonSpacing.spacing03,
      children: [
        _icon(CarbonIcons.close, w.cancel, onCancel),
        Expanded(child: bars),
        Text(length, style: quiet(context).tabular),
        _icon(CarbonIcons.send, w.send, onSend),
      ],
    ),
  );

  @override
  EdgeInsets talkPadding(BuildContext context) => _sides(
    top: CarbonSpacing.spacing07,
    foot: CarbonSpacing.spacing06,
  ).resolve(Directionality.of(context));

  // The talk is cut at the bar and at the field: Carbon ends a list there.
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
        padding: _sides(
          top: CarbonSpacing.spacing04,
          foot: CarbonSpacing.spacing03,
        ),
        child: field,
      ),
    ],
  );
}

/// A card's bars, as Today's week draws its days.
class _CardBars extends StatelessWidget {
  const _CardBars({required this.w, required this.bars});

  final StintWords w;
  final List<AssistantBar> bars;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final style = theme.textTheme.label01.copyWith(letterSpacing: 0);
    final top = bars.fold<double>(1, (top, bar) => max(top, bar.value));
    return Semantics(
      container: true,
      label: [for (final bar in bars) bar.spoken(w)].join(w.listSeparator),
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, box) {
          final slot = box.maxWidth / bars.length;
          final narrow = bars.any(
            (bar) =>
                textWidth(context, bar.label(w), style) >
                slot - CarbonSpacing.spacing03,
          );
          return Row(
            children: [
              for (final bar in bars)
                Expanded(
                  child: Column(
                    spacing: CarbonSpacing.spacing03,
                    children: [
                      SizedBox(
                        height: 88,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: bar.value / top),
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 240),
                          curve: Curves.easeOut,
                          builder: (context, share, _) =>
                              _DaySlot(share: share, today: bar.now),
                        ),
                      ),
                      Text(
                        narrow ? bar.short(w) : bar.label(w),
                        maxLines: 1,
                        style: style.copyWith(
                          color: bar.now
                              ? theme.colors.textPrimary
                              : theme.colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
