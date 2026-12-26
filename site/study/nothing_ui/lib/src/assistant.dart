part of '../stint_nothing.dart';

extension _Assistant on _WorkspaceState {
  Widget assistant() => AboveKeyboard(
    child: LayoutBuilder(
      builder: (ctx, box) => Padding(
        padding: EdgeInsets.fromLTRB(
          margin,
          MediaQuery.paddingOf(ctx).top,
          margin,
          MediaQuery.paddingOf(ctx).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NothingAppBar(
              automaticallyImplyLeading: false,
              title: Text(w.assistant),
              actions: [
                ListenableBuilder(
                  listenable: c.assistant,
                  builder: (context, _) => c.assistant.entries.isEmpty
                      ? const SizedBox.shrink()
                      : NothingIconButton(
                          icon: const NothingIcon(NothingIcons.edit),
                          semanticLabel: w.newChat,
                          onPressed: c.assistant.newChat,
                        ),
                ),
                command,
              ],
              // A phone keeps the name small, for the talk under it.
              style: NothingStyle(
                padding: WidgetStatePropertyAll(
                  phone
                      ? const EdgeInsetsDirectional.fromSTEB(8, 8, 4, 8)
                      : const EdgeInsets.symmetric(vertical: 14),
                ),
                textStyle: phone
                    ? null
                    : WidgetStatePropertyAll(theme.textTheme.display),
              ),
            ),
            Expanded(
              child: c.state == DataState.ready
                  ? AssistantPage(model: c, kit: const _NothingAssistant())
                  : dataBody(() => const SizedBox.shrink()),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The Assistant page in this look's parts.
class _NothingAssistant extends AssistantKit {
  const _NothingAssistant();

  NothingTextTheme _type(BuildContext context) =>
      NothingTheme.of(context).textTheme;

  @override
  TextStyle body(BuildContext context) => _type(context).reading;
  @override
  TextStyle quiet(BuildContext context) => _type(context).secondary;
  @override
  TextStyle strong(BuildContext context) => _type(context).heading;
  @override
  TextStyle greeting(BuildContext context) => _type(context).headline;

  // A disclosure has room of its own above and below.
  @override
  double get aroundWork => 4;
  @override
  double get quietInset => 14;

  @override
  Widget swap<T>(
    T value,
    RawSwapBuilder<T> builder, {
    AlignmentGeometry at = AlignmentDirectional.topStart,
  }) => NothingSwap<T>(value: value, builder: builder, alignment: at);

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
    double spacing = 0,
  }) => NothingAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: builder,
    spacing: spacing,
  );

  @override
  Widget mark(RawWorkState state, {String? label}) =>
      NothingWorkMark(state: state, semanticLabel: label);

  @override
  Widget count(int value, String Function(num value) format, TextStyle style) =>
      NothingCounter(value: value, format: format, textStyle: style);

  @override
  Widget arriving(
    InlineSpan span, {
    required bool done,
    required bool isNew,
    required TextStyle style,
  }) => NothingArrivingText.rich(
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
  }) => NothingFollowEnd(
    keepInView: question,
    alignment: wayAt,
    controller: controller,
    newCount: newCount,
    onFollowingChanged: onFollowing,
    style: NothingStyle(
      padding: WidgetStatePropertyAll(wayIn.copyWith(bottom: 12)),
    ),
    child: child,
  );

  @override
  Widget change(BuildContext context, StintWords w, List<RawCodeLine> lines) =>
      NothingCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: NothingStyle.from(textStyle: _type(context).reading),
      );

  @override
  Widget sound(
    StintWords w,
    List<double> levels, {
    required Duration position,
    required Duration length,
    required ValueChanged<Duration> onSeek,
  }) => NothingSoundBars(
    levels: levels,
    position: position,
    duration: length,
    onSeek: onSeek,
    semanticLabel: w.voiceMessage,
  );

  @override
  Widget recording(StintWords w, double level) =>
      NothingSoundBars.recording(level);

  @override
  Widget said(BuildContext context, String text, {Widget? voice}) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: 8,
    children: [
      if (voice != null)
        NothingCard(
          style: const NothingStyle(
            padding: WidgetStatePropertyAll(
              EdgeInsetsDirectional.fromSTEB(6, 6, 16, 6),
            ),
          ),
          child: voice,
        ),
      SizedBox(
        width: double.infinity,
        child: NothingChatBubble(side: NothingChatSide.outgoing, text: text),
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
    start: 12,
    child: NothingDisclosure(
      title: title,
      leading: mark,
      style: const NothingStyle(
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        ),
      ),
      child: child,
    ),
  );

  @override
  Widget card(BuildContext context, Widget child) => NothingCard(child: child);

  @override
  Widget bars(BuildContext context, StintWords w, List<AssistantBar> bars) =>
      _CardBars(w: w, bars: bars);

  @override
  Widget figure(BuildContext context, String label, Widget value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: [
      Text(label, style: quiet(context)),
      value,
    ],
  );

  @override
  TextStyle figureStyle(BuildContext context) =>
      NothingTextTheme.sized(_type(context).display, 26);

  @override
  Widget row(
    BuildContext context, {
    required bool first,
    required Widget child,
  }) => Column(
    children: [
      if (!first) const NothingDivider(),
      Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: child),
    ],
  );

