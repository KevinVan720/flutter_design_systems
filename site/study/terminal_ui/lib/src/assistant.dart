part of '../stint_terminal.dart';

extension _Assistant on _ConsoleState {
  Widget assistant() => AboveKeyboard(
    child: c.state == DataState.ready
        ? LayoutBuilder(
            builder: (_, box) => AssistantPage(
              model: c,
              kit: _TermAssistant(
                room: box.maxWidth,
                cell: context.termGrid.cellWidth,
              ),
            ),
          )
        : _Page(children: [content(() => const SizedBox.shrink())]),
  );
}

/// A glyph key with its name over it, the glyph changing in its brackets.
class _GlyphKey extends StatelessWidget {
  const _GlyphKey(this.glyph, this.name, this.onPressed);
  final String glyph, name;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => TermTooltip(
    message: name,
    child: TermIconButton(
      glyph: TermSwap<String>(
        value: glyph,
        alignment: Alignment.center,
        builder: (_, glyph) => Text(glyph),
      ),
      semanticLabel: name,
      onPressed: onPressed,
    ),
  );
}

/// The Assistant page in Terminal's parts: the talk runs down from the start
/// line beside the side bar, as the other places do, [room] wide.
class _TermAssistant extends AssistantKit {
  const _TermAssistant({required this.room, required this.cell});

  final double room, cell;

  // What the column leaves free after it.
  double get _rest => math.max(0, room - 2 * cell - AssistantPage.maxWidth);

  EdgeInsetsDirectional _sides({double top = 0, double foot = 0}) =>
      EdgeInsetsDirectional.fromSTEB(cell, top, cell + _rest, foot);

  @override
  double get beside => cell;

  @override
  TextStyle body(BuildContext context) => context.termTheme.textStyle;
  @override
  TextStyle quiet(BuildContext context) => context.termTheme.dimStyle;
  @override
  TextStyle strong(BuildContext context) => context.termTheme.boldStyle;
  @override
  TextStyle greeting(BuildContext context) => context.termTheme.boldStyle;

