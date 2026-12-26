part of '../stint_clay.dart';

extension _Assistant on _WorkspaceState {
  Widget assistant() => KeyboardInPage(
    child: ClayScreen(
      topBar: WideBar(
        child: ClayTopBar(
          title: Text(w.assistant),
          actions: [
            ListenableBuilder(
              listenable: c.assistant,
              builder: (context, _) => c.assistant.entries.isEmpty
                  ? const SizedBox.shrink()
                  : ClayIconButton(
                      tooltip: w.newChat,
                      icon: const Icon(LucideIcons.squarePen),
                      onPressed: c.assistant.newChat,
                    ),
            ),
            command,
          ],
        ),
      ),
      scroll: false,
      // The talk scrolls under the page's margins, so that no slab's shadow is
      // cut at them.
      fullBleed: true,
      body: c.state == DataState.ready
          ? AssistantPage(model: c, kit: const _ClayAssistant())
          : Padding(
              padding: EdgeInsets.all(
                ClaySpacing.pageMargin(MediaQuery.sizeOf(context).width),
              ),
              child: dataBody(() => const SizedBox.shrink()),
            ),
    ),
  );
}

/// The Assistant page in Clay's parts.
class _ClayAssistant extends AssistantKit {
  const _ClayAssistant();

  ClayTextTheme _type(BuildContext context) => context.clayTheme.textTheme;

  @override
  TextStyle body(BuildContext context) => _type(context).body;
  @override
  TextStyle quiet(BuildContext context) => _type(context).secondary;
  @override
  TextStyle strong(BuildContext context) => _type(context).title;
  @override
  TextStyle greeting(BuildContext context) => _type(context).headline;

