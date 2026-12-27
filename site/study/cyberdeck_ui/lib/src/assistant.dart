part of '../stint_cyberdeck.dart';

extension _Assistant on _WorkspaceState {
  // The page ends above the keyboard, so the screen needn't.
  Widget assistant() => AboveKeyboard(
    child: MediaQuery.removeViewInsets(
      context: context,
      removeBottom: true,
      child: c.state == DataState.ready
          ? AssistantPage(model: c, kit: _CyberdeckAssistant(_assistantScreen))
          : _assistantScreen(
              Padding(
                padding: EdgeInsets.all(_CyberdeckAssistant.margin(context)),
                child: dataBody(SizedBox.shrink),
              ),
            ),
    ),
  );

  /// [bar] over the window, its trim at the window's start: what stands on it
  /// keeps to the page.
  Widget _overPage(CyberdeckAppBar bar) => Builder(
    builder: (context) {
      final beside = WideWindow.beside(context);
      if (beside == 0) return bar;
      final side = beside + _CyberdeckAssistant.margin(context);
      return CyberdeckTheme(
        data: CyberdeckTheme.of(context).copyWith(
          appBarStyle: CyberdeckStyle(
            padding: WidgetStatePropertyAll(
              EdgeInsetsDirectional.fromSTEB(side, 14, side - 8, 14),
            ),
          ),
        ),
        child: bar,
      );
    },
  );

  Widget _assistantScreen(Widget body, {Widget? footer}) => CyberdeckScreen(
    topBar: ListenableBuilder(
      listenable: c.assistant,
      builder: (_, _) => _overPage(
        CyberdeckAppBar(
          title: Text(w.assistant),
          actions: [
            if (c.assistant.entries.isNotEmpty)
              glyphKey(LucideIcons.squarePen, w.newChat, c.assistant.newChat),
            command,
          ],
        ),
      ),
    ),
    scroll: false,
    maxWidth: double.infinity,
    style: RawStyle.from(padding: EdgeInsets.zero),
    body: body,
    footer: footer,
  );
}

/// The Assistant page in Cyberdeck's parts.
class _CyberdeckAssistant extends AssistantKit {
  const _CyberdeckAssistant(this.screen);

  /// The page's screen, with the field at its foot.
  final Widget Function(Widget body, {Widget? footer}) screen;

  CyberdeckThemeData _t(BuildContext context) => CyberdeckTheme.of(context);

  static double margin(BuildContext context) =>
      CyberdeckSpacing.pageMargin(MediaQuery.sizeOf(context).width);

  @override
  TextStyle body(BuildContext context) => _t(context).textTheme.body;
  @override
  TextStyle quiet(BuildContext context) => _t(context).textTheme.secondary;
  @override
  TextStyle strong(BuildContext context) => _t(context).textTheme.bodyStrong;
  @override
  TextStyle greeting(BuildContext context) => _t(context).textTheme.title;

