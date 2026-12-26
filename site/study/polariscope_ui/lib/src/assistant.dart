part of '../stint_polariscope.dart';

extension _Assistant on _WorkspaceState {
  Widget assistant() => AboveKeyboard(
    child: screen(
      w.assistant,
      actions: [
        ListenableBuilder(
          listenable: c.assistant,
          builder: (context, _) => c.assistant.entries.isEmpty
              ? const SizedBox.shrink()
              : glyphKey(
                  _Glyphs.newChat,
                  w.newChat,
                  c.assistant.newChat,
                  flat: true,
                ),
        ),
        command,
      ],
      c.state == DataState.ready
          ? AssistantPage(model: c, kit: const _PolariscopeAssistant())
          : Padding(
              padding:
                  _PolariscopeAssistant.sides(context) +
                  const EdgeInsets.symmetric(vertical: 24),
              child: dataBody(() => const SizedBox.shrink()),
            ),
    ),
  );
}

/// The Assistant page in Polariscope's parts.
class _PolariscopeAssistant extends AssistantKit {
  const _PolariscopeAssistant();

  static PolariscopeThemeData _t(BuildContext context) =>
      PolariscopeTheme.of(context);

  /// The page's margins: 16 on a phone, 24 past it.
  static EdgeInsets sides(BuildContext context) => EdgeInsets.symmetric(
    horizontal: MediaQuery.sizeOf(context).width < 600 ? 16 : 24,
  );

