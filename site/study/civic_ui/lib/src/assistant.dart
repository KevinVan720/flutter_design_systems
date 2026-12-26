part of '../stint_civic.dart';

extension _Assistant on _ServiceState {
  Widget assistantPage() {
    if (c.state != DataState.ready) {
      return CivicPageBody(
        title: Text(w.assistant),
        children: [load(() => const SizedBox.shrink())],
      );
    }
    final width = MediaQuery.sizeOf(context).width;
    return AboveKeyboard(
      child: Builder(
        builder: (context) {
          final start = CivicFrameScope.besideNavigationOf(context)
              ? CivicLayout.marginFor(width)
              : CivicLayout.frameInset(
                  width,
                  frame: CivicFrameScope.pageWidthOf(context),
                );
          final end = CivicFrameScope.endOf(context, width);
          return LayoutBuilder(
            builder: (context, page) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // In a low window with large text the title scrolls, and
                // leaves the talk its part.
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: page.maxHeight * 0.5),
                  child: SingleChildScrollView(
                    primary: false,
                    padding: EdgeInsetsDirectional.fromSTEB(
                      start,
                      CivicSpacing.s32,
                      end,
                      CivicSpacing.s16,
                    ),
                    child: Wrap(
                      spacing: CivicSpacing.s24,
                      runSpacing: CivicSpacing.s8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Semantics(
                          container: true,
                          header: true,
                          namesRoute: true,
                          child: Text(
                            w.assistant,
                            style: context.civicText.headingXL,
                          ),
                        ),
                        ListenableBuilder(
                          listenable: c.assistant,
                          builder: (context, _) => c.assistant.entries.isEmpty
                              ? const SizedBox.shrink()
                              : CivicLink(
                                  onPressed: c.assistant.newChat,
                                  child: Text(w.newChat),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) => AssistantPage(
                      model: c,
                      kit: _CivicAssistant(
                        room: box.maxWidth,
                        start: start,
                        end: end,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// The Assistant page in Civic's parts: the talk runs down from the line the
/// page's heading starts on, [room] wide with [start] and [end] left free.
class _CivicAssistant extends AssistantKit {
  const _CivicAssistant({
    required this.room,
    required this.start,
    required this.end,
  });

  final double room, start, end;

  // What the column leaves free after it.
  double get _rest => math.max(0, room - start - end - AssistantPage.maxWidth);

  EdgeInsetsDirectional _sides({double top = 0, double foot = 0}) =>
      EdgeInsetsDirectional.fromSTEB(start, top, end + _rest, foot);

  @override
  TextStyle body(BuildContext context) => context.civicText.body;
  @override
  TextStyle quiet(BuildContext context) => context.civicText.bodySmall.copyWith(
    color: context.civicTheme.textSecondary,
  );
  @override
  TextStyle strong(BuildContext context) => context.civicText.headingS;
  @override
  TextStyle greeting(BuildContext context) => context.civicText.headingM;

  @override
  Widget swap<T>(
    T value,
    RawSwapBuilder<T> builder, {
    AlignmentGeometry at = AlignmentDirectional.topStart,
  }) => CivicSwap<T>(value: value, builder: builder, alignment: at);

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
    double spacing = 0,
  }) => CivicAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: builder,
    spacing: spacing,
  );

  @override
  Widget mark(RawWorkState state, {String? label}) =>
      CivicWorkMark(state: state, semanticLabel: label);

  @override
  Widget count(int value, String Function(num value) format, TextStyle style) =>
      CivicCounter(value: value, format: format, textStyle: style);

  @override
  Widget arriving(
    InlineSpan span, {
    required bool done,
    required bool isNew,
    required TextStyle style,
  }) =>
      CivicArrivingText.rich(span, done: done, isNew: isNew, textStyle: style);

  @override
  Widget follow(
    StintWords w, {
    required GlobalKey? question,
    required AlignmentGeometry wayAt,
    required ScrollController controller,
    required int newCount,
    required ValueChanged<bool> onFollowing,
    required Widget child,
  }) => CivicFollowEnd(
    keepInView: question,
    alignment: wayAt,
    // On the column's edges, not on those of the room beside it.
    style: CivicStyle(
      padding: WidgetStatePropertyAll(_sides(foot: CivicSpacing.s16)),
    ),
    controller: controller,
    newCount: newCount,
    onFollowingChanged: onFollowing,
    child: child,
  );

  @override
  Widget change(BuildContext context, StintWords w, List<RawCodeLine> lines) =>
      CivicCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: CivicStyle(textStyle: WidgetStatePropertyAll(body(context))),
      );

  @override
  Widget sound(
    StintWords w,
    List<double> levels, {
    required Duration position,
    required Duration length,
    required ValueChanged<Duration> onSeek,
  }) => CivicSoundBars(
    levels: levels,
    position: position,
    duration: length,
    onSeek: onSeek,
    semanticLabel: w.voiceMessage,
  );

  @override
  Widget recording(StintWords w, double level) =>
      CivicSoundBars.recording(level);

  @override
  Widget said(BuildContext context, String text, {Widget? voice}) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: CivicSpacing.s8,
    children: [
      ?voice,
      SizedBox(
        width: double.infinity,
        child: CivicMessageBubble(
          side: RawChatSide.outgoing,
          // The answer goes on from it.
          position: RawChatRunPosition.first,
          text: text,
        ),
      ),
    ],
  );

  // The mark stands before the fold's own words, not under their line.
  @override
  Widget fold({
    required Widget title,
    required Widget mark,
    required Widget child,
  }) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: beside,
    children: [
      // In the middle of the title's first line.
      Builder(
        builder: (context) {
          final line = body(context);
          return SizedBox(
            height:
                MediaQuery.textScalerOf(context).scale(line.fontSize!) *
                line.height!,
            child: Center(child: mark),
          );
        },
      ),
      Expanded(
        child: CivicDetails(title: title, child: child),
      ),
    ],
  );

  @override
  Widget card(BuildContext context, Widget child) => CivicCard(child: child);

  @override
  Widget bars(BuildContext context, StintWords w, List<AssistantBar> bars) =>
      _CardBars(w: w, bars: bars);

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
  TextStyle figureStyle(BuildContext context) => context.civicText.headingM;

  @override
  Widget row(
    BuildContext context, {
    required bool first,
    required Widget child,
  }) => DecoratedBox(
    decoration: BoxDecoration(
      border: first
          ? null
          : Border(top: BorderSide(color: context.civicTheme.rule)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: CivicSpacing.s8),
      child: child,
    ),
  );

  @override
  Widget button(String label, VoidCallback onPressed, {bool main = false}) =>
      main
      ? CivicButton(expand: false, onPressed: onPressed, child: Text(label))
      : CivicButton.secondary(
          expand: false,
          onPressed: onPressed,
          child: Text(label),
        );

  @override
  double get quietInset => 0;

  @override
  Widget quietButton(
    String label,
    VoidCallback onPressed, {
    Widget? icon,
    FocusNode? focusNode,
  }) {
    final link = CivicLink(
      focusNode: focusNode,
      onPressed: onPressed,
      child: Text(label),
    );
    if (icon == null) return link;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: CivicSpacing.s8,
      children: [
        ExcludeSemantics(child: icon),
        Flexible(child: link),
      ],
    );
  }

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
  }) => large
      ? CivicCard(
          onPressed: onPressed,
          semanticLabel: label,
          child: ExcludeSemantics(
            child: Row(
              spacing: CivicSpacing.s12,
              children: [
                Icon(_glyphs[thing], size: 24),
                Expanded(child: Text(label, style: body(context))),
              ],
            ),
          ),
        )
      : CivicButton.secondary(
          expand: false,
          icon: Icon(_glyphs[thing]),
          onPressed: onPressed,
          child: Text(label),
        );

  Widget _icon(IconData glyph, String label, VoidCallback onPressed) =>
      CivicTooltip(
        message: label,
        excludeFromSemantics: true,
        child: CivicIconButton(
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
      Icon(copied ? LucideIcons.check : LucideIcons.copy, size: 20);

  @override
  Widget waiting() => const ExcludeSemantics(
    child: CivicSkeleton(child: CivicSkeletonText(lines: 2)),
  );

  // The field keeps its label over it, and the button beside it says in words
  // what it does.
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
    final (label, act) = busy
        ? (w.stopTimer, onStop)
        : words.isEmpty
        ? (w.speak, onVoice)
        : (
            w.send,
            () {
              controller.clear();
              onSend(words);
            },
          );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: CivicSpacing.s12,
      children: [
        Expanded(
          child: CivicTextField(
            controller: controller,
            focusNode: focusNode,
            labelText: w.assistantHint,
            keyboardType: TextInputType.multiline,
            minLines: 1,
            maxLines: 6,
          ),
        ),
        CivicButton(
          expand: false,
          onPressed: act,
          child: swap<String>(
            label,
            (context, label) => Text(label),
            at: Alignment.center,
          ),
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
    spacing: CivicSpacing.s12,
    children: [
      _icon(LucideIcons.x, w.cancel, onCancel),
      Expanded(child: bars),
      Text(
        length,
        style: quiet(context)
            .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      ),
      CivicButton(expand: false, onPressed: onSend, child: Text(w.send)),
    ],
  );

  @override
  EdgeInsets talkPadding(BuildContext context) => _sides(
    top: CivicSpacing.s8,
    foot: CivicSpacing.s24,
  ).resolve(Directionality.of(context));

  // The talk ends at a rule over the field, as a page does over its action.
  @override
  Widget frame(
    BuildContext context, {
    required Widget talk,
    required Widget field,
  }) => LayoutBuilder(
    builder: (context, box) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: TalkRule(color: context.civicTheme.rule, talk: talk),
        ),
        // In a low window with large text the field scrolls, and leaves the
        // talk its part.
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: box.maxHeight * 0.65),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: context.civicTheme.rule)),
            ),
            child: SingleChildScrollView(
              primary: false,
              padding: _sides(top: CivicSpacing.s12, foot: CivicSpacing.s8),
              child: field,
            ),
          ),
        ),
      ],
    ),
  );
}

/// A card's bars, as Today's week draws them: plain columns on their labels.
class _CardBars extends StatelessWidget {
  const _CardBars({required this.w, required this.bars});

  final StintWords w;
  final List<AssistantBar> bars;

  @override
  Widget build(BuildContext context) {
    final theme = context.civicTheme, style = context.civicText.bodySmall;
    final top = bars.fold<double>(1, (top, bar) => math.max(top, bar.value));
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
                slot - CivicSpacing.s8,
          );
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final bar in bars)
                Expanded(
                  child: Column(
                    spacing: CivicSpacing.s4,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: bar.value / top),
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                        builder: (context, share, _) => SizedBox(
                          height: 80,
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: ColoredBox(
                              color: share == 0
                                  ? theme.rule
                                  : bar.now
                                  ? theme.action
                                  : theme.textSecondary,
                              child: SizedBox(
                                width: 32,
                                height: math.max(1, 80 * share),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Text(
                        narrow ? bar.short(w) : bar.label(w),
                        maxLines: 1,
                        style: style,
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