  @override
  Widget button(String label, VoidCallback onPressed, {bool main = false}) =>
      main
      ? NothingButton.primary(onPressed: onPressed, child: Text(label))
      : NothingButton(onPressed: onPressed, child: Text(label));

  @override
  Widget quietButton(
    String label,
    VoidCallback onPressed, {
    Widget? icon,
    FocusNode? focusNode,
  }) => NothingButton.text(
    icon: icon,
    focusNode: focusNode,
    onPressed: onPressed,
    child: Text(label),
  );

  static const _glyphs = {
    AssistantThing.week: NothingIcons.chart,
    AssistantThing.monday: NothingIcons.calendar,
    AssistantThing.brief: NothingIcons.edit,
    AssistantThing.reminder: NothingIcons.bell,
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
      return NothingButton(
        icon: NothingIcon(_glyphs[thing]!),
        onPressed: onPressed,
        style: NothingStyle(
          minimumSize: WidgetStatePropertyAll(
            Size(0, AssistantPage.onPhone(context) ? 40 : 32),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 14),
          ),
          iconSize: const WidgetStatePropertyAll(18),
        ),
        child: Text(label),
      );
    }
    return NothingCard(
      onTap: onPressed,
      semanticLabel: label,
      child: Row(
        spacing: 13,
        children: [
          NothingIcon(_glyphs[thing]!),
          Expanded(child: Text(label, style: _type(context).body)),
        ],
      ),
    );
  }

  @override
  Widget remove(String label, VoidCallback onPressed) =>
      NothingIconButton.plain(
        icon: const NothingIcon(NothingIcons.close),
        semanticLabel: label,
        onPressed: onPressed,
      );

  @override
  Widget play(
    StintWords w, {
    required bool playing,
    required VoidCallback onPressed,
  }) => NothingIconButton(
    icon: swap<bool>(
      playing,
      (context, playing) =>
          NothingIcon(playing ? NothingIcons.pause : NothingIcons.play),
      at: Alignment.center,
    ),
    semanticLabel: playing ? w.pause : w.play,
    onPressed: onPressed,
  );

  @override
  Widget copyIcon({required bool copied}) =>
      NothingIcon(copied ? NothingIcons.check : NothingIcons.copy);

  @override
  Widget waiting() => const Align(
    alignment: AlignmentDirectional.centerStart,
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: NothingSpinner(),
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
    final empty = controller.text.trim().isEmpty;
    void send() {
      if (!busy && !empty) onSend(controller.text);
    }

    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.enter): send},
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 8,
        children: [
          Expanded(
            child: NothingTextField(
              controller: controller,
              focusNode: focusNode,
              hintText: w.assistantHint,
              semanticLabel: w.assistantHint,
              minLines: 1,
              maxLines: 5,
              style: NothingStyle(
                borderRadius: WidgetStatePropertyAll(
                  BorderRadius.circular(
                    NothingTheme.of(context).corners.dialog,
                  ),
                ),
              ),
            ),
          ),
          _ByField(
            busy
                ? NothingIconButton.primary(
                    icon: const NothingIcon(NothingIcons.stop),
                    semanticLabel: w.stopTimer,
                    onPressed: onStop,
                  )
                : empty
                ? NothingIconButton(
                    icon: const NothingIcon(NothingIcons.microphone),
                    semanticLabel: w.speak,
                    onPressed: onVoice,
                  )
                : NothingIconButton.primary(
                    icon: const NothingIcon(NothingIcons.arrowUp),
                    semanticLabel: w.send,
                    onPressed: send,
                  ),
          ),
        ],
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
  }) => Row(
    spacing: 12,
    children: [
      NothingIconButton(
        icon: const NothingIcon(NothingIcons.close),
        semanticLabel: w.cancel,
        onPressed: onCancel,
      ),
      Expanded(child: bars),
      Text(length, style: _type(context).caps.copyWith(fontSize: 13)),
      NothingIconButton.primary(
        icon: const NothingIcon(NothingIcons.arrowUp),
        semanticLabel: w.send,
        onPressed: onSend,
      ),
    ],
  );

  @override
  Widget frame(
    BuildContext context, {
    required Widget talk,
    required Widget field,
  }) {
    final page = NothingTheme.of(context).colors.page;
    Widget end(bool top) => Positioned(
      left: 0,
      right: 0,
      top: top ? 0 : null,
      bottom: top ? null : 0,
      height: 24,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: top ? Alignment.topCenter : Alignment.bottomCenter,
              end: top ? Alignment.bottomCenter : Alignment.topCenter,
              colors: [page, page.withValues(alpha: 0)],
            ),
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [talk, end(true), end(false)],
          ),
        ),
        field,
        SizedBox(height: AssistantPage.onPhone(context) ? 8 : 20),
      ],
    );
  }
}

