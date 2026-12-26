part of '../stint_neumorphism.dart';

extension _Assistant on _WorkspaceState {
  Widget assistant() {
    final phone = MediaQuery.sizeOf(context).width < 600;
    Widget head(Widget child) => Center(
      heightFactor: 1,
      child: ConstrainedBox(
        // Where every page's title and keys stand, though the talk takes the
        // pane.
        constraints: BoxConstraints(
          maxWidth:
              neumorphicPageMaxWidth -
              _NeumorphicAssistant.sides(context).horizontal,
        ),
        child: child,
      ),
    );
    return AboveKeyboard(
      child: NeumorphicScaffold(
        scroll: false,
        fullBleed: true,
        topBar: head(
          NeumorphicAppBar(
            title: StintTitle(w.assistant),
            actions: [
              ListenableBuilder(
                listenable: c.assistant,
                builder: (context, _) => c.assistant.entries.isEmpty
                    ? const SizedBox.shrink()
                    : NeumorphicTooltip(
                        message: w.newChat,
                        child: NeumorphicIconButton(
                          const Icon(LucideIcons.squarePen),
                          semanticLabel: w.newChat,
                          onPressed: c.assistant.newChat,
                        ),
                      ),
              ),
              command,
            ],
          ),
        ),
        body: Padding(
          padding: EdgeInsets.only(top: phone ? 14 : 24),
          child: c.state == DataState.ready
              ? AssistantPage(model: c, kit: const _NeumorphicAssistant())
              : Padding(
                  padding: _NeumorphicAssistant.sides(context),
                  child: data(() => const SizedBox.shrink()),
                ),
        ),
      ),
    );
  }
}

/// The Assistant page in Neumorphism's parts.
class _NeumorphicAssistant extends AssistantKit {
  const _NeumorphicAssistant();

  static NeumorphicThemeData _t(BuildContext context) =>
      NeumorphicTheme.of(context);

  /// As every page's: 48 at a desktop's width, 20 on a phone.
  static EdgeInsets sides(BuildContext context) =>
      EdgeInsets.symmetric(horizontal: _t(context).desk ? 48 : 20);

