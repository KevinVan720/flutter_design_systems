part of '../stint_retro_desktop.dart';

extension _Assistant on _WorkspaceState {
  Widget assistant() => AboveKeyboard(
    child: LayoutBuilder(
      builder: (context, box) => _Pane(
        scroll: false,
        window: RetroDesktopWindow(
          title: Text(w.assistant),
          icon: const Icon(LucideIcons.sparkles),
          fills: true,
          // In a short window the talk has the foot's room, and the File menu a
          // new chat.
          statusAction:
              box.maxHeight < MediaQuery.textScalerOf(context).scale(300)
              ? null
              : ListenableBuilder(
                  listenable: c.assistant,
                  builder: (_, _) => RetroDesktopButton(
                    Text(w.newChat),
                    onPressed: c.assistant.entries.isEmpty
                        ? null
                        : c.assistant.newChat,
                  ),
                ),
          // The page ends above the keyboard, so the window needn't.
          child: Builder(
            builder: (context) => MediaQuery.removeViewInsets(
              context: context,
              removeBottom: true,
              child: c.state == DataState.ready
                  ? AssistantPage(model: c, kit: const _RetroDesktopAssistant())
                  : data(SizedBox.shrink),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The Assistant page in Retro Desktop's parts.
class _RetroDesktopAssistant extends AssistantKit {
  const _RetroDesktopAssistant();

  RetroDesktopThemeData _t(BuildContext context) =>
      RetroDesktopTheme.of(context);

  @override
  TextStyle body(BuildContext context) => _t(context).textTheme.body;
  @override
  TextStyle quiet(BuildContext context) => _t(context).textTheme.meta;
  @override
  TextStyle strong(BuildContext context) => _t(context).textTheme.row;
  @override
  TextStyle greeting(BuildContext context) => _t(context).textTheme.head;

  @override
  Widget swap<T>(
    T value,
    RawSwapBuilder<T> builder, {
    AlignmentGeometry at = AlignmentDirectional.topStart,
  }) => RetroDesktopSwap<T>(value: value, builder: builder, alignment: at);

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
    double spacing = 0,
  }) => RetroDesktopAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: builder,
    spacing: spacing,
  );

  @override
  Widget mark(RawWorkState state, {String? label}) =>
      RetroDesktopWorkMark(state: state, semanticLabel: label);

  @override
  Widget count(int value, String Function(num value) format, TextStyle style) =>
      RetroDesktopCounter(value: value, format: format, textStyle: style);

  @override
  Widget arriving(
    InlineSpan span, {
    required bool done,
    required bool isNew,
    required TextStyle style,
  }) => RetroDesktopArrivingText.rich(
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
    builder: (context) => RetroDesktopFollowEnd(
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
      RetroDesktopCodeBlock.lines(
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
  }) => RetroDesktopSoundBars(
    levels: levels,
    position: position,
    duration: length,
    onSeek: onSeek,
    semanticLabel: w.voiceMessage,
  );

  @override
  Widget recording(StintWords w, double level) =>
      RetroDesktopSoundBars.recording(level);

  @override
  Widget said(BuildContext context, String text, {Widget? voice}) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: RetroDesktopSpacing.s8,
    children: [
      if (voice != null)
        RetroDesktopSurface(
          padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 12, 4),
          child: voice,
        ),
      SizedBox(
        width: double.infinity,
        child: RetroDesktopMessageBubble(
          outgoing: true,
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
  }) => RetroDesktopDisclosure(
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
      RetroDesktopSurface(child: child);

  @override
  Widget bars(BuildContext context, StintWords w, List<AssistantBar> bars) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return RetroDesktopBarChart(
      labels: [for (final bar in bars) bar.label(w)],
      series: [
        RetroDesktopChartSeries(w.logged, [for (final bar in bars) bar.value]),
      ],
      format: (hours) => w.duration((hours * 60).round()),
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
  TextStyle figureStyle(BuildContext context) => _t(context).textTheme.big;

  @override
  Widget row(
    BuildContext context, {
    required bool first,
    required Widget child,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (!first) const RetroDesktopDivider(),
      Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: child),
    ],
  );

  @override
  Widget button(String label, VoidCallback onPressed, {bool main = false}) =>
      RetroDesktopButton(
        Text(label),
        isDefaultAction: main,
        onPressed: onPressed,
      );

  @override
  Widget quietButton(
    String label,
    VoidCallback onPressed, {
    Widget? icon,
    FocusNode? focusNode,
  }) => RetroDesktopButton.text(
    Text(label),
    icon: icon,
    focusNode: focusNode,
    onPressed: onPressed,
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
    // A button keeps to its words, and on a phone it sets them in its middle:
    // what is to be picked is a card of its own, its words from the start.
    if (large || AssistantPage.onPhone(context)) {
      return RetroDesktopSurface(
        floating: true,
        onPressed: onPressed,
        semanticLabel: label,
        padding: EdgeInsets.symmetric(
          horizontal: large ? RetroDesktopSpacing.s16 : RetroDesktopSpacing.s12,
          vertical: large ? RetroDesktopSpacing.s12 : RetroDesktopSpacing.s8,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: large ? 36 : 24),
          child: Row(
            // A small one is as wide as its words.
            mainAxisSize: large ? MainAxisSize.max : MainAxisSize.min,
            spacing: large ? RetroDesktopSpacing.s12 : RetroDesktopSpacing.s8,
            children: [
              Icon(_glyphs[thing], size: large ? 24 : 16),
              Flexible(
                fit: large ? FlexFit.tight : FlexFit.loose,
                child: Text(label, style: _t(context).textTheme.chrome),
              ),
            ],
          ),
        ),
      );
    }
    return RetroDesktopButton(
      Text(label),
      icon: Icon(_glyphs[thing]),
      wide: true,
      onPressed: onPressed,
      style: RawStyle.from(
        minimumSize: const Size(0, 32),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        iconSize: 16,
      ),
    );
  }

  @override
  Widget remove(String label, VoidCallback onPressed) => RetroDesktopIconButton(
    const Icon(LucideIcons.x),
    semanticLabel: label,
    onPressed: onPressed,
  );

  @override
  Widget play(
    StintWords w, {
    required bool playing,
    required VoidCallback onPressed,
  }) => RetroDesktopIconButton(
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
  Widget waiting() => const Align(
    alignment: AlignmentDirectional.centerStart,
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: 5),
      child: RetroDesktopSkeleton(width: 240, lines: 1),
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
      field: RetroDesktopTextField(
        controller: controller,
        focusNode: focusNode,
        hintText: w.assistantHint,
        // As wide as the talk, not a form's field.
        style: const RetroDesktopStyle(
          maximumSize: WidgetStatePropertyAll(Size.infinite),
        ),
      ),
      act: _Tool(
        name,
        swap<IconData?>(
          glyph,
          (context, glyph) => glyph == null ? const _Stop() : Icon(glyph),
          at: Alignment.center,
        ),
        act,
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
    before: _Tool(w.cancel, const Icon(LucideIcons.x), onCancel),
    field: Row(
      spacing: RetroDesktopSpacing.s12,
      children: [
        Expanded(child: bars),
        Text(
          length,
          style: quiet(context)
              .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
      ],
    ),
    act: _Tool(w.send, const Icon(LucideIcons.arrowUp), onSend),
  );

  // The talk stands in a well of its own.
  @override
  EdgeInsets talkPadding(BuildContext context) =>
      const EdgeInsets.symmetric(horizontal: 12, vertical: 16);

  @override
  Widget frame(
    BuildContext context, {
    required Widget talk,
    required Widget field,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: RetroDesktopWell(padding: EdgeInsets.zero, child: talk),
      ),
      const SizedBox(height: RetroDesktopSpacing.s8),
      field,
    ],
  );
}

/// A key on the window, its name on hover and keyboard focus.
class _Tool extends StatelessWidget {
  const _Tool(this.name, this.icon, this.onPressed);

  final String name;
  final Widget icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => RetroDesktopTooltip(
    message: name,
    child: RetroDesktopIconButton(
      icon,
      semanticLabel: name,
      onPressed: onPressed,
    ),
  );
}

/// Stop, as solid as the sign on a recorder.
class _Stop extends StatelessWidget {
  const _Stop();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color:
        IconTheme.of(context).color ??
        RetroDesktopTheme.of(context).colors.text,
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
    spacing: RetroDesktopSpacing.s8,
    children: [
      ?before,
      Expanded(child: field),
      act,
    ],
  );
}
