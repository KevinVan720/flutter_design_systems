part of '../stint_hyper.dart';

extension _Assistant on _WorkspaceState {
  /// The talk with the assistant, between a bar and a field that stand still.
  Widget assistant() => AboveKeyboard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListenableBuilder(
          listenable: c.assistant,
          builder: (context, _) => HyperAppBar(
            title: Text(w.assistant),
            automaticallyImplyLeading: false,
            actions: [
              if (c.assistant.entries.isNotEmpty)
                HyperTooltip(
                  message: w.newChat,
                  child: HyperIconButton.plain(
                    icon: const HyperIcon(HyperIcons.edit),
                    semanticLabel: w.newChat,
                    onPressed: c.assistant.newChat,
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: Builder(
            builder: (context) => MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: dataBody(
                () => AssistantPage(
                  model: c,
                  kit: _HyperAssistant(margin: margin),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// The Assistant page in the parts of Hyper.
class _HyperAssistant extends AssistantKit {
  const _HyperAssistant({required this.margin});

  /// The page's room at its sides.
  final double margin;

  // How far in from its ends the talk goes out.
  static const double _out = 16;

  // The four things as the tiles of Settings.
  static const _tiles = {
    AssistantThing.week: (HyperIcons.chart, Color(0xFF7667F8)),
    AssistantThing.monday: (HyperIcons.calendarFilled, Color(0xFFFF6700)),
    AssistantThing.brief: (HyperIcons.book, Color(0xFF17B26A)),
    AssistantThing.reminder: (HyperIcons.bell, Color(0xFF3482FF)),
  };

  HyperTextTheme _type(BuildContext context) =>
      HyperTheme.of(context).textTheme;
  HyperColors _colors(BuildContext context) => HyperTheme.of(context).colors;

  @override
  TextStyle body(BuildContext context) => _type(context).reading;
  @override
  TextStyle quiet(BuildContext context) => _type(context).secondary;
  @override
  TextStyle strong(BuildContext context) => _type(context).bodyStrong;
  @override
  TextStyle greeting(BuildContext context) => _type(context).headline;
  @override
  TextStyle figureStyle(BuildContext context) => _type(context).title;

  // A disclosure has room of its own above and below.
  @override
  double get aroundWork => 4;
  @override
  double get quietInset => 10;

  @override
  Widget swap<T>(
    T value,
    RawSwapBuilder<T> builder, {
    AlignmentGeometry at = AlignmentDirectional.topStart,
  }) => HyperSwap<T>(value: value, builder: builder, alignment: at);

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
    double spacing = 0,
  }) => HyperAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: builder,
    spacing: spacing,
  );

  @override
  Widget mark(RawWorkState state, {String? label}) =>
      HyperWorkMark(state: state, semanticLabel: label);

  @override
  Widget count(int value, String Function(num value) format, TextStyle style) =>
      HyperCounter(value: value, format: format, textStyle: style);

  @override
  Widget arriving(
    InlineSpan span, {
    required bool done,
    required bool isNew,
    required TextStyle style,
  }) =>
      HyperArrivingText.rich(span, done: done, isNew: isNew, textStyle: style);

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
    builder: (context) => HyperFollowEnd(
      keepInView: question,
      // The figures of a card stand at its end: on a phone the way back is in
      // the free middle between them and their names.
      alignment: AssistantPage.onPhone(context)
          ? Alignment.bottomCenter
          : wayAt,
      controller: controller,
      newCount: newCount,
      onFollowingChanged: onFollowing,
      // On the column's edge.
      style: HyperStyle(
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: margin, vertical: 12),
        ),
      ),
      child: child,
    ),
  );

  @override
  Widget change(BuildContext context, StintWords w, List<RawCodeLine> lines) =>
      HyperCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: HyperStyle(
          textStyle: WidgetStatePropertyAll(
            _type(context).reading.copyWith(height: 1.6),
          ),
        ),
      );

  @override
  Widget sound(
    StintWords w,
    List<double> levels, {
    required Duration position,
    required Duration length,
    required ValueChanged<Duration> onSeek,
  }) => HyperSoundBars(
    levels: levels,
    position: position,
    duration: length,
    onSeek: onSeek,
    semanticLabel: w.voiceMessage,
  );

  @override
  Widget recording(StintWords w, double level) =>
      HyperSoundBars.recording(level);

  @override
  Widget said(BuildContext context, String text, {Widget? voice}) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: 6,
    children: [
      if (voice != null)
        HyperCard(
          style: const HyperStyle(
            padding: WidgetStatePropertyAll(
              EdgeInsetsDirectional.fromSTEB(6, 4, 16, 4),
            ),
          ),
          child: DefaultTextStyle(style: quiet(context), child: voice),
        ),
      SizedBox(
        width: double.infinity,
        child: HyperChatBubble(side: HyperChatSide.outgoing, text: text),
      ),
    ],
  );

  @override
  Widget fold({
    required Widget title,
    required Widget mark,
    required Widget child,
  }) => Builder(
    builder: (context) => HyperDisclosure(
      title: title,
      leading: mark,
      // Its mark stands on the edge of the answer's words, and it is quieter
      // than the answer.
      style: HyperStyle(
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(vertical: 8),
        ),
        minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
        textStyle: WidgetStatePropertyAll(
          quiet(context).copyWith(fontSize: 15),
        ),
      ),
      child: child,
    ),
  );