  @override
  TextStyle body(BuildContext context) =>
      _t(context).textTheme.body
          .copyWith(color: _t(context).colors.text, height: 1.5);
  @override
  TextStyle quiet(BuildContext context) => _t(context).textTheme.caption;
  @override
  TextStyle strong(BuildContext context) => _t(context).textTheme.title;
  @override
  TextStyle greeting(BuildContext context) =>
      _t(context).textTheme.value.copyWith(fontSize: 26, height: 32 / 26);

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
  }) => NeumorphicSwap<T>(value: value, builder: builder, alignment: at);

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
    double spacing = 0,
  }) => NeumorphicAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: builder,
    spacing: spacing,
  );

  @override
  Widget mark(RawWorkState state, {String? label}) =>
      NeumorphicWorkMark(state: state, semanticLabel: label);

  @override
  Widget count(int value, String Function(num value) format, TextStyle style) =>
      NeumorphicCounter(value: value, format: format, textStyle: style);

  @override
  Widget arriving(
    InlineSpan span, {
    required bool done,
    required bool isNew,
    required TextStyle style,
  }) => NeumorphicArrivingText.rich(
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
    builder: (context) => NeumorphicFollowEnd(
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
      NeumorphicCodeBlock.lines(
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
  }) => NeumorphicSoundBars(
    levels: levels,
    position: position,
    duration: length,
    onSeek: onSeek,
    semanticLabel: w.voiceMessage,
  );

  @override
  Widget recording(StintWords w, double level) =>
      NeumorphicSoundBars.recording(level);

  @override
  Widget said(BuildContext context, String text, {Widget? voice}) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: 8,
    children: [
      if (voice != null)
        NeumorphicSlab(
          padding: const EdgeInsets.fromLTRB(8, 6, 14, 6),
          child: voice,
        ),
      SizedBox(
        width: double.infinity,
        child: NeumorphicMessageBubble(text: text, outgoing: true),
      ),
    ],
  );

  @override
  Widget fold({
    required Widget title,
    required Widget mark,
    required Widget child,
  }) => NeumorphicDisclosure(
    // Alone, not under another: no line over it.
    isFirst: true,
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
      NeumorphicCard(children: [child]);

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
  TextStyle figureStyle(BuildContext context) => _t(context).textTheme.value;

  @override
  Widget row(
    BuildContext context, {
    required bool first,
    required Widget child,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (!first) const NeumorphicDivider(space: 2),
      Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: child),
    ],
  );

  @override
  Widget button(String label, VoidCallback onPressed, {bool main = false}) =>
      main
      ? NeumorphicButton.filled(onPressed: onPressed, child: Text(label))
      : NeumorphicButton(onPressed: onPressed, child: Text(label));

  @override
  Widget quietButton(
    String label,
    VoidCallback onPressed, {
    Widget? icon,
    FocusNode? focusNode,
  }) => NeumorphicButton.text(
    size: NeumorphicButtonSize.small,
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
    if (!large) {
      return NeumorphicButton(
        size: NeumorphicButtonSize.small,
        icon: Icon(_glyphs[thing]),
        onPressed: onPressed,
        style: RawStyle.from(minimumSize: Size(0, _t(context).desk ? 32 : 40)),
        child: Text(label),
      );
    }
    return NeumorphicButton(
      wide: true,
      size: NeumorphicButtonSize.large,
      icon: Icon(
        _glyphs[thing],
        size: 22,
        color: _t(context).colors.accentText,
      ),
      onPressed: onPressed,
      child: SizedBox(
        width: double.infinity,
        child: Text(label, textAlign: TextAlign.start),
      ),
    );
  }

  @override
  Widget remove(String label, VoidCallback onPressed) => NeumorphicTooltip(
    message: label,
    child: NeumorphicIconButton(
      const Icon(LucideIcons.x),
      size: 36,
      semanticLabel: label,
      onPressed: onPressed,
    ),
  );

  @override
  Widget play(
    StintWords w, {
    required bool playing,
    required VoidCallback onPressed,
  }) => NeumorphicIconButton(
    swap<bool>(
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
  Widget waiting() => const NeumorphicSkeleton.lines(3);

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
          child: NeumorphicTextField(
            controller: controller,
            focusNode: focusNode,
            hintText: w.assistantHint,
            minLines: 1,
            maxLines: 5,
          ),
        ),
        // Level with one line of any size, at the foot of more.
        Padding(
          padding: EdgeInsets.only(
            bottom:
                2 +
                math.max(0, MediaQuery.textScalerOf(context).scale(22) - 32) /
                    2,
          ),
          child: NeumorphicIconButton(
            swap<IconData>(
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
    spacing: 12,
    children: [
      NeumorphicIconButton(
        const Icon(LucideIcons.x),
        semanticLabel: w.cancel,
        onPressed: onCancel,
      ),
      Expanded(child: bars),
      Text(
        length,
        style: quiet(context)
            .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      ),
      NeumorphicIconButton(
        const Icon(LucideIcons.arrowUp),
        semanticLabel: w.send,
        onPressed: onSend,
      ),
    ],
  );

  @override
  EdgeInsets talkPadding(BuildContext context) =>
      sides(context) + const EdgeInsets.symmetric(vertical: 24);

  // The wall has no bar to go out under: the talk ends at a crease above and
  // below.
  @override
  Widget frame(
    BuildContext context, {
    required Widget talk,
    required Widget field,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const NeumorphicDivider(space: 2),
      Expanded(child: talk),
      const NeumorphicDivider(space: 2),
      Padding(
        padding: sides(context) + const EdgeInsets.only(top: 14, bottom: 10),
        child: field,
      ),
    ],
  );
}

/// A card's bars as Today's columns, in a well: each over its name,
/// [AssistantBar.now] in the pigment. They rise as the card comes.
class _CardBars extends StatelessWidget {
  const _CardBars({required this.w, required this.bars});

  final StintWords w;
  final List<AssistantBar> bars;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final style = t.textTheme.micro;
    final flat = NeumorphicFlatScope.of(context);
    final top = bars.fold<double>(1, (top, bar) => math.max(top, bar.value));
    const inset = EdgeInsets.fromLTRB(12, 14, 12, 10);
    return Semantics(
      container: true,
      label: [for (final bar in bars) bar.spoken(w)].join(w.listSeparator),
      excludeSemantics: true,
      child: SizedBox(
        height: 148 * scaler.scale(1).clamp(1.0, 1.4),
        child: NeumorphicWell(
          padding: inset,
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
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : NeumorphicMotion.of(context).move,
                curve: Curves.easeOutCubic,
                builder: (context, grown, _) => Row(
                  children: [
                    for (final bar in bars)
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 8,
                          children: [
                            Expanded(
                              child: CustomPaint(
                                size: Size.infinite,
                                painter: _ColumnPainter(
                                  colors: t.colors,
                                  flat: flat,
                                  value: bar.value * grown,
                                  top: top,
                                  live: bar.now,
                                ),
                              ),
                            ),
                            Text(
                              narrow ? bar.short(w) : bar.label(w),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              style: bar.now
                                  ? style.copyWith(
                                      color: t.colors.accentText,
                                      fontWeight: FontWeight.w800,
                                    )
                                  : style,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
