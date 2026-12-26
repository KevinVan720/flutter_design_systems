part of '../stint_fluent2_design.dart';

extension _Assistant on _WorkspaceState {
  Widget assistant() => AboveKeyboard(
    child: _Page(
      scroll: c.state != DataState.ready,
      topBar: Fluent2AppBar(
        title: Text(w.assistant),
        actions: [
          ListenableBuilder(
            listenable: c.assistant,
            builder: (context, _) => c.assistant.entries.isEmpty
                ? const SizedBox.shrink()
                : icon(Fluent2Icons.edit, w.newChat, c.assistant.newChat),
          ),
          commands,
        ],
      ),
      body: data(() => AssistantPage(model: c, kit: const _Fluent2Assistant())),
    ),
  );
}

/// The Assistant page in Fluent 2's parts.
class _Fluent2Assistant extends AssistantKit {
  const _Fluent2Assistant();

  @override
  TextStyle body(BuildContext context) => context.fluent2Theme.body1;
  @override
  TextStyle quiet(BuildContext context) => context.fluent2Theme.caption1
      .copyWith(color: context.fluent2Theme.textSecondary);
  @override
  TextStyle strong(BuildContext context) => context.fluent2Theme.subtitle2;
  @override
  TextStyle greeting(BuildContext context) => context.fluent2Theme.title3;