/// A card's bars as columns of dots, each over its name, like the week on
/// Today.
class _CardBars extends StatelessWidget {
  const _CardBars({required this.w, required this.bars});

  final StintWords w;
  final List<AssistantBar> bars;

  static const int _tall = 6;

  @override
  Widget build(BuildContext context) {
    final theme = NothingTheme.of(context);
    final style = theme.textTheme.caption;
    final top = bars.fold<double>(1, (top, bar) => math.max(top, bar.value));
    return Semantics(
      container: true,
      label: [for (final bar in bars) bar.spoken(w)].join(w.listSeparator),
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, box) {
          final slot = box.maxWidth / bars.length;
          final narrow = bars.any(
            (bar) =>
                TextPainter.computeWidth(
                  text: TextSpan(text: bar.label(w), style: style),
                  textDirection: Directionality.of(context),
                  textScaler: MediaQuery.textScalerOf(context),
                ) >
                slot - 6,
          );
          return Row(
            children: [
              for (final bar in bars)
                Expanded(
                  child: Column(
                    children: [
                      CustomPaint(
                        size: const Size(8, _tall * 16 - 8),
                        painter: _Hours(
                          bar.value / top * _tall,
                          of: _tall,
                          on: theme.colors.ink,
                          off: theme.colors.dotOff,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        narrow ? bar.short(w) : bar.label(w),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        style: bar.now
                            ? style.copyWith(
                                color: theme.colors.ink,
                                fontWeight: FontWeight.w500,
                              )
                            : style,
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

// Room for a control whose words or icon stand on the page's edge while its
// face reaches past it at the start.
class _Outset extends SingleChildRenderObjectWidget {
  const _Outset({required this.start, required Widget super.child});
  final double start;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderOutset(start, Directionality.of(context));
  @override
  void updateRenderObject(BuildContext context, _RenderOutset box) => box
    ..start = start
    ..direction = Directionality.of(context);
}

class _RenderOutset extends RenderShiftedBox {
  _RenderOutset(this._start, this._direction) : super(null);
  double _start;
  set start(double value) {
    if (value == _start) return;
    _start = value;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    child!.layout(
      BoxConstraints.tightFor(width: constraints.maxWidth + _start),
      parentUsesSize: true,
    );
    size = constraints.constrain(
      Size(constraints.maxWidth, child!.size.height),
    );
    (child!.parentData! as BoxParentData).offset = Offset(
      _direction == TextDirection.ltr ? -_start : 0,
      0,
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      hitTestChildren(result, position: position);
}
