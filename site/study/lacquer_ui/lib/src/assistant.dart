part of '../stint_lacquer.dart';

extension _Assistant on _WorkspaceState {
  Widget assistant() => AboveKeyboard(
    child: LayoutBuilder(
      builder: (context, pane) => WidePage(
        widest: _measure + _LacquerAssistant.sides(context).horizontal,
        builder: (context, beside, width) => MediaQuery.removeViewInsets(
          // The screen makes room for the keyboard as well.
          context: context,
          removeBottom: true,
          child: LacquerScreen(
            scroll: false,
            // The talk takes the pane from edge to edge, out under the bar.
            fullBleed: true,
            topBar: WideBar.across(
              start: beside.start,
              strip: const LacquerAppBar(title: SizedBox.shrink()),
              child: LacquerAppBar(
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
                  // Where it stands on every page, though the talk takes the pane.
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      end: max(
                        0,
                        pane.maxWidth - 2 * WideWindow.beside(context) - width,
                      ),
                    ),
                    child: command,
                  ),
                ],
              ),
            ),
            body: c.state == DataState.ready
                ? AssistantPage(model: c, kit: const _LacquerAssistant())
                : Padding(
                    padding:
                        _LacquerAssistant.sides(context) +
                        const EdgeInsets.symmetric(
                          vertical: LacquerSpacing.large,
                        ),
                    child: dataBody(() => const SizedBox.shrink()),
                  ),
          ),
        ),
      ),
    ),
  );
}

/// The Assistant page in Lacquer's parts.
class _LacquerAssistant extends AssistantKit {
  const _LacquerAssistant();

  static LacquerThemeData _t(BuildContext context) => LacquerTheme.of(context);

  static bool _wide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= _tabletWidth;

  static EdgeInsets sides(BuildContext context) => EdgeInsets.symmetric(
    horizontal: LacquerSpacing.pageMargin(MediaQuery.sizeOf(context).width),
  );

  @override
  TextStyle body(BuildContext context) =>
      _t(context).textTheme.body
          .copyWith(color: _t(context).colors.text, height: 1.5);
  @override
  TextStyle quiet(BuildContext context) =>
      _t(context).textTheme.secondary
          .copyWith(color: _t(context).colors.textMuted);
  @override
  TextStyle strong(BuildContext context) => _t(context).textTheme.heading;
  @override
  TextStyle greeting(BuildContext context) => _t(context).textTheme.display
      // On a phone in one line.
      .copyWith(fontSize: _wide(context) ? null : 26);

  // A disclosure has some room of its own.
  @override
  double get aroundWork => 8;
  @override
  double get quietInset => 14;