  @override
  Widget swap<T>(
    T value,
    RawSwapBuilder<T> builder, {
    AlignmentGeometry at = AlignmentDirectional.topStart,
  }) => Fluent2Swap<T>(value: value, builder: builder, alignment: at);

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
    double spacing = 0,
  }) => Fluent2AnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: builder,
    spacing: spacing,
  );

  @override
  Widget mark(RawWorkState state, {String? label}) =>
      Fluent2StatusGlyph.work(state, semanticLabel: label);

  @override
  Widget count(int value, String Function(num value) format, TextStyle style) =>
      Fluent2Counter(
        value: value.toDouble(),
        format: (value) => format(value.round()),
        style: Fluent2CounterStyle.subtitle1,
        color: style.color,
      );

  @override
  Widget arriving(
    InlineSpan span, {
    required bool done,
    required bool isNew,
    required TextStyle style,
  }) => Fluent2ArrivingText.rich(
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
    builder: (context) => Fluent2FollowEnd(
      keepInView: question,
      alignment: wayAt,
      style: Fluent2Style(
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(
            horizontal: _reach(context),
            vertical: Fluent2Spacing.m,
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
      Fluent2CodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: Fluent2Style(textStyle: WidgetStatePropertyAll(body(context))),
      );

  @override
  Widget sound(
    StintWords w,
    List<double> levels, {
    required Duration position,
    required Duration length,
    required ValueChanged<Duration> onSeek,
  }) => Fluent2SoundBars(
    levels: levels,
    position: position,
    duration: length,
    onSeek: onSeek,
    semanticLabel: w.voiceMessage,
  );

  @override
  Widget recording(StintWords w, double level) =>
      Fluent2SoundBars.recording(level);

  @override
  Widget said(BuildContext context, String text, {Widget? voice}) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: Fluent2Spacing.xs,
    children: [
      if (voice != null)
        Fluent2Card(size: Fluent2CardSize.small, children: [voice]),
      SizedBox(
        width: double.infinity,
        child: Fluent2MessageBubble(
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
  }) => Fluent2Accordion(
    items: [
      Fluent2AccordionItem(
        value: 'work',
        icon: mark,
        title: title is Fluent2Swap<String> ? title.value : '',
        titleWidget: title,
        child: child,
      ),
    ],
  );

  @override
  Widget card(BuildContext context, Widget child) =>
      Fluent2Card(children: [child]);

  @override
  Widget bars(BuildContext context, StintWords w, List<AssistantBar> bars) =>
      Semantics(
        container: true,
        label: [for (final bar in bars) bar.spoken(w)].join(w.listSeparator),
        excludeSemantics: true,
        child: LayoutBuilder(
          builder: (context, box) {
            final style = context.fluent2Theme.caption1;
            final slot = box.maxWidth / bars.length - Fluent2Spacing.s;
            final narrow = bars.any(
              (bar) => textWidth(context, bar.label(w), style) > slot,
            );
            // Its bars are said above, and are no stops for the keyboard.
            return ExcludeFocus(
              child: Fluent2BarChart(
                bars: [
                  for (final bar in bars)
                    Fluent2Bar(
                      narrow ? bar.short(w) : bar.label(w),
                      bar.value,
                      // The figures under the bars say it.
                      valueText: '',
                    ),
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
    spacing: Fluent2Spacing.xxs,
    children: [
      Text(label, style: quiet(context)),
      value,
    ],
  );

  @override
  TextStyle figureStyle(BuildContext context) => context.fluent2Theme.subtitle1
      .copyWith(color: context.fluent2Theme.textPrimary);

  @override
  Widget row(
    BuildContext context, {
    required bool first,
    required Widget child,
  }) => DecoratedBox(
    decoration: BoxDecoration(
      border: first
          ? null
          : Border(
              top: BorderSide(
                color: context.fluent2Theme.colors.neutralStroke2,
              ),
            ),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: Fluent2Spacing.s),
      child: child,
    ),
  );

  @override
  Widget button(String label, VoidCallback onPressed, {bool main = false}) =>
      Fluent2Button(
        appearance: main
            ? Fluent2ButtonAppearance.primary
            : Fluent2ButtonAppearance.secondary,
        onPressed: onPressed,
        child: Text(label),
      );

  @override
  double get quietInset => Fluent2Spacing.m;

  @override
  Widget quietButton(
    String label,
    VoidCallback onPressed, {
    Widget? icon,
    FocusNode? focusNode,
  }) => Fluent2Button(
    appearance: Fluent2ButtonAppearance.subtle,
    icon: icon,
    focusNode: focusNode,
    onPressed: onPressed,
    child: Text(label),
  );

  static const _glyphs = {
    AssistantThing.week: Fluent2Icons.dataBarVertical,
    AssistantThing.monday: Fluent2Icons.calendarAdd,
    AssistantThing.brief: Fluent2Icons.cut,
    AssistantThing.reminder: Fluent2Icons.alert,
  };

  @override
  Widget offer(
    BuildContext context,
    AssistantThing thing,
    String label,
    VoidCallback onPressed, {
    required bool large,
  }) => large
      ? Fluent2Card(
          onPressed: onPressed,
          semanticLabel: label,
          children: [
            Row(
              spacing: Fluent2Spacing.m,
              children: [
                Fluent2IconTile(Icon(_glyphs[thing]), size: 32),
                Expanded(
                  child: Text(label, style: context.fluent2Theme.body1Strong),
                ),
              ],
            ),
          ],
        )
      : Fluent2Button(
          size: AssistantPage.onPhone(context)
              ? Fluent2ButtonSize.large
              : Fluent2ButtonSize.medium,
          icon: Icon(_glyphs[thing]),
          onPressed: onPressed,
          child: Text(label),
        );

  Widget _icon(
    IconData glyph,
    String label,
    VoidCallback onPressed, {
    Fluent2ButtonSize size = Fluent2ButtonSize.medium,
  }) => Fluent2Tooltip(
    message: label,
    excludeFromSemantics: true,
    child: Fluent2IconButton(
      swap<IconData>(
        glyph,
        (context, glyph) => Icon(glyph),
        at: Alignment.center,
      ),
      semanticLabel: label,
      size: size,
      onPressed: onPressed,
    ),
  );

  @override
  Widget remove(String label, VoidCallback onPressed) =>
      _icon(Fluent2Icons.dismiss, label, onPressed);

  @override
  Widget play(
    StintWords w, {
    required bool playing,
    required VoidCallback onPressed,
  }) => _icon(
    playing ? Fluent2Icons.pause : Fluent2Icons.play,
    playing ? w.pause : w.play,
    onPressed,
  );

  @override
  Widget copyIcon({required bool copied}) =>
      Icon(copied ? Fluent2Icons.checkmark : Fluent2Icons.copy);

  @override
  Widget waiting() => const ExcludeSemantics(
    child: Fluent2Skeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Fluent2Spacing.s,
        children: [
          Fluent2SkeletonItem(),
          FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: .6,
            child: Fluent2SkeletonItem(),
          ),
        ],
      ),
    ),
  );

  // The composer sends; stopping an answer and listening are commands of its
  // own row, before Send.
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
  }) => Fluent2Composer(
    controller: controller,
    focusNode: focusNode,
    hintText: w.assistantHint,
    semanticLabel: w.assistantHint,
    // The composer clears its words as it sends: while an answer is coming
    // they stay.
    onSend: (words) => busy ? controller.text = words : onSend(words),
    actions: [
      if (busy)
        _icon(
          Fluent2Icons.dismiss,
          w.stopTimer,
          onStop,
          size: Fluent2ButtonSize.small,
        )
      else if (controller.text.trim().isEmpty)
        _icon(
          Fluent2Icons.mic,
          w.speak,
          onVoice,
          size: Fluent2ButtonSize.small,
        ),
    ],
  );

  @override
  Widget speaking(
    BuildContext context,
    StintWords w, {
    required Widget bars,
    required String length,
    required VoidCallback onCancel,
    required VoidCallback onSend,
  }) => Fluent2Card(
    size: Fluent2CardSize.small,
    appearance: Fluent2CardAppearance.outline,
    children: [
      Row(
        spacing: Fluent2Spacing.s,
        children: [
          _icon(Fluent2Icons.dismiss, w.cancel, onCancel),
          Expanded(child: bars),
          Text(length, style: quiet(context)),
          _icon(Fluent2Icons.sendFilled, w.send, onSend),
        ],
      ),
    ],
  );

  // How far the list reaches past the page's gutters, so that the cards'
  // shadows are whole: on a phone to the screen's edges.
  static double _reach(BuildContext context) =>
      AssistantPage.onPhone(context) ? 16 : 8 + WideWindow.beside(context);

  @override
  EdgeInsets talkPadding(BuildContext context) => EdgeInsets.symmetric(
    horizontal: _reach(context),
    vertical: Fluent2Spacing.xxl,
  );

  // The talk ends at a line over the field, as a page does over its footer:
  // on a phone from edge to edge, on a desktop as long as the field is wide.
  @override
  Widget frame(
    BuildContext context, {
    required Widget talk,
    required Widget field,
  }) => LayoutBuilder(
    builder: (context, box) {
      final phone = AssistantPage.onPhone(context);
      final wide = box.maxWidth + 2 * _reach(context);
      final line = phone
          ? wide
          : math.min(box.maxWidth, AssistantPage.maxWidth);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: OverflowBox(minWidth: wide, maxWidth: wide, child: talk),
          ),
          SizedBox(
            height: 1,
            child: OverflowBox(
              minWidth: line,
              maxWidth: line,
              child: ColoredBox(
                color: context.fluent2Theme.colors.neutralStroke2,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(
              top: Fluent2Spacing.m,
              bottom: Fluent2Spacing.s,
            ),
            child: field,
          ),
        ],
      );
    },
  );
}
