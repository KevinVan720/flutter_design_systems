part of '../stint_northern_lights.dart';

extension _Assistant on _WorkspaceState {
  /// The talk with the assistant, between a title and a field that stand
  /// still.
  Widget assistant() => AboveKeyboard(
    child: LayoutBuilder(
      builder: (context, box) {
        final side =
            (box.maxWidth - math.min(box.maxWidth - 2 * margin, _measure)) / 2;
        final top = MediaQuery.paddingOf(context).top + (phone ? 20 : 26);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(side, top, side, 0),
              child: ListenableBuilder(
                listenable: c.assistant,
                builder: (context, _) => _Head(
                  title: w.assistant,
                  actions: [
                    if (c.assistant.entries.isNotEmpty) _newChat,
                    command,
                  ],
                ),
              ),
            ),
            Expanded(
              child: dataBody(
                () => AssistantPage(
                  model: c,
                  kit: _AuroraAssistant(margin: margin),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );

  Widget get _newChat => AuroraTooltip(
    message: w.newChat,
    child: AuroraIconButton.plain(
      icon: const AuroraIcon(AuroraIcons.add),
      semanticLabel: w.newChat,
      onPressed: c.assistant.newChat,
    ),
  );
}

/// The Assistant page in the parts of Northern Lights.
class _AuroraAssistant extends AssistantKit {
  const _AuroraAssistant({required this.margin});

  /// The page's room at its sides.
  final double margin;

  // How far in from its ends the talk goes out.
  static const double _out = 16;

  static const _icons = {
    AssistantThing.week: AuroraIcons.chart,
    AssistantThing.monday: AuroraIcons.calendar,
    AssistantThing.brief: AuroraIcons.edit,
    AssistantThing.reminder: AuroraIcons.bell,
  };

  AuroraTextTheme _type(BuildContext context) =>
      AuroraTheme.of(context).textTheme;
  AuroraColors _colors(BuildContext context) => AuroraTheme.of(context).colors;

  @override
  TextStyle body(BuildContext context) => _type(context).reading;
  @override
  TextStyle quiet(BuildContext context) => _type(context).secondary;
  @override
  TextStyle strong(BuildContext context) => _type(context).heading;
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
  }) => AuroraSwap<T>(value: value, builder: builder, alignment: at);

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
    double spacing = 0,
  }) => AuroraAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: builder,
    spacing: spacing,
  );

  @override
  Widget mark(RawWorkState state, {String? label}) =>
      AuroraWorkMark(state: state, semanticLabel: label);

  @override
  Widget count(int value, String Function(num value) format, TextStyle style) =>
      AuroraCounter(value: value, format: format, textStyle: style);

  @override
  Widget arriving(
    InlineSpan span, {
    required bool done,
    required bool isNew,
    required TextStyle style,
  }) =>
      AuroraArrivingText.rich(span, done: done, isNew: isNew, textStyle: style);

  @override
  Widget follow(
    StintWords w, {
    required GlobalKey? question,
    required AlignmentGeometry wayAt,
    required ScrollController controller,
    required int newCount,
    required ValueChanged<bool> onFollowing,
    required Widget child,
  }) => AuroraFollowEnd(
    keepInView: question,
    alignment: wayAt,
    controller: controller,
    newCount: newCount,
    onFollowingChanged: onFollowing,
    // On the column's edge.
    style: AuroraStyle(
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: margin, vertical: 12),
      ),
    ),
    child: child,
  );

  @override
  Widget change(BuildContext context, StintWords w, List<RawCodeLine> lines) =>
      AuroraCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: AuroraStyle(
          textStyle: WidgetStatePropertyAll(
            _type(context).body.copyWith(height: 1.6),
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
  }) => AuroraSoundBars(
    levels: levels,
    position: position,
    duration: length,
    onSeek: onSeek,
    semanticLabel: w.voiceMessage,
  );

  @override
  Widget recording(StintWords w, double level) =>
      AuroraSoundBars.recording(level);

  @override
  Widget said(BuildContext context, String text, {Widget? voice}) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: 6,
    children: [
      if (voice != null)
        AuroraCard(
          style: AuroraStyle(
            backgroundColor: WidgetStatePropertyAll(_colors(context).raised),
            borderRadius: const WidgetStatePropertyAll(
              BorderRadius.all(Radius.circular(17)),
            ),
            padding: const WidgetStatePropertyAll(
              EdgeInsetsDirectional.fromSTEB(6, 4, 14, 4),
            ),
          ),
          child: DefaultTextStyle(style: quiet(context), child: voice),
        ),
      SizedBox(
        width: double.infinity,
        child: AuroraChatBubble(side: AuroraChatSide.outgoing, text: text),
      ),
    ],
  );

  // Its mark and its steps stand on the edge of the answer's words.
  @override
  Widget fold({
    required Widget title,
    required Widget mark,
    required Widget child,
  }) => _Outset(
    start: 10,
    child: AuroraDisclosure(title: title, leading: mark, child: child),
  );

  @override
  Widget card(BuildContext context, Widget child) => AuroraCard(child: child);

  @override
  Widget bars(BuildContext context, StintWords w, List<AssistantBar> bars) =>
      Semantics(
        container: true,
        label: [for (final bar in bars) bar.spoken(w)].join(w.listSeparator),
        excludeSemantics: true,
        child: _Bars(
          grows: true,
          height: 132 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.4),
          bars: [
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
    spacing: 2,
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
  }) => DecoratedBox(
    decoration: BoxDecoration(
      border: first
          ? null
          : Border(top: BorderSide(color: _colors(context).rule)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: child,
    ),
  );

  @override
  Widget button(String label, VoidCallback onPressed, {bool main = false}) =>
      main
      ? AuroraButton.primary(onPressed: onPressed, child: Text(label))
      : AuroraButton(onPressed: onPressed, child: Text(label));

  @override
  Widget quietButton(
    String label,
    VoidCallback onPressed, {
    Widget? icon,
    FocusNode? focusNode,
  }) => Builder(
    builder: (context) => AuroraButton.text(
      icon: icon,
      focusNode: focusNode,
      onPressed: onPressed,
      style: _small(context, room: 10),
      child: Text(label),
    ),
  );

  // A button beside words: 32 high under a pointer, 40 under a finger.
  static AuroraStyle _small(BuildContext context, {required double room}) =>
      AuroraStyle(
        minimumSize: WidgetStatePropertyAll(Size(0, _touch(context) ? 40 : 32)),
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: room, vertical: 5),
        ),
      );

  // As large a face for an icon alone.
  static AuroraStyle _smallIcon(BuildContext context) => AuroraStyle(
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
    if (!large) {
      return AuroraButton(
        icon: AuroraIcon(_icons[thing]!),
        onPressed: onPressed,
        style: _small(context, room: 13),
        child: Text(label),
      );
    }
    // A wide button, its words from the start.
    return AuroraButton(
      onPressed: onPressed,
      style: const AuroraStyle(
        borderRadius: WidgetStatePropertyAll(
          BorderRadius.all(Radius.circular(18)),
        ),
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        ),
      ),
      child: Row(
        spacing: 14,
        children: [
          AuroraIcon(
            _icons[thing]!,
            size: 20,
            color: _colors(context).inkMuted,
          ),
          Expanded(child: Text(label, textAlign: TextAlign.start)),
        ],
      ),
    );
  }

  @override
  Widget remove(String label, VoidCallback onPressed) => Builder(
    builder: (context) => AuroraTooltip(
      message: label,
      child: AuroraIconButton.plain(
        icon: const AuroraIcon(AuroraIcons.close, size: 16),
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
    builder: (context) => AuroraIconButton.plain(
      icon: swap<bool>(
        playing,
        (context, playing) =>
            AuroraIcon(playing ? AuroraIcons.pause : AuroraIcons.play),
        at: Alignment.center,
      ),
      semanticLabel: playing ? w.pause : w.play,
      onPressed: onPressed,
      style: _smallIcon(context),
    ),
  );

  @override
  Widget copyIcon({required bool copied}) =>
      AuroraIcon(copied ? AuroraIcons.check : AuroraIcons.copy);

  @override
  Widget waiting() => const AuroraSkeleton.text();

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
        ? (AuroraIcons.stop, w.stopTimer, onStop)
        : text.isEmpty
        ? (AuroraIcons.microphone, w.speak, onVoice)
        : (
            AuroraIcons.arrowUp,
            w.send,
            () {
              controller.clear();
              onSend(text);
            },
          );
    return AuroraTextField(
      controller: controller,
      focusNode: focusNode,
      hintText: w.assistantHint,
      semanticLabel: w.assistantHint,
      minLines: 1,
      maxLines: 6,
      style: _fieldStyle(context),
      trailing: AuroraFieldButton(
        icon: swap<AuroraIconData>(
          icon,
          (context, icon) => AuroraIcon(icon),
          at: Alignment.center,
        ),
        semanticLabel: label,
        onPressed: act,
        style: AuroraStyle(
          iconColor: WidgetStatePropertyAll(_colors(context).ink),
        ),
      ),
    );
  }

  // Larger than a form's field: it is what the page is for.
  AuroraStyle _fieldStyle(BuildContext context) => AuroraStyle(
    minimumSize: const WidgetStatePropertyAll(Size(0, _fieldHeight)),
    borderRadius: const WidgetStatePropertyAll(
      BorderRadius.all(Radius.circular(_fieldHeight / 2)),
    ),
    padding: const WidgetStatePropertyAll(
      EdgeInsetsDirectional.fromSTEB(20, 14, 10, 14),
    ),
    textStyle: WidgetStatePropertyAll(_type(context).reading),
  );

  static const double _fieldHeight = 52;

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
    child: AuroraCard(
      style: const AuroraStyle(
        borderRadius: WidgetStatePropertyAll(
          BorderRadius.all(Radius.circular(_fieldHeight / 2)),
        ),
        padding: WidgetStatePropertyAll(EdgeInsets.all(4)),
      ),
      child: Row(
        spacing: 12,
        children: [
          AuroraIconButton.plain(
            icon: const AuroraIcon(AuroraIcons.close),
            semanticLabel: w.cancel,
            onPressed: onCancel,
          ),
          Expanded(child: bars),
          Text(
            length,
            style: quiet(context)
                .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
          AuroraIconButton.primary(
            icon: const AuroraIcon(AuroraIcons.arrowUp),
            semanticLabel: w.send,
            onPressed: onSend,
          ),
        ],
      ),
    ),
  );

  @override
  EdgeInsets talkPadding(BuildContext context) =>
      EdgeInsets.symmetric(horizontal: margin, vertical: 24);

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
    final ground = AuroraTheme.of(context).colors.ground;
    return Align(
      alignment: top ? Alignment.topCenter : Alignment.bottomCenter,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: top ? Alignment.topCenter : Alignment.bottomCenter,
              end: top ? Alignment.bottomCenter : Alignment.topCenter,
              colors: [ground, ground.withValues(alpha: 0)],
            ),
          ),
          child: const SizedBox(
            width: double.infinity,
            height: _AuroraAssistant._out,
          ),
        ),
      ),
    );
  }
}
