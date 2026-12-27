part of '../stint_pixel_art.dart';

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
                  PixelIcons.edit,
                  w.newChat,
                  c.assistant.newChat,
                  flat: true,
                ),
        ),
        command,
      ],
      dataBody(
        () => LayoutBuilder(
          builder: (context, box) {
            // The column takes whole art pixels, an even count, from a whole
            // one, so what stands in its middle stands on the grid as well.
            final width = grid.floor(box.maxWidth);
            final room = math.max(
              0,
              math.min(width - 2 * margin, grid.floor(AssistantPage.maxWidth)) &
                  ~1,
            );
            final left = grid.art((width - room) ~/ 2);
            return AssistantPage(
              model: c,
              kit: _PixelAssistant(
                grid,
                EdgeInsets.only(
                  left: left,
                  right: math.max(0, box.maxWidth - left - grid.art(room)),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}

/// The Assistant page in Pixel's parts on the [grid], [sides] free at the
/// column's sides.
class _PixelAssistant extends AssistantKit {
  const _PixelAssistant(this.grid, this.sides);

  final PixelGrid grid;
  final EdgeInsets sides;

  @override
  double get gap => grid.art(12);
  @override
  double get small => grid.art(5);
  @override
  double get beside => grid.art(4);
  @override
  double get aroundWork => grid.art(5);
  // The room at a key's side.
  @override
  double get quietInset => grid.art(7);

  static PixelThemeData _t(BuildContext context) => PixelTheme.of(context);

  @override
  TextStyle body(BuildContext context) =>
      _t(context).textTheme.body.copyWith(color: _t(context).colors.text);
  @override
  TextStyle quiet(BuildContext context) =>
      _t(context).textTheme.caption
          .copyWith(color: _t(context).colors.textMuted);
  @override
  TextStyle strong(BuildContext context) =>
      _t(context).textTheme.title.copyWith(color: _t(context).colors.text);
  @override
  TextStyle greeting(BuildContext context) =>
      _t(context).textTheme.headline.copyWith(color: _t(context).colors.text);

  @override
  Widget swap<T>(
    T value,
    RawSwapBuilder<T> builder, {
    AlignmentGeometry at = AlignmentDirectional.topStart,
  }) => PixelSwap<T>(value: value, builder: builder, alignment: at);

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
    double spacing = 0,
  }) => PixelAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: builder,
    spacing: spacing,
  );

  @override
  Widget mark(RawWorkState state, {String? label}) =>
      PixelWorkMark(state: state, semanticLabel: label);

  @override
  Widget count(int value, String Function(num value) format, TextStyle style) =>
      PixelCounter(value: value, format: format, textStyle: style);

  @override
  Widget arriving(
    InlineSpan span, {
    required bool done,
    required bool isNew,
    required TextStyle style,
  }) =>
      PixelArrivingText.rich(span, done: done, isNew: isNew, textStyle: style);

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
  }) => PixelFollowEnd(
    keepInView: question,
    alignment: wayAt,
    style: RawStyle.from(padding: wayIn.copyWith(bottom: grid.art(5))),
    controller: controller,
    newCount: newCount,
    onFollowingChanged: onFollowing,
    child: child,
  );

  @override
  Widget change(BuildContext context, StintWords w, List<RawCodeLine> lines) =>
      PixelCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: PixelStyle(textStyle: WidgetStatePropertyAll(body(context))),
      );

  @override
  Widget sound(
    StintWords w,
    List<double> levels, {
    required Duration position,
    required Duration length,
    required ValueChanged<Duration> onSeek,
  }) => PixelSoundBars(
    levels: levels,
    position: position,
    duration: length,
    onSeek: onSeek,
    semanticLabel: w.voiceMessage,
  );

  @override
  Widget recording(StintWords w, double level) =>
      PixelSoundBars.recording(level);

  @override
  Widget said(BuildContext context, String text, {Widget? voice}) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      if (voice != null) ...[
        PixelCard(padding: 4, child: voice),
        const PixelGapY(4),
      ],
      SizedBox(
        width: double.infinity,
        child: PixelChatBubble(side: PixelChatSide.outgoing, text: text),
      ),
    ],
  );

  @override
  Widget fold({
    required Widget title,
    required Widget mark,
    required Widget child,
  }) => Builder(
    // Its arrow stands over the text under it: seven of the look's pixels in.
    builder: (context) => SetOut(
      by: 7 * PixelGrid.of(context).unit,
      child: PixelDisclosure(leading: mark, title: title, child: child),
    ),
  );

  @override
  Widget card(BuildContext context, Widget child) =>
      PixelCard(padding: 8, child: child);

  @override
  Widget bars(BuildContext context, StintWords w, List<AssistantBar> bars) =>
      _CardBars(w: w, bars: bars);

  @override
  Widget figure(BuildContext context, String label, Widget value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(label, style: quiet(context)),
      const PixelGapY(1),
      value,
    ],
  );

  @override
  TextStyle figureStyle(BuildContext context) => strong(context);

  @override
  Widget row(
    BuildContext context, {
    required bool first,
    required Widget child,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (!first) const PixelDivider(),
      Padding(
        padding: EdgeInsets.symmetric(vertical: grid.art(4)),
        child: child,
      ),
    ],
  );

  @override
  Widget button(String label, VoidCallback onPressed, {bool main = false}) =>
      main
      ? PixelButton.primary(onPressed: onPressed, child: Text(label))
      : PixelButton(onPressed: onPressed, child: Text(label));

  @override
  Widget quietButton(
    String label,
    VoidCallback onPressed, {
    Widget? icon,
    FocusNode? focusNode,
  }) => PixelButton.text(
    icon: icon,
    focusNode: focusNode,
    onPressed: onPressed,
    child: Text(label),
  );

  static const _glyphs = {
    AssistantThing.week: PixelIcons.chart,
    AssistantThing.monday: PixelIcons.calendar,
    AssistantThing.brief: _Glyphs.trim,
    AssistantThing.reminder: PixelIcons.bell,
  };

  @override
  Widget offer(
    BuildContext context,
    AssistantThing thing,
    String label,
    VoidCallback onPressed, {
    required bool large,
  }) {
    // A key keeps its words to one line, and a phone's is too short for them:
    // there the offers stay cards, lower ones.
    final phone = AssistantPage.onPhone(context);
    if (!large && !phone) {
      return PixelButton(
        icon: PixelIcon(_glyphs[thing]!),
        onPressed: onPressed,
        style: PixelStyle(
          minimumSize: WidgetStatePropertyAll(Size(0, grid.art(16))),
        ),
        child: Text(label),
      );
    }
    return PixelCard(
      onTap: onPressed,
      semanticLabel: label,
      padding: large ? 6 : 4,
      child: Row(
        children: [
          PixelIcon(_glyphs[thing]!, color: _t(context).colors.linkText),
          const PixelGapX(5),
          Expanded(child: Text(label, style: body(context))),
        ],
      ),
    );
  }

  @override
  Widget remove(String label, VoidCallback onPressed) => PixelTooltip(
    message: label,
    child: PixelIconButton(
      icon: const PixelIcon(PixelIcons.close),
      semanticLabel: label,
      flat: true,
      onPressed: onPressed,
    ),
  );

  @override
  Widget play(
    StintWords w, {
    required bool playing,
    required VoidCallback onPressed,
  }) => PixelIconButton(
    icon: PixelIcon(playing ? PixelIcons.pause : PixelIcons.play),
    semanticLabel: playing ? w.pause : w.play,
    onPressed: onPressed,
  );

  @override
  Widget copyIcon({required bool copied}) =>
      PixelIcon(copied ? PixelIcons.check : _Glyphs.copy);

  @override
  Widget waiting() => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      PixelSkeleton.text(),
      PixelGapY(4),
      PixelSkeleton.text(),
      PixelGapY(4),
      FractionallySizedBox(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: .6,
        child: PixelSkeleton.text(),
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
        ? (PixelIcons.stop, w.stopTimer, onStop)
        : empty
        ? (_Glyphs.microphone, w.speak, onVoice)
        : (_Glyphs.arrowUp, w.send, () => onSend(controller.text));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: PixelTextField(
            controller: controller,
            focusNode: focusNode,
            hintText: w.assistantHint,
            semanticLabel: w.assistantHint,
            minLines: 1,
            maxLines: 5,
          ),
        ),
        const PixelGapX(4),
        PixelIconButton(
          icon: PixelIcon(glyph),
          semanticLabel: label,
          onPressed: act,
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
    children: [
      PixelIconButton(
        icon: const PixelIcon(PixelIcons.close),
        semanticLabel: w.cancel,
        onPressed: onCancel,
      ),
      const PixelGapX(6),
      Expanded(child: bars),
      const PixelGapX(6),
      Text(length, style: quiet(context)),
      const PixelGapX(6),
      PixelIconButton(
        icon: const PixelIcon(_Glyphs.arrowUp),
        semanticLabel: w.send,
        onPressed: onSend,
      ),
    ],
  );

  @override
  EdgeInsets talkPadding(BuildContext context) =>
      sides + EdgeInsets.symmetric(vertical: grid.art(8));

  // The talk ends at a line over the field, as it does under the bar.
  @override
  Widget frame(
    BuildContext context, {
    required Widget talk,
    required Widget field,
  }) {
    final c = _t(context).colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: ClipRect(child: talk)),
        PixelPaint(
          painter: (canvas) => canvas
            ..rect(0, 0, canvas.width, canvas.height, c.surface.face)
            ..rect(0, 0, canvas.width, 1, c.edge),
          child: Padding(
            padding:
                sides + EdgeInsets.only(top: grid.art(5), bottom: grid.art(4)),
            child: field,
          ),
        ),
      ],
    );
  }
}