  @override
  Widget card(BuildContext context, Widget child) => HyperCard(child: child);

  @override
  Widget bars(BuildContext context, StintWords w, List<AssistantBar> bars) =>
      Semantics(
        container: true,
        label: [for (final bar in bars) bar.spoken(w)].join(w.listSeparator),
        excludeSemantics: true,
        child: _Bars(
          grows: true,
          height: 132 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.4),
          [
            for (final bar in bars)
              (
                value: bar.value,
                now: bar.now,
                name: bar.label(w),
                letter: bar.short(w),
                spoken: bar.spoken(w),
              ),
          ],
        ),
      );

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
  Widget row(
    BuildContext context, {
    required bool first,
    required Widget child,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      if (!first) const HyperDivider(),
      Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: child),
    ],
  );

  @override
  Widget button(String label, VoidCallback onPressed, {bool main = false}) =>
      main
      ? HyperButton.primary(
          size: HyperButtonSize.medium,
          onPressed: onPressed,
          child: Text(label),
        )
      : HyperButton(
          size: HyperButtonSize.medium,
          onPressed: onPressed,
          child: Text(label),
        );

  @override
  Widget quietButton(
    String label,
    VoidCallback onPressed, {
    Widget? icon,
    FocusNode? focusNode,
  }) => Builder(
    builder: (context) => HyperButton.text(
      size: HyperButtonSize.small,
      icon: icon,
      focusNode: focusNode,
      onPressed: onPressed,
      style: _small(context, room: 10),
      child: Text(label),
    ),
  );

  // A button beside words: 32 high under a pointer, 40 under a finger.
  static HyperStyle _small(BuildContext context, {required double room}) =>
      HyperStyle(
        minimumSize: WidgetStatePropertyAll(Size(0, _touch(context) ? 40 : 32)),
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: room, vertical: 5),
        ),
      );

  // As large a face for an icon alone.
  static HyperStyle _smallIcon(BuildContext context) => HyperStyle(
    minimumSize: WidgetStatePropertyAll(Size.square(_touch(context) ? 40 : 32)),
  );

  @override
  Widget offer(
    BuildContext context,
    AssistantThing thing,
    String label,
    VoidCallback onPressed, {
    required bool large,
  }) {
    final (icon, color) = _tiles[thing]!;
    if (!large) {
      return HyperButton(
        size: HyperButtonSize.small,
        icon: HyperIcon(icon),
        onPressed: onPressed,
        style: _small(context, room: 14),
        child: Text(label),
      );
    }
    // A card that gives way under the finger, as those of Today do.
    return HyperCard(
      onTap: onPressed,
      child: Row(
        spacing: 14,
        children: [
          HyperTile(icon: HyperIcon(icon), color: color),
          Expanded(child: Text(label, style: _type(context).bodyStrong)),
        ],
      ),
    );
  }

  @override
  Widget remove(String label, VoidCallback onPressed) => Builder(
    builder: (context) => HyperTooltip(
      message: label,
      child: HyperIconButton.plain(
        icon: HyperIcon(
          HyperIcons.close,
          size: 18,
          color: _colors(context).mark,
        ),
        semanticLabel: label,
        onPressed: onPressed,
        style: _smallIcon(context),
      ),
    ),
  );

  @override
  Widget play(
    StintWords w, {
    required bool playing,
    required VoidCallback onPressed,
  }) => Builder(
    builder: (context) => HyperIconButton.plain(
      icon: swap<bool>(
        playing,
        (context, playing) =>
            HyperIcon(playing ? HyperIcons.pause : HyperIcons.play),
        at: Alignment.center,
      ),
      semanticLabel: playing ? w.pause : w.play,
      onPressed: onPressed,
      style: _smallIcon(context),
    ),
  );

  @override
  Widget copyIcon({required bool copied}) =>
      HyperIcon(copied ? HyperIcons.check : HyperIcons.copy);

  @override
  Widget waiting() => const HyperSkeleton.text();

  // One button at the field's end: it speaks while there is nothing to send,
  // and stops an answer that comes.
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
    final text = controller.text.trim();
    final (icon, label, act) = busy
        ? (HyperIcons.stop, w.stopTimer, onStop)
        : text.isEmpty
        ? (HyperIcons.microphone, w.speak, onVoice)
        : (
            HyperIcons.arrowUp,
            w.send,
            () {
              controller.clear();
              onSend(text);
            },
          );
    final theme = HyperTheme.of(context);
    return HyperTextField(
      controller: controller,
      focusNode: focusNode,
      hintText: w.assistantHint,
      semanticLabel: w.assistantHint,
      minLines: 1,
      maxLines: 6,
      // A card with the corners of one.
      style: HyperStyle(
        backgroundColor: WidgetStatePropertyAll(theme.colors.card),
        minimumSize: const WidgetStatePropertyAll(Size(0, _fieldHeight)),
        borderRadius: const WidgetStatePropertyAll(
          BorderRadius.all(Radius.circular(20)),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsetsDirectional.fromSTEB(17, 16, 10, 16),
        ),
        textStyle: WidgetStatePropertyAll(_type(context).reading),
      ),
      trailing: HyperFieldButton(
        icon: swap<HyperIconData>(
          icon,
          (context, icon) => HyperIcon(icon),
          at: Alignment.center,
        ),
        semanticLabel: label,
        onPressed: act,
        style: HyperStyle(
          iconColor: WidgetStatePropertyAll(
            busy || text.isEmpty
                ? theme.colors.ink
                : theme.feel.accent ?? theme.colors.accent,
          ),
        ),
      ),
    );
  }

  static const double _fieldHeight = 58;

  @override
  Widget speaking(
    BuildContext context,
    StintWords w, {
    required Widget bars,
    required String length,
    required VoidCallback onCancel,
    required VoidCallback onSend,
  }) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: _fieldHeight),
    child: HyperCard(
      style: const HyperStyle(
        borderRadius: WidgetStatePropertyAll(
          BorderRadius.all(Radius.circular(20)),
        ),
        padding: WidgetStatePropertyAll(EdgeInsets.all(7)),
      ),
      child: Row(
        spacing: 12,
        children: [
          HyperIconButton.plain(
            icon: const HyperIcon(HyperIcons.close),
            semanticLabel: w.cancel,
            onPressed: onCancel,
          ),
          Expanded(child: bars),
          Text(
            length,
            style: quiet(context)
                .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
          HyperIconButton.primary(
            icon: const HyperIcon(HyperIcons.arrowUp, weight: 2.2),
            semanticLabel: w.send,
            onPressed: onSend,
          ),
        ],
      ),
    ),
  );

  @override
  EdgeInsets talkPadding(BuildContext context) =>
      EdgeInsets.symmetric(horizontal: margin, vertical: 20);

  @override
  Widget frame(
    BuildContext context, {
    required Widget talk,
    required Widget field,
  }) {
    final media = MediaQuery.of(context);
    // Over a phone's bar, or over its keyboard, which covers the bar.
    final foot = math.max(0.0, media.padding.bottom - media.viewInsets.bottom);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              talk,
              const _GoesOut(top: true),
              const _GoesOut(top: false),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            margin,
            0,
            margin,
            foot + (AssistantPage.onPhone(context) ? 8 : 20),
          ),
          child: field,
        ),
      ],
    );
  }
}

// The page's grey over an end of the talk, so that it goes out softly.
class _GoesOut extends StatelessWidget {
  const _GoesOut({required this.top});
  final bool top;

  @override
  Widget build(BuildContext context) {
    final page = HyperTheme.of(context).colors.page;
    return Align(
      alignment: top ? Alignment.topCenter : Alignment.bottomCenter,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: top ? Alignment.topCenter : Alignment.bottomCenter,
              end: top ? Alignment.bottomCenter : Alignment.topCenter,
              colors: [page, page.withValues(alpha: 0)],
            ),
          ),
          child: const SizedBox(
            width: double.infinity,
            height: _HyperAssistant._out,
          ),
        ),
      ),
    );
  }
}