  @override
  Widget swap<T>(
    T value,
    RawSwapBuilder<T> builder, {
    AlignmentGeometry at = AlignmentDirectional.topStart,
  }) => TermSwap<T>(value: value, builder: builder, alignment: at);

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
    double spacing = 0,
  }) => TermAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: builder,
    // A program's lines follow one another.
    spacing: 0,
  );

  @override
  Widget mark(RawWorkState state, {String? label}) =>
      TermWorkMark(state: state, semanticLabel: label);

  @override
  Widget count(int value, String Function(num value) format, TextStyle style) =>
      TermCounter(value: value, format: format, textStyle: style);

  @override
  Widget arriving(
    InlineSpan span, {
    required bool done,
    required bool isNew,
    required TextStyle style,
  }) => TermArrivingText.rich(span, done: done, isNew: isNew, textStyle: style);

  @override
  Widget follow(
    StintWords w, {
    required GlobalKey? question,
    required AlignmentGeometry wayAt,
    required ScrollController controller,
    required int newCount,
    required ValueChanged<bool> onFollowing,
    required Widget child,
  }) => TermFollowEnd(
    keepInView: question,
    alignment: wayAt,
    // On the column's edges, not on those of the room beside it.
    style: TermStyle(padding: WidgetStatePropertyAll(_sides())),
    controller: controller,
    newCount: newCount,
    onFollowingChanged: onFollowing,
    child: child,
  );

  @override
  Widget change(BuildContext context, StintWords w, List<RawCodeLine> lines) =>
      TermCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
      );

  @override
  Widget sound(
    StintWords w,
    List<double> levels, {
    required Duration position,
    required Duration length,
    required ValueChanged<Duration> onSeek,
  }) => TermSoundBars(
    levels: levels,
    position: position,
    duration: length,
    onSeek: onSeek,
    semanticLabel: w.voiceMessage,
  );

  @override
  Widget recording(StintWords w, double level) =>
      TermSoundBars.recording(level);

  @override
  Widget said(BuildContext context, String text, {Widget? voice}) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      if (voice != null) TermPane(child: voice),
      SizedBox(
        width: double.infinity,
        child: TermMessageBubble(
          text: text,
          outgoing: true,
          // The answer goes on from it.
          position: RawChatRunPosition.first,
        ),
      ),
    ],
  );

  @override
  Widget fold({
    required Widget title,
    required Widget mark,
    required Widget child,
  }) => TermDisclosure(
    title: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: beside,
      children: [
        mark,
        Flexible(child: title),
      ],
    ),
    child: child,
  );

  @override
  Widget card(BuildContext context, Widget child) => TermPane(child: child);

  @override
  Widget bars(BuildContext context, StintWords w, List<AssistantBar> bars) =>
      _CardBars(w: w, bars: bars);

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
  TextStyle figureStyle(BuildContext context) => context.termTheme.boldStyle;

  @override
  Widget row(
    BuildContext context, {
    required bool first,
    required Widget child,
  }) => child;

  @override
  Widget button(String label, VoidCallback onPressed, {bool main = false}) =>
      main
      ? TermButton.filled(label: Text(label), onPressed: onPressed)
      : TermButton(label: Text(label), onPressed: onPressed);

  // Every key is its words in brackets, the quiet ones too.
  @override
  Widget quietButton(
    String label,
    VoidCallback onPressed, {
    Widget? icon,
    FocusNode? focusNode,
  }) => TermButton(
    label: Text(label),
    focusNode: focusNode,
    onPressed: onPressed,
  );

  static const _glyphs = {
    AssistantThing.week: '▄',
    AssistantThing.monday: '+',
    AssistantThing.brief: '≡',
    AssistantThing.reminder: '!',
  };

  @override
  Widget offer(
    BuildContext context,
    AssistantThing thing,
    String label,
    VoidCallback onPressed, {
    required bool large,
  }) => large
      ? TermPane.list(
          children: [
            TermListTile(
              leading: ExcludeSemantics(
                child: Text(
                  _glyphs[thing]!,
                  style: TextStyle(color: context.termTheme.accent),
                ),
              ),
              title: Text(label),
              onTap: onPressed,
            ),
          ],
        )
      : TermButton(label: Text(label), onPressed: onPressed);

  @override
  Widget remove(String label, VoidCallback onPressed) => Builder(
    // On the row's first line, not between its two.
    builder: (context) => ConstrainedBox(
      constraints: BoxConstraints(minHeight: 2 * context.termGrid.lineHeight),
      child: Align(
        alignment: Alignment.topCenter,
        widthFactor: 1,
        heightFactor: 1,
        child: _GlyphKey('×', label, onPressed),
      ),
    ),
  );

  @override
  Widget play(
    StintWords w, {
    required bool playing,
    required VoidCallback onPressed,
  }) => _GlyphKey(playing ? '‖' : '▶', playing ? w.pause : w.play, onPressed);

  // The words in the brackets say it.
  @override
  Widget copyIcon({required bool copied}) => const SizedBox.shrink();

  @override
  Widget waiting() => const ExcludeSemantics(child: TermSkeleton(lines: 2));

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
    void send() {
      if (busy || words.isEmpty) return;
      controller.clear();
      onSend(words);
    }

    return Row(
      spacing: cell,
      children: [
        Expanded(
          child: TermTextField(
            controller: controller,
            focusNode: focusNode,
            prompt: const Text('>'),
            hintText: w.assistantHint,
            textInputAction: TextInputAction.send,
            // Return on a phone's screen; it keeps the focus.
            onEditingComplete: send,
          ),
        ),
        if (busy)
          _GlyphKey('■', w.stopTimer, onStop)
        else if (words.isEmpty)
          _GlyphKey('●', w.speak, onVoice)
        else
          _GlyphKey('⏎', w.send, send),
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
    spacing: cell,
    children: [
      Expanded(
        child: TermPane(
          child: Row(
            spacing: cell,
            children: [
              _GlyphKey('×', w.cancel, onCancel),
              Expanded(child: bars),
              Text(length, style: quiet(context)),
            ],
          ),
        ),
      ),
      _GlyphKey('⏎', w.send, onSend),
    ],
  );

  @override
  EdgeInsets talkPadding(BuildContext context) {
    final line = context.termGrid.lineHeight;
    return _sides(
      top: line / 2,
      foot: line,
    ).resolve(Directionality.of(context));
  }

  // The talk ends at the bar and at the field, as every page ends here.
  @override
  Widget frame(
    BuildContext context, {
    required Widget talk,
    required Widget field,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(child: talk),
      Padding(
        padding: _sides(foot: context.termGrid.lineHeight / 4),
        child: field,
      ),
    ],
  );
}

/// A card's bars, as Today's week: a column of eighth-line blocks for each,
/// standing on an axis over its label. They step up as the card comes.
class _CardBars extends StatelessWidget {
  const _CardBars({required this.w, required this.bars});

  final StintWords w;
  final List<AssistantBar> bars;

  static const _lines = 3;

  @override
  Widget build(BuildContext context) {
    final ink = context.termTheme, grid = context.termGrid;
    final stroke = termStrokeWidth(ink, grid);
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
                textWidth(context, bar.label(w), ink.boldStyle) >
                slot - grid.cellWidth,
          );
          Widget row(List<Widget> cells) => Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [for (final cell in cells) Expanded(child: cell)],
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: grid.lines(_lines) - stroke,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 240),
                  builder: (context, come, _) => row([
                    for (final bar in bars)
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: SizedBox(
                          width: grid.cols(2),
                          height:
                              (bar.value / top * come * _lines * 8)
                                  .round()
                                  .clamp(1, _lines * 8) *
                              grid.lineHeight /
                              8,
                          child: ColoredBox(
                            color: bar.value == 0
                                ? ink.dim
                                : bar.now
                                ? ink.accent
                                : ink.accent.withValues(alpha: 0.7),
                          ),
                        ),
                      ),
                  ]),
                ),
              ),
              SizedBox(
                height: stroke,
                child: ColoredBox(color: ink.rule),
              ),
              row([
                for (final bar in bars)
                  Text(
                    narrow ? bar.short(w) : bar.label(w),
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: bar.now ? ink.boldStyle : ink.dimStyle,
                  ),
              ]),
            ],
          );
        },
      ),
    );
  }
}