  @override
  Widget swap<T>(
    T value,
    RawSwapBuilder<T> builder, {
    AlignmentGeometry at = AlignmentDirectional.topStart,
  }) => ClaySwap<T>(value: value, builder: builder, alignment: at);

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
    double spacing = 0,
  }) => ClayAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: builder,
    spacing: spacing,
  );

  @override
  Widget mark(RawWorkState state, {String? label}) =>
      ClayWorkMark(state: state, semanticLabel: label);

  @override
  Widget count(int value, String Function(num value) format, TextStyle style) =>
      ClayCounter(value: value, format: format, textStyle: style);

  @override
  Widget arriving(
    InlineSpan span, {
    required bool done,
    required bool isNew,
    required TextStyle style,
  }) => ClayArrivingText.rich(span, done: done, isNew: isNew, textStyle: style);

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
    builder: (context) => ClayFollowEnd(
      keepInView: question,
      alignment: wayAt,
      style: ClayStyle(
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(
            horizontal: _margin(context),
            vertical: ClaySpacing.medium,
          ),
        ),
      ),
      controller: controller,
      newCount: newCount,
      onFollowingChanged: onFollowing,
      child: child,
    ),
  );

  @override
  Widget change(BuildContext context, StintWords w, List<RawCodeLine> lines) =>
      ClayCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: ClayStyle(textStyle: WidgetStatePropertyAll(body(context))),
      );

  @override
  Widget sound(
    StintWords w,
    List<double> levels, {
    required Duration position,
    required Duration length,
    required ValueChanged<Duration> onSeek,
  }) => ClaySoundBars(
    levels: levels,
    position: position,
    duration: length,
    onSeek: onSeek,
    semanticLabel: w.voiceMessage,
  );

  @override
  Widget recording(StintWords w, double level) =>
      ClaySoundBars.recording(level);

  @override
  Widget said(BuildContext context, String text, {Widget? voice}) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: ClaySpacing.small,
    children: [
      if (voice != null)
        ClayCard(
          padding: const EdgeInsetsDirectional.fromSTEB(
            ClaySpacing.small,
            ClaySpacing.small,
            ClaySpacing.regular,
            ClaySpacing.small,
          ),
          child: voice,
        ),
      SizedBox(
        width: double.infinity,
        child: ClayMessageBubble(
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
  }) => ClayDisclosure(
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
  Widget card(BuildContext context, Widget child) => ClayCard(child: child);

  @override
  Widget bars(BuildContext context, StintWords w, List<AssistantBar> bars) =>
      _CardBars(w: w, bars: bars);

  @override
  Widget figure(BuildContext context, String label, Widget value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: ClaySpacing.hairline,
    children: [
      Text(label, style: quiet(context)),
      value,
    ],
  );

  @override
  TextStyle figureStyle(BuildContext context) => _type(context).title;

  @override
  Widget row(
    BuildContext context, {
    required bool first,
    required Widget child,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (!first) const ClayGroove(),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: ClaySpacing.small),
        child: child,
      ),
    ],
  );

  @override
  Widget button(String label, VoidCallback onPressed, {bool main = false}) =>
      main
      ? ClayButton.filled(onPressed: onPressed, child: Text(label))
      : ClayButton(onPressed: onPressed, child: Text(label));

  @override
  Widget quietButton(
    String label,
    VoidCallback onPressed, {
    Widget? icon,
    FocusNode? focusNode,
  }) => ClayButton.text(
    icon: icon,
    focusNode: focusNode,
    onPressed: onPressed,
    child: Text(label),
  );

  static const _glyphs = {
    AssistantThing.week: (LucideIcons.chartColumn, ClayTint.sky),
    AssistantThing.monday: (LucideIcons.calendarPlus, ClayTint.mint),
    AssistantThing.brief: (LucideIcons.scissorsLineDashed, ClayTint.lilac),
    AssistantThing.reminder: (LucideIcons.bell, ClayTint.peach),
  };

  @override
  Widget offer(
    BuildContext context,
    AssistantThing thing,
    String label,
    VoidCallback onPressed, {
    required bool large,
  }) {
    final (glyph, tint) = _glyphs[thing]!;
    if (!large) {
      final height = AssistantPage.onPhone(context) ? 40.0 : 32.0;
      return ClayChip(
        icon: Icon(glyph),
        label: Text(label),
        onPressed: onPressed,
        style: ClayStyle(
          minimumSize: WidgetStatePropertyAll(Size(0, height)),
          maximumSize: WidgetStatePropertyAll(Size(double.infinity, height)),
        ),
      );
    }
    return ClayCard(
      onTap: onPressed,
      semanticLabel: label,
      padding: const EdgeInsets.all(ClaySpacing.regular),
      child: Row(
        spacing: ClaySpacing.medium,
        children: [
          ClayIconTile(tint: tint, child: Icon(glyph)),
          Expanded(child: Text(label, style: _type(context).label)),
        ],
      ),
    );
  }

  @override
  Widget remove(String label, VoidCallback onPressed) => ClayIconButton.plain(
    tooltip: label,
    icon: const Icon(LucideIcons.x),
    onPressed: onPressed,
  );

  @override
  Widget play(
    StintWords w, {
    required bool playing,
    required VoidCallback onPressed,
  }) => ClayIconButton.plain(
    tooltip: playing ? w.pause : w.play,
    icon: swap<bool>(
      playing,
      (context, playing) =>
          Icon(playing ? LucideIcons.pause : LucideIcons.play),
      at: Alignment.center,
    ),
    onPressed: onPressed,
  );

  @override
  Widget copyIcon({required bool copied}) =>
      Icon(copied ? LucideIcons.check : LucideIcons.copy);

  @override
  Widget waiting() => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: ClaySpacing.small,
    children: [
      ClaySkeleton(),
      FractionallySizedBox(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: .6,
        child: ClaySkeleton(),
      ),
    ],
  );

  // The field and its key, as under a task's comments: the key sends, stops,
  // or while there are no words listens.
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
        ? (w.stopTimer, LucideIcons.square, onStop)
        : words.isEmpty
        ? (w.speak, LucideIcons.mic, onVoice)
        : (
            w.send,
            LucideIcons.arrowUp,
            () {
              controller.clear();
              onSend(words);
            },
          );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: ClaySpacing.small,
      children: [
        Expanded(
          child: ClayTextField(
            controller: controller,
            focusNode: focusNode,
            hintText: w.assistantHint,
            semanticLabel: w.assistantHint,
            minLines: 1,
            maxLines: 6,
          ),
        ),
        // The field is 4 taller: in the middle of its one line.
        Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: ClayIconButton(
            tooltip: label,
            icon: swap<IconData>(
              glyph,
              (context, glyph) => Icon(glyph),
              at: Alignment.center,
            ),
            onPressed: act,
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
    spacing: ClaySpacing.small,
    children: [
      Expanded(
        child: ClayWell(
          radius: ClayMetrics.controlHeight / 2,
          child: Row(
            spacing: ClaySpacing.small,
            children: [
              ClayIconButton.plain(
                tooltip: w.cancel,
                icon: const Icon(LucideIcons.x),
                onPressed: onCancel,
              ),
              Expanded(child: bars),
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  end: ClayMetrics.fieldInset,
                ),
                child: Text(
                  length,
                  style: quiet(context).copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      ClayIconButton(
        tooltip: w.send,
        icon: const Icon(LucideIcons.arrowUp),
        onPressed: onSend,
      ),
    ],
  );

  static double _margin(BuildContext context) =>
      ClaySpacing.pageMargin(MediaQuery.sizeOf(context).width);

  @override
  EdgeInsets talkPadding(BuildContext context) => EdgeInsets.symmetric(
    horizontal: _margin(context),
    vertical: ClaySpacing.large,
  );

  // The talk fades into the ground over the field, as a page does over its
  // footer; under the bar the screen's own fade does it.
  @override
  Widget frame(
    BuildContext context, {
    required Widget talk,
    required Widget field,
  }) {
    final ground = context.clayTheme.colors.background;
    final margin = _margin(context);
    final dock =
        RawShellInsets.of(context) + MediaQuery.paddingOf(context).bottom;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              talk,
              PositionedDirectional(
                start: 0,
                end: 0,
                bottom: 0,
                height: ClaySpacing.large,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [ground.withValues(alpha: 0), ground],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        WithKeyboard(
          // Over the dock, or over the keyboard that covers it.
          builder: (context, keyboard) => Padding(
            padding: EdgeInsets.fromLTRB(
              margin,
              0,
              margin,
              math.max(0, dock - keyboard) + ClaySpacing.medium,
            ),
            child: field,
          ),
        ),
      ],
    );
  }
}

/// A card's bars, as Today's week: each a well with its hours raised in it,
/// [AssistantBar.now] in the accent. They rise as the card comes.
class _CardBars extends StatelessWidget {
  const _CardBars({required this.w, required this.bars});

  final StintWords w;
  final List<AssistantBar> bars;

  @override
  Widget build(BuildContext context) {
    final theme = context.clayTheme;
    final colors = theme.colors, style = theme.textTheme.caption;
    final scaler = MediaQuery.textScalerOf(context);
    final top = bars.fold<double>(1, (top, bar) => math.max(top, bar.value));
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
              (bar) =>
                  textWidth(context, bar.label(w), style) >
                  slot - ClaySpacing.small,
            );
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final bar in bars)
                  Expanded(
                    child: Column(
                      spacing: ClaySpacing.tight + 2,
                      children: [
                        Expanded(
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: bar.value / top),
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 400),
                            curve: Curves.easeOutCubic,
                            builder: (context, share, _) =>
                                _DayTrack(share: share, today: bar.now),
                          ),
                        ),
                        Text(
                          narrow ? bar.short(w) : bar.label(w),
                          maxLines: 1,
                          style: style.copyWith(
                            color: bar.now ? colors.text : colors.textSecondary,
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