  @override
  Widget swap<T>(
    T value,
    RawSwapBuilder<T> builder, {
    AlignmentGeometry at = AlignmentDirectional.topStart,
  }) => LacquerSwap<T>(value: value, builder: builder, alignment: at);

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
    double spacing = 0,
  }) => LacquerAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: builder,
    spacing: spacing,
  );

  @override
  Widget mark(RawWorkState state, {String? label}) =>
      LacquerWorkMark(state: state, semanticLabel: label);

  @override
  Widget count(int value, String Function(num value) format, TextStyle style) =>
      LacquerCounter(value: value, format: format, textStyle: style);

  @override
  Widget arriving(
    InlineSpan span, {
    required bool done,
    required bool isNew,
    required TextStyle style,
  }) => LacquerArrivingText.rich(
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
    builder: (context) => LacquerFollowEnd(
      keepInView: question,
      alignment: wayAt,
      style: RawStyle.from(
        padding:
            sides(context) +
            const EdgeInsets.symmetric(vertical: LacquerSpacing.medium),
      ),
      controller: controller,
      newCount: newCount,
      onFollowingChanged: onFollowing,
      child: child,
    ),
  );

  @override
  Widget change(BuildContext context, StintWords w, List<RawCodeLine> lines) =>
      LacquerCodeBlock.lines(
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
  }) => LacquerSoundBars(
    levels: levels,
    position: position,
    duration: length,
    onSeek: onSeek,
    semanticLabel: w.voiceMessage,
  );

  @override
  Widget recording(StintWords w, double level) =>
      LacquerSoundBars.recording(level);

  @override
  Widget said(BuildContext context, String text, {Widget? voice}) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: LacquerSpacing.small,
    children: [
      if (voice != null)
        LacquerCard(
          ornament: LacquerCardOrnament.single,
          padding: const EdgeInsetsDirectional.fromSTEB(6, 6, 14, 6),
          child: voice,
        ),
      SizedBox(
        width: double.infinity,
        child: LacquerMessageBubble(text: text, outgoing: true),
      ),
    ],
  );

  @override
  Widget fold({
    required Widget title,
    required Widget mark,
    required Widget child,
  }) => SetOut(
    // Its mark stands over the text under it.
    by: 14,
    child: LacquerDisclosure(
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
  Widget card(BuildContext context, Widget child) =>
      LacquerCard(ornament: LacquerCardOrnament.single, child: child);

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
      _t(context).textTheme.heading
          .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  @override
  Widget row(
    BuildContext context, {
    required bool first,
    required Widget child,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (!first) const LacquerDivider(),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: LacquerSpacing.small),
        child: child,
      ),
    ],
  );

  @override
  Widget button(String label, VoidCallback onPressed, {bool main = false}) =>
      main
      ? LacquerButton.primary(onPressed: onPressed, child: Text(label))
      : LacquerButton(onPressed: onPressed, child: Text(label));

  @override
  Widget quietButton(
    String label,
    VoidCallback onPressed, {
    Widget? icon,
    FocusNode? focusNode,
  }) => LacquerButton.text(
    icon: icon,
    style: RawStyle.from(
      minimumSize: const Size(0, 36),
      padding: const EdgeInsets.symmetric(horizontal: LacquerSpacing.medium),
    ),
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
    // Its keys' engraved capitals want the room of a wider window: on a phone
    // the offers after an answer are the empty page's cards, lower.
    if (!large && _wide(context)) {
      return LacquerButton(
        icon: Icon(_glyphs[thing]),
        onPressed: onPressed,
        style: RawStyle.from(
          minimumSize: const Size(0, 32),
          padding: const EdgeInsets.symmetric(
            horizontal: LacquerSpacing.medium,
          ),
        ),
        child: Text(label),
      );
    }
    return LacquerCard(
      onTap: onPressed,
      semanticLabel: label,
      ornament: LacquerCardOrnament.single,
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: large ? 14 : 8),
      child: Row(
        spacing: LacquerSpacing.medium,
        children: [
          Icon(_glyphs[thing], size: 24, color: _t(context).colors.metal),
          Expanded(child: Text(label, style: body(context))),
        ],
      ),
    );
  }

  @override
  Widget remove(String label, VoidCallback onPressed) => LacquerTooltip(
    message: label,
    child: LacquerIconButton(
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
  }) => LacquerIconButton(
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
    spacing: LacquerSpacing.small,
    children: [
      LacquerSkeleton(),
      LacquerSkeleton(),
      FractionallySizedBox(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: .6,
        child: LacquerSkeleton(),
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
      spacing: LacquerSpacing.small,
      children: [
        Expanded(
          child: LacquerTextField(
            controller: controller,
            focusNode: focusNode,
            hintText: w.assistantHint,
            semanticLabel: w.assistantHint,
            minLines: 1,
            maxLines: 5,
          ),
        ),
        // Level with one line of any size, at the foot of more.
        Padding(
          padding: EdgeInsets.only(
            bottom:
                4 + max(0, MediaQuery.textScalerOf(context).scale(24) - 24) / 2,
          ),
          child: LacquerIconButton(
            icon: swap<IconData>(
              glyph,
              (context, glyph) => Icon(glyph),
              at: Alignment.center,
            ),
            semanticLabel: label,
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
    spacing: LacquerSpacing.medium,
    children: [
      LacquerIconButton(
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
      LacquerIconButton(
        icon: const Icon(LucideIcons.arrowUp),
        semanticLabel: w.send,
        onPressed: onSend,
      ),
    ],
  );

  @override
  EdgeInsets talkPadding(BuildContext context) =>
      sides(context) +
      const EdgeInsets.symmetric(vertical: LacquerSpacing.large);

  // The talk goes out at a line over the field, as over a page's footer.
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
          border: Border(
            top: BorderSide(
              color: _t(context).colors.line,
              width: _t(context).stroke,
            ),
          ),
        ),
        child: Padding(
          padding:
              sides(context) +
              const EdgeInsets.only(
                top: LacquerSpacing.medium,
                bottom: LacquerSpacing.small,
              ),
          child: field,
        ),
      ),
    ],
  );
}

/// A card's bars in Today's slots: each over its name, [AssistantBar.now] in
/// the lacquer. They rise as the card comes.
class _CardBars extends StatelessWidget {
  const _CardBars({required this.w, required this.bars});

  final StintWords w;
  final List<AssistantBar> bars;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final style = theme.textTheme.label.copyWith(letterSpacing: 0);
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
              (bar) =>
                  TextPainter.computeWidth(
                    text: TextSpan(text: bar.label(w), style: style),
                    textDirection: Directionality.of(context),
                    textScaler: scaler,
                  ) >
                  slot - 6,
            );
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final bar in bars)
                  Expanded(
                    child: Column(
                      spacing: LacquerSpacing.small,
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
                          maxLines: 1,
                          style: style.copyWith(
                            color: bar.now
                                ? theme.colors.text
                                : theme.colors.textMuted,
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
