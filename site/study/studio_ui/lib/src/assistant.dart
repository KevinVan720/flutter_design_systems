part of '../stint_studio.dart';

extension _Assistant on _WorkspaceState {
  // The page ends above the keyboard, so the screen needn't.
  Widget assistant() => AboveKeyboard(
    child: MediaQuery.removeViewInsets(
      context: context,
      removeBottom: true,
      child: StudioScreen(
        topBar: ListenableBuilder(
          listenable: c.assistant,
          builder: (_, _) => StudioAppBar(
            title: Text(w.assistant),
            automaticallyImplyLeading: false,
            actions: [
              if (c.assistant.entries.isNotEmpty)
                StudioIconButton(
                  icon: const Icon(LucideIcons.squarePen),
                  tooltip: w.newChat,
                  onPressed: c.assistant.newChat,
                ),
              command,
            ],
          ),
        ),
        scroll: false,
        fullBleed: true,
        body: c.state == DataState.ready
            ? AssistantPage(model: c, kit: const _StudioAssistant())
            : Padding(
                padding: EdgeInsets.all(_StudioAssistant.margin(context)),
                child: data(SizedBox.shrink),
              ),
      ),
    ),
  );
}

/// The Assistant page in Studio's parts.
class _StudioAssistant extends AssistantKit {
  const _StudioAssistant();

  StudioThemeData _t(BuildContext context) => StudioTheme.of(context);

  static double margin(BuildContext context) =>
      StudioSpacing.pageMargin(MediaQuery.sizeOf(context).width);

  // On the rack's metal its words are printed, not lit.
  TextStyle _printed(BuildContext context, TextStyle style) =>
      style.copyWith(color: _t(context).colors.legend);

  @override
  TextStyle body(BuildContext context) =>
      _printed(context, _t(context).textTheme.body);
  @override
  TextStyle quiet(BuildContext context) =>
      _t(context).textTheme.secondary
          .copyWith(color: _t(context).colors.legendMuted);
  @override
  TextStyle strong(BuildContext context) => _t(context).textTheme.title;
  @override
  TextStyle greeting(BuildContext context) =>
      _printed(context, _t(context).textTheme.headline);

  @override
  double get quietInset => StudioSpacing.small;