/// The page's own glyphs, drawn as Pixel's are: 12 pixels square.
abstract final class _Glyphs {
  /// The assistant: a large star and a small one.
  static const sparkles = PixelIconData('sparkles', [
    '............',
    '....#.......',
    '....#....#..',
    '...###..###.',
    '...###...#..',
    '.#######....',
    '...###......',
    '...###......',
    '....#....#..',
    '....#...###.',
    '.........#..',
    '............',
  ]);

  static const microphone = PixelIconData('microphone', [
    '............',
    '.....##.....',
    '....####....',
    '....####....',
    '....####....',
    '..#.####.#..',
    '..#..##..#..',
    '...#....#...',
    '....####....',
    '.....##.....',
    '...######...',
    '............',
  ]);

  static const arrowUp = PixelIconData('arrowUp', [
    '............',
    '.....##.....',
    '....####....',
    '...######...',
    '..##.##.##..',
    '.....##.....',
    '.....##.....',
    '.....##.....',
    '.....##.....',
    '.....##.....',
    '............',
    '............',
  ]);

  static const copy = PixelIconData('copy', [
    '............',
    '.#######....',
    '.#.....#....',
    '.#.....#....',
    '.#..#######.',
    '.#..#.....#.',
    '.#..#.....#.',
    '.####.....#.',
    '....#.....#.',
    '....#.....#.',
    '....#######.',
    '............',
  ]);