  @override
  TextStyle body(BuildContext context) =>
      _t(context).textTheme.body.copyWith(height: 1.5);
  @override
  TextStyle quiet(BuildContext context) => _t(context).textTheme.small;
  @override
  TextStyle strong(BuildContext context) => _t(context).textTheme.heading;
  @override
  TextStyle greeting(BuildContext context) => _t(context).textTheme.display;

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
  }) => PolariscopeSwap<T>(value: value, builder: builder, alignment: at);

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
    double spacing = 0,
  }) => PolariscopeAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: builder,
    spacing: spacing,
  );

  @override
  Widget mark(RawWorkState state, {String? label}) =>
      PolariscopeWorkMark(state: state, semanticLabel: label);

  @override
  Widget count(int value, String Function(num value) format, TextStyle style) =>
      PolariscopeCounter(value: value, format: format, textStyle: style);

  @override
  Widget arriving(
    InlineSpan span, {
    required bool done,
    required bool isNew,
    required TextStyle style,
  }) => PolariscopeArrivingText.rich(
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
    builder: (context) => PolariscopeFollowEnd(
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
      PolariscopeCodeBlock.lines(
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
  }) => PolariscopeSoundBars(
    levels: levels,
    position: position,
    duration: length,
    onSeek: onSeek,
    semanticLabel: w.voiceMessage,
  );

  @override
  Widget recording(StintWords w, double level) =>
      PolariscopeSoundBars.recording(level);

  @override
  Widget said(BuildContext context, String text, {Widget? voice}) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: 8,
    children: [
      if (voice != null)
        PolariscopeCard(
          padding: const EdgeInsetsDirectional.fromSTEB(6, 6, 14, 6),
          child: voice,
        ),
      SizedBox(
        width: double.infinity,
        child: PolariscopeChatBubble(
          side: PolariscopeChatSide.outgoing,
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
  }) => PolariscopeDisclosure(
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
      PolariscopeCard(child: child);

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
      _t(context).textTheme.title
          .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  @override
  Widget row(
    BuildContext context, {
    required bool first,
    required Widget child,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (!first) const PolariscopeDivider(),
      Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: child),
    ],
  );

  @override
  Widget button(String label, VoidCallback onPressed, {bool main = false}) =>
      main
      ? PolariscopeButton.primary(onPressed: onPressed, child: Text(label))
      : PolariscopeButton(onPressed: onPressed, child: Text(label));

  @override
  Widget quietButton(
    String label,
    VoidCallback onPressed, {
    Widget? icon,
    FocusNode? focusNode,
  }) => PolariscopeButton.text(
    small: true,
    icon: icon,
    focusNode: focusNode,
    onPressed: onPressed,
    child: Text(label),
  );

  static const _glyphs = {
    AssistantThing.week: _Glyphs.columns,
    AssistantThing.monday: _Glyphs.plan,
    AssistantThing.brief: _Glyphs.trim,
    AssistantThing.reminder: PolariscopeIcons.bell,
  };

  @override
  Widget offer(
    BuildContext context,
    AssistantThing thing,
    String label,
    VoidCallback onPressed, {
    required bool large,
  }) => PolariscopeButton(
    small: !large,
    icon: PolariscopeIcon(_glyphs[thing]!),
    onPressed: onPressed,
    style: RawStyle.from(
      minimumSize: large
          ? const Size(double.infinity, 52)
          : Size(0, MediaQuery.sizeOf(context).width < 600 ? 40 : 32),
    ),
    child: large
        ? SizedBox(
            width: double.infinity,
            child: Text(label, textAlign: TextAlign.start, maxLines: 3),
          )
        : Text(label),
  );

  @override
  Widget remove(String label, VoidCallback onPressed) => PolariscopeTooltip(
    message: label,
    child: PolariscopeIconButton(
      icon: const PolariscopeIcon(PolariscopeIcons.close),
      semanticLabel: label,
      onPressed: onPressed,
    ),
  );

  @override
  Widget play(
    StintWords w, {
    required bool playing,
    required VoidCallback onPressed,
  }) => PolariscopeIconButton(
    icon: swap<bool>(
      playing,
      (context, playing) => PolariscopeIcon(
        playing ? PolariscopeIcons.pause : PolariscopeIcons.play,
      ),
      at: Alignment.center,
    ),
    semanticLabel: playing ? w.pause : w.play,
    onPressed: onPressed,
  );

  @override
  Widget copyIcon({required bool copied}) =>
      PolariscopeIcon(copied ? PolariscopeIcons.check : PolariscopeIcons.copy);

  @override
  Widget waiting() => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      PolariscopeSkeleton(),
      PolariscopeSkeleton(),
      FractionallySizedBox(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: .6,
        child: PolariscopeSkeleton(),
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
        ? (PolariscopeIcons.stop, w.stopTimer, onStop)
        : empty
        ? (_Glyphs.microphone, w.speak, onVoice)
        : (PolariscopeIcons.arrowUp, w.send, () => onSend(controller.text));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 8,
      children: [
        Expanded(
          child: PolariscopeTextField(
            controller: controller,
            focusNode: focusNode,
            hintText: w.assistantHint,
            semanticLabel: w.assistantHint,
            minLines: 1,
            maxLines: 5,
            // One line, which grows as it is written.
            style: RawStyle.from(minimumSize: const Size(0, 46)),
          ),
        ),
        // Level with one line of any size, at the foot of more.
        Padding(
          padding: EdgeInsets.only(
            bottom:
                3 +
                math.max(0, MediaQuery.textScalerOf(context).scale(22) - 22) /
                    2,
          ),
          child: PolariscopeIconButton(
            icon: swap<PolariscopeIconData>(
              glyph,
              (context, glyph) => PolariscopeIcon(glyph),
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
      PolariscopeIconButton(
        icon: const PolariscopeIcon(PolariscopeIcons.close),
        semanticLabel: w.cancel,
        onPressed: onCancel,
      ),
      Expanded(child: bars),
      Text(
        length,
        style: quiet(context)
            .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      ),
      PolariscopeIconButton(
        icon: const PolariscopeIcon(PolariscopeIcons.arrowUp),
        semanticLabel: w.send,
        onPressed: onSend,
      ),
    ],
  );

  @override
  EdgeInsets talkPadding(BuildContext context) =>
      sides(context) + const EdgeInsets.symmetric(vertical: 24);

  // The talk goes out under the bar, and at the foot every page has.
  @override
  Widget frame(
    BuildContext context, {
    required Widget talk,
    required Widget field,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        // The title has no line of its own under it.
        child: TalkRule(
          color: PolariscopeTheme.of(context).colors.rule,
          talk: talk,
        ),
      ),
      _Foot(
        child: Padding(padding: sides(context), child: field),
      ),
    ],
  );
}

/// A card's bars as Today's: each over its name, [AssistantBar.now] in the
/// look's light. They rise as the card comes.
class _CardBars extends StatelessWidget {
  const _CardBars({required this.w, required this.bars});

  final StintWords w;
  final List<AssistantBar> bars;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final style = theme.textTheme.caption;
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
              (bar) => textWidth(context, bar.label(w), style) > slot - 6,
            );
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, bar) in bars.indexed)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 6,
                      children: [
                        Expanded(
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: bar.value / top),
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 400),
                            curve: Curves.easeOutCubic,
                            builder: (context, share, _) => _DaySlot(
                              index: i,
                              share: share,
                              today: bar.now,
                            ),
                          ),
                        ),
                        Text(
                          narrow ? bar.short(w) : bar.label(w),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          style: style.copyWith(
                            color: bar.now
                                ? theme.colors.ink
                                : theme.colors.inkSoft,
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

/// The page's own icons, drawn as the look's are: one line on a 24 grid.
abstract final class _Glyphs {
  static const spark = PolariscopeIconData(
    'm10 4 2 6 6 2-6 2-2 6-2-6-6-2 6-2ZM19 3v5M16.5 5.5h5',
  );
  static const newChat = PolariscopeIconData(
    'M12 4H4v16h16v-8M10 14l1-4 7.5-7.5 3 3L14 13Z',
  );
  static const microphone = PolariscopeIconData(
    'M9 6a3 3 0 0 1 6 0v5a3 3 0 0 1-6 0ZM5 11a7 7 0 0 0 14 0M12 18v3',
  );
  static const columns = PolariscopeIconData('M5 20v-7M12 20V4M19 20V9');
  static const plan = PolariscopeIconData(
    'M4 6h16v15H4ZM4 10h16M8 3v4M16 3v4M12 12.5v6M9 15.5h6',
  );
  static const trim = PolariscopeIconData('M4 6h16M4 12h10M4 18h5');
}
