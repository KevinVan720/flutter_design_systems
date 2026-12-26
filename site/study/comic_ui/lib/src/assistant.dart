part of '../stint_comic.dart';

extension _Assistant on _WorkspaceState {
  // The page ends above the keyboard, so the screen needn't.
  Widget assistant() => AboveKeyboard(
    child: MediaQuery.removeViewInsets(
      context: context,
      removeBottom: true,
      child: ComicScaffold(
        topBar: WideBar(
          strip: const ComicAppBar(title: SizedBox.shrink()),
          child: ListenableBuilder(
            listenable: c.assistant,
            builder: (_, _) => ComicAppBar(
              title: Text(w.assistant),
              actions: [
                if (c.assistant.entries.isNotEmpty)
                  icon(LucideIcons.squarePen, w.newChat, c.assistant.newChat),
                commands,
              ],
            ),
          ),
        ),
        scroll: false,
        fullBleed: true,
        body: c.state == DataState.ready
            ? AssistantPage(model: c, kit: const _ComicAssistant())
            : Padding(
                padding: EdgeInsets.all(_ComicAssistant.margin(context)),
                child: data(SizedBox.shrink),
              ),
      ),
    ),
  );
}

/// The Assistant page in Comic's parts.
class _ComicAssistant extends AssistantKit {
  const _ComicAssistant();

  ComicThemeData _t(BuildContext context) => context.comicTheme;

  static double margin(BuildContext context) =>
      AssistantPage.onPhone(context) ? ComicSpace.near : ComicSpace.room;

  @override
  TextStyle body(BuildContext context) => _t(context).type.body;
  @override
  TextStyle quiet(BuildContext context) => _t(context).type.meta;
  @override
  TextStyle strong(BuildContext context) => _t(context).type.title;
  @override
  TextStyle greeting(BuildContext context) => _t(context).type.section;