  /// A text made shorter: lines, and the last one cut off.
  static const trim = PixelIconData('trim', [
    '............',
    '.##########.',
    '............',
    '.##########.',
    '............',
    '.######.....',
    '........#.#.',
    '.........#..',
    '........#.#.',
    '............',
    '............',
    '............',
  ]);
}

/// A card's bars, drawn as Today's: each over its name, [AssistantBar.now] in
/// the accent. They rise as the card comes.
class _CardBars extends StatelessWidget {
  const _CardBars({required this.w, required this.bars});

  final StintWords w;
  final List<AssistantBar> bars;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final grid = PixelGrid.of(context);
    final style = theme.textTheme.caption;
    final top = bars.fold<double>(1, (top, bar) => math.max(top, bar.value));
    return Semantics(
      container: true,
      label: [for (final bar in bars) bar.spoken(w)].join(w.listSeparator),
      excludeSemantics: true,
      child: SizedBox(
        height: grid.art(50) + grid.ceilExtent(style.fontSize! - grid.art(10)),
        child: LayoutBuilder(
          builder: (context, box) {
            // Whole art pixels fill the row, the first few bars' places a
            // pixel wider where it does not divide.
            final room = grid.floor(box.maxWidth), one = room ~/ bars.length;
            final narrow = bars.any(
              (bar) =>
                  textWidth(context, bar.label(w), style) > grid.art(one - 2),
            );
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, bar) in bars.indexed)
                  SizedBox(
                    width: grid.art(one + (i < room % bars.length ? 1 : 0)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: bar.value / top),
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 400),
                            curve: Curves.easeOutCubic,
                            builder: (context, share, _) => _DaySlot(
                              share: share,
                              today: bar.now,
                              bar: one ~/ 2,
                            ),
                          ),
                        ),
                        const PixelGapY(2),
                        PixelDeviceBox(
                          alignment: Alignment.topCenter,
                          child: Text(
                            narrow ? bar.short(w) : bar.label(w),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            style: style.copyWith(
                              color: bar.now
                                  ? theme.colors.text
                                  : theme.colors.textMuted,
                            ),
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