  @override
  Widget swap<T>(
    T value,
    RawSwapBuilder<T> builder, {
    AlignmentGeometry at = AlignmentDirectional.topStart,
  }) => StudioSwap<T>(value: value, builder: builder, alignment: at);

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
    double spacing = 0,
  }) => StudioAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: builder,
    spacing: spacing,
  );

  @override
  Widget mark(RawWorkState state, {String? label}) =>
      StudioWorkMark(state: state, semanticLabel: label);

  // A figure lights up in a window of its own.
  @override
  Widget count(int value, String Function(num value) format, TextStyle style) =>
      StudioDisplay(
        readout: true,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: StudioCounter(value: value, format: format, textStyle: style),
      );

  @override
  Widget arriving(
    InlineSpan span, {
    required bool done,
    required bool isNew,
    required TextStyle style,
  }) =>
      StudioArrivingText.rich(span, done: done, isNew: isNew, textStyle: style);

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
    builder: (context) => StudioFollowEnd(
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
      StudioCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: RawStyle.from(textStyle: _t(context).textTheme.body),
      );

  @override
  Widget sound(
    StintWords w,
    List<double> levels, {
    required Duration position,
    required Duration length,
    required ValueChanged<Duration> onSeek,
  }) => StudioSoundBars(
    levels: levels,
    position: position,
    duration: length,
    onSeek: onSeek,
    semanticLabel: w.voiceMessage,
  );

  @override
  Widget recording(StintWords w, double level) =>
      StudioSoundBars.recording(level);

  @override
  Widget said(BuildContext context, String text, {Widget? voice}) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: StudioSpacing.small,
    children: [
      if (voice != null)
        StudioPanel(
          padding: const EdgeInsetsDirectional.fromSTEB(6, 6, 14, 6),
          child: voice,
        ),
      SizedBox(
        width: double.infinity,
        child: StudioMessageBubble(
          outgoing: true,
          // What it asked for follows close under it.
          position: RawChatRunPosition.first,
          text: text,
        ),
      ),
    ],
  );

  // A disclosure has no place for a mark before its heading.
  @override
  Widget fold({
    required Widget title,
    required Widget mark,
    required Widget child,
  }) => StudioDisclosure(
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
  Widget card(BuildContext context, Widget child) => StudioPanel(
    padding: const EdgeInsets.all(StudioSpacing.regular),
    child: child,
  );

  @override
  Widget bars(BuildContext context, StintWords w, List<AssistantBar> bars) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return LayoutBuilder(
      builder: (context, box) => SizedBox(
        height: 132 * scale.clamp(1, 1.5),
        child: _WeekMeters(
          words: w,
          bars: bars,
          shortLabels: box.maxWidth / scale < 230,
        ),
      ),
    );
  }

  @override
  Widget figure(BuildContext context, String label, Widget value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: StudioSpacing.tight,
    children: [
      Text(label, style: quiet(context)),
      value,
    ],
  );

  @override
  TextStyle figureStyle(BuildContext context) => _t(context).textTheme.readout;

  @override
  Widget row(
    BuildContext context, {
    required bool first,
    required Widget child,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (!first) const StudioGroove(),
      Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: child),
    ],
  );

  @override
  Widget button(String label, VoidCallback onPressed, {bool main = false}) =>
      main
      ? StudioButton.lit(Text(label), onPressed: onPressed)
      : StudioButton(Text(label), onPressed: onPressed);

  @override
  Widget quietButton(
    String label,
    VoidCallback onPressed, {
    Widget? icon,
    FocusNode? focusNode,
  }) => StudioButton.text(
    Text(label),
    icon: icon,
    focusNode: focusNode,
    onPressed: onPressed,
    style: RawStyle.from(padding: EdgeInsets.symmetric(horizontal: quietInset)),
  );

  static const _glyphs = {
    AssistantThing.week: LucideIcons.chartColumn,
    AssistantThing.monday: LucideIcons.calendarPlus,
    AssistantThing.brief: LucideIcons.scissorsLineDashed,
    AssistantThing.reminder: LucideIcons.bell,
  };

  // At the start each is a pad as wide as its column.
  @override
  Widget offer(
    BuildContext context,
    AssistantThing thing,
    String label,
    VoidCallback onPressed, {
    required bool large,
  }) {
    final wide = !AssistantPage.onPhone(context);
    return StudioButton(
      Text(label, maxLines: large ? 4 : 1, textAlign: TextAlign.center),
      icon: Icon(_glyphs[thing]),
      onPressed: onPressed,
      style: large
          ? RawStyle.from(
              minimumSize: const Size(0, 64),
              padding: const EdgeInsets.symmetric(
                horizontal: StudioSpacing.regular,
                vertical: StudioSpacing.medium,
              ),
            )
          : RawStyle.from(
              minimumSize: Size(0, wide ? 32 : 40),
              padding: EdgeInsets.symmetric(horizontal: wide ? 12 : 14),
              iconSize: 16,
            ),
    );
  }

  @override
  Widget remove(String label, VoidCallback onPressed) => Builder(
    builder: (context) => StudioIconButton(
      icon: const Icon(LucideIcons.x),
      tooltip: label,
      onPressed: onPressed,
      style: AssistantPage.onPhone(context)
          ? null
          : RawStyle.from(minimumSize: const Size.square(32), iconSize: 16),
    ),
  );

  @override
  Widget play(
    StintWords w, {
    required bool playing,
    required VoidCallback onPressed,
  }) => StudioIconButton(
    icon: swap<bool>(
      playing,
      (context, playing) =>
          Icon(playing ? LucideIcons.pause : LucideIcons.play),
      at: Alignment.center,
    ),
    tooltip: playing ? w.pause : w.play,
    onPressed: onPressed,
  );

  @override
  Widget copyIcon({required bool copied}) =>
      Icon(copied ? LucideIcons.check : LucideIcons.copy);

  @override
  Widget waiting() => const Align(
    alignment: AlignmentDirectional.centerStart,
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: 5),
      child: StudioSkeleton(width: 240, height: 14),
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
        ? (LucideIcons.mic, w.speak, onVoice)
        : (LucideIcons.arrowUp, w.send, () => onSend(words));
    return _Line(
      field: StudioTextField(
        controller: controller,
        focusNode: focusNode,
        hintText: w.assistantHint,
        semanticLabel: w.assistantHint,
        minLines: 1,
        maxLines: 6,
      ),
      act: StudioIconButton(
        icon: swap<IconData?>(
          glyph,
          (context, glyph) => glyph == null ? const _Stop() : Icon(glyph),
          at: Alignment.center,
        ),
        tooltip: name,
        onPressed: act,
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
    // The sound stands in its own well; its length is printed beside it.
    field: Row(
      spacing: StudioSpacing.medium,
      children: [
        Expanded(child: bars),
        Text(
          length,
          style: quiet(context)
              .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
      ],
    ),
    before: StudioIconButton(
      icon: const Icon(LucideIcons.x),
      tooltip: w.cancel,
      onPressed: onCancel,
    ),
    act: StudioIconButton(
      icon: const Icon(LucideIcons.arrowUp),
      tooltip: w.send,
      onPressed: onSend,
    ),
  );

  // The talk ends where the bar's metal and the foot's begin.
  @override
  EdgeInsets talkPadding(BuildContext context) => EdgeInsets.symmetric(
    horizontal: margin(context),
    vertical: StudioSpacing.large,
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
      StudioSurface(
        decoration: StudioDecoration(
          fill: _t(context).colors.bar,
          fillLow: _t(context).colors.barLow,
          depth: StudioDepth.level,
          radius: 0,
          brushed: true,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            margin(context),
            StudioSpacing.medium,
            margin(context),
            StudioSpacing.small,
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
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color:
          IconTheme.of(context).color ?? StudioTheme.of(context).colors.onKey,
      borderRadius: BorderRadius.circular(2),
    ),
    child: const SizedBox.square(dimension: 12),
  );
}

/// The field, or what stands in its place, and the button after it.
class _Line extends StatelessWidget {
  const _Line({this.before, required this.field, required this.act});

  final Widget? before;
  final Widget field, act;

  @override
  Widget build(BuildContext context) => Row(
    // The button stays at the foot of a field that grows.
    crossAxisAlignment: before == null
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.center,
    spacing: StudioSpacing.small,
    children: [
      ?before,
      Expanded(child: field),
      act,
    ],
  );
}