  @override
  Widget swap<T>(
    T value,
    RawSwapBuilder<T> builder, {
    AlignmentGeometry at = AlignmentDirectional.topStart,
  }) => ComicSwap<T>(value: value, builder: builder, alignment: at);

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
    double spacing = 0,
  }) => ComicAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: builder,
    spacing: spacing,
  );

  @override
  Widget mark(RawWorkState state, {String? label}) =>
      ComicWorkMark(state: state, semanticLabel: label);

  @override
  Widget count(int value, String Function(num value) format, TextStyle style) =>
      ComicCounter(value: value, format: format, textStyle: style);

  @override
  Widget arriving(
    InlineSpan span, {
    required bool done,
    required bool isNew,
    required TextStyle style,
  }) =>
      ComicArrivingText.rich(span, done: done, isNew: isNew, textStyle: style);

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
    builder: (context) => ComicFollowEnd(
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
      ComicCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: ComicStyle(textStyle: WidgetStatePropertyAll(body(context))),
      );

  @override
  Widget sound(
    StintWords w,
    List<double> levels, {
    required Duration position,
    required Duration length,
    required ValueChanged<Duration> onSeek,
  }) => ComicSoundBars(
    levels: levels,
    position: position,
    duration: length,
    onSeek: onSeek,
    semanticLabel: w.voiceMessage,
  );

  @override
  Widget recording(StintWords w, double level) =>
      ComicSoundBars.recording(level);

  @override
  Widget said(BuildContext context, String text, {Widget? voice}) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: ComicSpace.close,
    children: [
      if (voice != null)
        ComicPanel(
          compact: true,
          shrinkWrap: true,
          padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 12, 4),
          child: voice,
        ),
      SizedBox(
        width: double.infinity,
        child: ComicMessageBubble(side: RawChatSide.outgoing, text: text),
      ),
    ],
  );

  // A disclosure has no place for a mark before its title.
  @override
  Widget fold({
    required Widget title,
    required Widget mark,
    required Widget child,
  }) => ComicDisclosure(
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
  Widget card(BuildContext context, Widget child) => ComicPanel(child: child);

  @override
  Widget bars(BuildContext context, StintWords w, List<AssistantBar> bars) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return ComicBarChart(
      labels: [for (final bar in bars) bar.label(w)],
      series: [
        ComicChartSeries(w.logged, [for (final bar in bars) bar.value]),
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
  TextStyle figureStyle(BuildContext context) => _t(context).type.number(28);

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
                color: _t(context).colors.divider,
                width: _t(context).rule(),
              ),
            ),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: child,
    ),
  );

  @override
  Widget button(String label, VoidCallback onPressed, {bool main = false}) =>
      main
      ? ComicButton.filled(
          onPressed: onPressed,
          style: _oneLine,
          child: Text(label),
        )
      : ComicButton(onPressed: onPressed, style: _oneLine, child: Text(label));

  /// A button as wide as its words, as far as there is room.
  static const _oneLine = ComicStyle(
    maximumSize: WidgetStatePropertyAll(Size.infinite),
  );

  @override
  Widget quietButton(
    String label,
    VoidCallback onPressed, {
    Widget? icon,
    FocusNode? focusNode,
  }) => ComicButton.text(
    icon: icon,
    focusNode: focusNode,
    onPressed: onPressed,
    child: Text(label),
  );

  static const _signs = {
    AssistantThing.week: LucideIcons.chartColumn,
    AssistantThing.monday: LucideIcons.calendarPlus,
    AssistantThing.brief: LucideIcons.scissorsLineDashed,
    AssistantThing.reminder: ComicGlyphs.bell,
  };

  @override
  Widget offer(
    BuildContext context,
    AssistantThing thing,
    String label,
    VoidCallback onPressed, {
    required bool large,
  }) {
    // A button keeps to its words: what is to be picked is a panel, in the
    // tint of what the reader says.
    if (large) {
      return ComicPanel(
        fill: ComicPanelFill.currentUserDots,
        onPressed: onPressed,
        semanticLabel: label,
        padding: const EdgeInsets.symmetric(
          horizontal: ComicSpace.gap,
          vertical: ComicSpace.near,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 36),
          child: Row(
            spacing: ComicSpace.near,
            children: [
              Icon(_signs[thing], size: 24),
              Expanded(child: Text(label, style: strong(context))),
            ],
          ),
        ),
      );
    }
    final wide = !AssistantPage.onPhone(context);
    return ComicButton(
      icon: Icon(_signs[thing]),
      onPressed: onPressed,
      style: ComicButton.styleFrom(
        minimumSize: Size(0, wide ? 32 : 40),
        padding: EdgeInsets.symmetric(horizontal: wide ? 10 : 14),
        iconSize: 16,
      ).merge(_oneLine),
      child: Text(label),
    );
  }

  @override
  Widget remove(String label, VoidCallback onPressed) => ComicIconButton(
    const Icon(ComicGlyphs.x),
    semanticLabel: label,
    onPressed: onPressed,
  );

  @override
  Widget play(
    StintWords w, {
    required bool playing,
    required VoidCallback onPressed,
  }) => ComicIconButton(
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
      Icon(copied ? ComicGlyphs.check : LucideIcons.copy);

  @override
  Widget waiting() => const Align(
    alignment: AlignmentDirectional.centerStart,
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: 5),
      child: ComicSkeleton(width: 240, height: 14),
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
        ? (ComicGlyphs.microphone, w.speak, onVoice)
        : (LucideIcons.arrowUp, w.send, () => onSend(words));
    return _Line(
      field: ComicTextField(
        controller: controller,
        focusNode: focusNode,
        labelText: w.assistantHint,
        showLabel: false,
        hintText: w.assistantHint,
        minLines: 1,
        maxLines: 6,
      ),
      act: _tip(
        name,
        ComicIconButton(
          swap<IconData?>(
            glyph,
            (context, glyph) => glyph == null ? const _Stop() : Icon(glyph),
            at: Alignment.center,
          ),
          semanticLabel: name,
          size: _key,
          onPressed: act,
        ),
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
    field: ComicPanel(
      compact: true,
      padding: const EdgeInsetsDirectional.only(end: ComicSpace.near),
      child: Row(
        spacing: ComicSpace.close,
        children: [
          // Without a frame of its own: it stands in the panel's.
          ComicIconButton(
            const Icon(ComicGlyphs.x),
            semanticLabel: w.cancel,
            style: ComicStyle(
              side: const WidgetStatePropertyAll(BorderSide.none),
            ),
            onPressed: onCancel,
          ),
          Expanded(child: bars),
          Text(length, style: quiet(context).tabular),
        ],
      ),
    ),
    act: _tip(
      w.send,
      ComicIconButton(
        const Icon(LucideIcons.arrowUp),
        semanticLabel: w.send,
        size: _key,
        onPressed: onSend,
      ),
    ),
  );

  /// As tall as ComicSendButton, beside a field of one line.
  static const _key = 46.0;

  // The talk ends where the bar and the field begin, on a rule at each.
  @override
  EdgeInsets talkPadding(BuildContext context) => EdgeInsets.symmetric(
    horizontal: margin(context),
    vertical: ComicSpace.room,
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
      DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: _t(context).colors.darkModeLine,
              width: _t(context).borderWidth(3),
            ),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            margin(context),
            ComicSpace.gap,
            margin(context),
            ComicSpace.near,
          ),
          child: field,
        ),
      ),
    ],
  );
}

/// Stop, as solid as the sign on a recorder.
class _Stop extends StatelessWidget {
  const _Stop();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: IconTheme.of(context).color ?? context.comicTheme.colors.text,
    child: const SizedBox.square(dimension: 12),
  );
}

/// The field, or what stands in its place, and the one button after it.
class _Line extends StatelessWidget {
  const _Line({required this.field, required this.act});

  final Widget field, act;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: ComicSpace.close,
    children: [
      Expanded(child: field),
      act,
    ],
  );
}