  @override
  Widget swap<T>(
    T value,
    RawSwapBuilder<T> builder, {
    AlignmentGeometry at = AlignmentDirectional.topStart,
  }) => CyberdeckSwap<T>(value: value, builder: builder, alignment: at);

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
    double spacing = 0,
  }) => CyberdeckAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: builder,
    spacing: spacing,
  );

  @override
  Widget mark(RawWorkState state, {String? label}) =>
      CyberdeckWorkMark(state: state, semanticLabel: label);

  @override
  Widget count(int value, String Function(num value) format, TextStyle style) =>
      CyberdeckCounter(value: value, format: format, textStyle: style);

  @override
  Widget arriving(
    InlineSpan span, {
    required bool done,
    required bool isNew,
    required TextStyle style,
  }) => CyberdeckArrivingText.rich(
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
    required EdgeInsetsDirectional wayIn,
    required ScrollController controller,
    required int newCount,
    required ValueChanged<bool> onFollowing,
    required Widget child,
  }) => Builder(
    // The way back stands on the page's own edge.
    builder: (context) => CyberdeckFollowEnd(
      style: RawStyle.from(padding: wayIn.copyWith(bottom: 12)),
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
      CyberdeckCodeBlock.lines(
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
  }) => CyberdeckSoundBars(
    levels: levels,
    position: position,
    duration: length,
    onSeek: onSeek,
    semanticLabel: w.voiceMessage,
  );

  @override
  Widget recording(StintWords w, double level) =>
      CyberdeckSoundBars.recording(level);

  @override
  Widget said(BuildContext context, String text, {Widget? voice}) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: CyberdeckSpacing.small,
    children: [
      if (voice != null)
        CyberdeckCard(
          style: RawStyle.from(
            padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 12, 4),
          ),
          child: voice,
        ),
      SizedBox(
        width: double.infinity,
        child: CyberdeckMessageBubble(
          side: RawChatSide.outgoing,
          // What it asked for follows close under it.
          position: RawChatRunPosition.first,
          text: text,
        ),
      ),
    ],
  );

  // A disclosure has no place for a mark before its title.
  @override
  Widget fold({
    required Widget title,
    required Widget mark,
    required Widget child,
  }) => CyberdeckDisclosure(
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
      CyberdeckCard(child: child);

  @override
  Widget bars(BuildContext context, StintWords w, List<AssistantBar> bars) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return CyberdeckBarChart(
      categories: [for (final bar in bars) bar.label(w)],
      series: [
        RawChartSeries(
          label: w.logged,
          points: [
            for (final (i, bar) in bars.indexed)
              RawChartPoint(i.toDouble(), bar.value),
          ],
        ),
      ],
      semanticLabel: w.logged,
      formatY: (hours) => w.duration((hours * 60).round()),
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
  TextStyle figureStyle(BuildContext context) => _t(context).textTheme.figure;

  @override
  Widget row(
    BuildContext context, {
    required bool first,
    required Widget child,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (!first) const CyberdeckDivider(),
      Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: child),
    ],
  );

  @override
  Widget button(String label, VoidCallback onPressed, {bool main = false}) =>
      main
      ? CyberdeckButton.primary(onPressed: onPressed, child: Text(label))
      : CyberdeckButton(onPressed: onPressed, child: Text(label));

  @override
  double get quietInset => CyberdeckSpacing.small;

  @override
  Widget quietButton(
    String label,
    VoidCallback onPressed, {
    Widget? icon,
    FocusNode? focusNode,
  }) => CyberdeckButton.text(
    icon: icon,
    focusNode: focusNode,
    onPressed: onPressed,
    style: RawStyle.from(padding: EdgeInsets.symmetric(horizontal: quietInset)),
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
    final wide = !AssistantPage.onPhone(context);
    return CyberdeckButton(
      icon: Icon(_glyphs[thing]),
      onPressed: onPressed,
      style: large
          ? RawStyle.from(
              minimumSize: const Size(0, 64),
              padding: const EdgeInsets.symmetric(
                horizontal: CyberdeckSpacing.regular,
                vertical: CyberdeckSpacing.medium,
              ),
            )
          : RawStyle.from(
              minimumSize: Size(0, wide ? 32 : 40),
              padding: EdgeInsets.symmetric(horizontal: wide ? 12 : 14),
              iconSize: 16,
            ),
      child: Text(label, maxLines: large ? 4 : 1),
    );
  }

  @override
  Widget remove(String label, VoidCallback onPressed) => CyberdeckIconButton(
    icon: const Icon(LucideIcons.x),
    semanticLabel: label,
    onPressed: onPressed,
  );

  @override
  Widget play(
    StintWords w, {
    required bool playing,
    required VoidCallback onPressed,
  }) => CyberdeckIconButton(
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
  Widget waiting() => const Align(
    alignment: AlignmentDirectional.centerStart,
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: 5),
      child: CyberdeckSkeleton(width: 240, height: 14),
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
      field: CyberdeckTextField(
        controller: controller,
        focusNode: focusNode,
        hintText: w.assistantHint,
        semanticLabel: w.assistantHint,
        minLines: 1,
        maxLines: 6,
      ),
      act: CyberdeckTooltip(
        message: name,
        child: CyberdeckIconButton(
          outlined: true,
          icon: swap<IconData?>(
            glyph,
            (context, glyph) => glyph == null ? const _Stop() : Icon(glyph),
            at: Alignment.center,
          ),
          semanticLabel: name,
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
    before: CyberdeckTooltip(
      message: w.cancel,
      child: CyberdeckIconButton(
        outlined: true,
        icon: const Icon(LucideIcons.x),
        semanticLabel: w.cancel,
        onPressed: onCancel,
      ),
    ),
    field: Row(
      spacing: CyberdeckSpacing.medium,
      children: [
        Expanded(child: bars),
        Text(
          length,
          style: quiet(context)
              .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
      ],
    ),
    act: CyberdeckTooltip(
      message: w.send,
      child: CyberdeckIconButton(
        outlined: true,
        icon: const Icon(LucideIcons.arrowUp),
        semanticLabel: w.send,
        onPressed: onSend,
      ),
    ),
  );

  @override
  EdgeInsets talkPadding(BuildContext context) => EdgeInsets.symmetric(
    horizontal: margin(context),
    vertical: CyberdeckSpacing.large,
  );

  @override
  Widget frame(
    BuildContext context, {
    required Widget talk,
    required Widget field,
  }) => screen(
    ClipRect(child: talk),
    footer: SizedBox(width: double.infinity, child: field),
  );
}

/// Stop, as solid as the sign on a recorder.
class _Stop extends StatelessWidget {
  const _Stop();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color:
        IconTheme.of(context).color ?? CyberdeckTheme.of(context).colors.text,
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
    spacing: CyberdeckSpacing.small,
    children: [
      ?before,
      Expanded(child: field),
      act,
    ],
  );
}
