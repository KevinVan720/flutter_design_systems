part of '../stint_frosted.dart';

extension _Assistant on _WorkspaceState {
  Widget assistant() => AboveKeyboard(
    child: _Page(
      scroll: false,
      topBar: FrostedAppBar(
        title: Text(w.assistant),
        actions: [
          ListenableBuilder(
            listenable: c.assistant,
            builder: (context, _) => c.assistant.entries.isEmpty
                ? const SizedBox.shrink()
                : _IconAct(
                    icon: LucideIcons.squarePen,
                    label: w.newChat,
                    act: c.assistant.newChat,
                  ),
          ),
          command,
        ],
      ),
      body: data(() => AssistantPage(model: c, kit: const _FrostedAssistant())),
    ),
  );
}

/// The Assistant page in Frosted's parts.
class _FrostedAssistant extends AssistantKit {
  const _FrostedAssistant();

  FrostedThemeData _t(BuildContext context) => context.frostedTheme;

  @override
  TextStyle body(BuildContext context) =>
      _t(context).textTheme.bodyLarge.copyWith(height: 1.5);
  @override
  TextStyle quiet(BuildContext context) =>
      _t(context).textTheme.bodySmall
          .copyWith(color: _t(context).colorScheme.textSecondary);
  @override
  TextStyle strong(BuildContext context) => _t(context).textTheme.titleLarge;
  @override
  TextStyle greeting(BuildContext context) =>
      _t(context).textTheme.headlineSmall;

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
  }) => FrostedSwap<T>(value: value, builder: builder, alignment: at);

  @override
  Widget rows<T>(
    List<T> items, {
    required Object? Function(T item) keyOf,
    required RawAnimatedRowBuilder<T> builder,
    double spacing = 0,
  }) => FrostedAnimatedRows<T>(
    items: items,
    keyOf: keyOf,
    itemBuilder: builder,
    spacing: spacing,
  );

  @override
  Widget mark(RawWorkState state, {String? label}) =>
      FrostedWorkMark(state: state, semanticLabel: label);

  @override
  Widget count(int value, String Function(num value) format, TextStyle style) =>
      FrostedCounter.number(value, format: format, textStyle: style);

  @override
  Widget arriving(
    InlineSpan span, {
    required bool done,
    required bool isNew,
    required TextStyle style,
  }) => FrostedArrivingText.rich(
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
    builder: (context) => FrostedFollowEnd(
      keepInView: question,
      alignment: wayAt,
      style: FrostedStyle(
        padding: WidgetStatePropertyAll(
          _bleed(context) +
              const EdgeInsets.symmetric(vertical: FrostedSpacing.s12),
        ),
      ),
      controller: controller,
      newCount: newCount,
      onFollowingChanged: onFollowing,
      child: child,
    ),
  );

  @override
  Widget change(BuildContext context, StintWords w, List<RawCodeLine> lines) =>
      FrostedCodeBlock.lines(
        lines,
        wrap: true,
        textDirection: Directionality.of(context),
        copyable: false,
        style: RawStyle.from(
          textStyle: _t(context).textTheme.bodyMedium.copyWith(height: 1.5),
        ),
      );

  @override
  Widget sound(
    StintWords w,
    List<double> levels, {
    required Duration position,
    required Duration length,
    required ValueChanged<Duration> onSeek,
  }) => FrostedSoundBars(
    levels: levels,
    position: position,
    duration: length,
    onSeek: onSeek,
    semanticLabel: w.voiceMessage,
  );

  @override
  Widget recording(StintWords w, double level) =>
      FrostedSoundBars.recording(level);

  @override
  Widget said(BuildContext context, String text, {Widget? voice}) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: 8,
    children: [
      if (voice != null)
        FrostedCard(
          padding: const EdgeInsetsDirectional.fromSTEB(6, 6, 14, 6),
          child: voice,
        ),
      SizedBox(
        width: double.infinity,
        child: FrostedMessageBubble(side: RawChatSide.outgoing, text: text),
      ),
    ],
  );

  @override
  Widget fold({
    required Widget title,
    required Widget mark,
    required Widget child,
  }) => FrostedDisclosure(title: title, leading: mark, child: child);

  @override
  Widget card(BuildContext context, Widget child) => FrostedCard(child: child);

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
      _t(context).textTheme.titleLarge;

  @override
  Widget row(
    BuildContext context, {
    required bool first,
    required Widget child,
  }) => DecoratedBox(
    decoration: BoxDecoration(
      border: first
          ? null
          : Border(top: BorderSide(color: _t(context).colorScheme.border)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: child,
    ),
  );

  @override
  Widget button(String label, VoidCallback onPressed, {bool main = false}) =>
      main
      ? FrostedButton(onPressed: onPressed, child: Text(label))
      : FrostedButton.glass(onPressed: onPressed, child: Text(label));

  @override
  Widget quietButton(
    String label,
    VoidCallback onPressed, {
    Widget? icon,
    FocusNode? focusNode,
  }) => FrostedButton.quiet(
    size: FrostedButtonSize.small,
    icon: icon,
    focusNode: focusNode,
    onPressed: onPressed,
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
    if (!large) {
      final wide = FrostedBreakpoints.isWide(context);
      return FrostedButton.glass(
        icon: Icon(_glyphs[thing]),
        onPressed: onPressed,
        style: FrostedStyle(
          minimumSize: WidgetStatePropertyAll(Size(0, wide ? 32 : 40)),
          padding: WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: wide ? 12 : 14),
          ),
          iconSize: const WidgetStatePropertyAll(16),
        ),
        child: Text(label),
      );
    }
    // A card's own press is a link's; this one asks.
    return FrostedPressable(
      onPressed: onPressed,
      semanticLabel: label,
      radius: FrostedBreakpoints.isWide(context)
          ? FrostedCorners.r20
          : FrostedCorners.r18,
      child: FrostedCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          spacing: 12,
          children: [
            FrostedIconMark(
              Icon(_glyphs[thing]),
              hue: _t(context).hue(thing.index),
            ),
            Expanded(
              child: Text(label, style: _t(context).textTheme.titleMedium),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget remove(String label, VoidCallback onPressed) => _IconAct(
    icon: LucideIcons.x,
    label: label,
    act: onPressed,
    size: FrostedIconButtonSize.small,
  );

  @override
  Widget play(
    StintWords w, {
    required bool playing,
    required VoidCallback onPressed,
  }) => FrostedIconButton(
    swap<bool>(
      playing,
      (context, playing) =>
          Icon(playing ? LucideIcons.pause : LucideIcons.play),
      at: Alignment.center,
    ),
    size: FrostedIconButtonSize.small,
    semanticLabel: playing ? w.pause : w.play,
    onPressed: onPressed,
  );

  @override
  Widget copyIcon({required bool copied}) =>
      Icon(copied ? LucideIcons.check : LucideIcons.copy);

  @override
  Widget waiting() => const FrostedSkeleton.text();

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
  }) => FrostedComposer(
    controller: controller,
    focusNode: focusNode,
    hintText: w.assistantHint,
    busy: busy,
    onSend: onSend,
    onStop: onStop,
    onVoice: onVoice,
  );

  @override
  Widget speaking(
    BuildContext context,
    StintWords w, {
    required Widget bars,
    required String length,
    required VoidCallback onCancel,
    required VoidCallback onSend,
  }) => FrostedSurface(
    material: FrostedMaterial.well,
    borderRadius: BorderRadius.circular(24),
    padding: const EdgeInsets.all(4),
    child: Row(
      spacing: 10,
      children: [
        FrostedIconButton(
          const Icon(LucideIcons.x),
          semanticLabel: w.cancel,
          onPressed: onCancel,
        ),
        Expanded(child: bars),
        Text(
          length,
          style: quiet(context)
              .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
        FrostedIconButton(
          const Icon(LucideIcons.arrowUp),
          semanticLabel: w.send,
          onPressed: onSend,
        ),
      ],
    ),
  );

  // The talk runs to the window's sides and up to a phone's bar, so that no
  // card's shadow is cut; its rows keep to the page's margins.
  static EdgeInsets _bleed(BuildContext context) {
    final wide = FrostedBreakpoints.isWide(context);
    final room = wide ? FrostedInsets.screenWide : FrostedInsets.screen;
    final beside = WideWindow.beside(context);
    return EdgeInsets.only(
      left: room.left + beside,
      right: room.right + beside,
      top: wide ? 0 : FrostedBreakpoints.gap(context),
    );
  }

  @override
  EdgeInsets talkPadding(BuildContext context) =>
      _bleed(context) + const EdgeInsets.symmetric(vertical: _GoesOut.reach);

  @override
  Widget frame(
    BuildContext context, {
    required Widget talk,
    required Widget field,
  }) {
    final bleed = _bleed(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: -bleed.left,
                right: -bleed.right,
                top: -bleed.top,
                bottom: 0,
                child: Stack(
                  fit: StackFit.expand,
                  children: [talk, const _GoesOut()],
                ),
              ),
            ],
          ),
        ),
        field,
        SizedBox(height: FrostedBreakpoints.isWide(context) ? 20 : 8),
      ],
    );
  }
}

/// The page's light coming back over the talk, so that it goes out softly at
/// the field, and on a wide window under the page's title. (A mask over the
/// talk itself would take the light from behind its cards' glass.)
class _GoesOut extends StatelessWidget {
  const _GoesOut();

  /// How far it takes.
  static const reach = 24.0;

  @override
  Widget build(BuildContext context) {
    Widget end(bool top) => ClipRect(
      clipper: _End(top: top),
      // As large as the talk, for the light to lie where the page's lies.
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (rect) => LinearGradient(
          begin: top ? Alignment.topCenter : Alignment.bottomCenter,
          end: top ? Alignment.bottomCenter : Alignment.topCenter,
          colors: const [Color(0xff000000), Color(0x00000000)],
          stops: [0, reach / rect.height],
        ).createShader(rect),
        child: const FrostedBackdropView(),
      ),
    );
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (FrostedBreakpoints.isWide(context)) end(true),
          end(false),
        ],
      ),
    );
  }
}

class _End extends CustomClipper<Rect> {
  const _End({required this.top});

  final bool top;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(
    0,
    top ? 0 : size.height - _GoesOut.reach,
    size.width,
    _GoesOut.reach,
  );

  @override
  bool shouldReclip(_End old) => top != old.top;
}

/// A card's bars in Today's well: each over its name, [AssistantBar.now] in
/// full light. They grow in as the card comes.
class _CardBars extends StatelessWidget {
  const _CardBars({required this.w, required this.bars});

  final StintWords w;
  final List<AssistantBar> bars;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final style = t.textTheme.labelSmall;
    final scaler = MediaQuery.textScalerOf(context);
    final motion = FrostedMotion.of(context);
    final top = bars.fold<double>(1, (top, bar) => math.max(top, bar.value));
    return Semantics(
      container: true,
      label: [for (final bar in bars) bar.spoken(w)].join(w.listSeparator),
      excludeSemantics: true,
      child: SizedBox(
        height: 132 * scaler.scale(1).clamp(1.0, 1.4),
        child: _Well(
          padding: const EdgeInsets.fromLTRB(10, 14, 10, 10),
          child: LayoutBuilder(
            builder: (context, box) {
              final slot = box.maxWidth / bars.length;
              final narrow = bars.any(
                (bar) =>
                    TextPainter.computeWidth(
                      text: TextSpan(text: bar.label(w), style: style),
                      textDirection: Directionality.of(context),
                      textScaler: scaler,
                    ) >
                    slot - 6,
              );
              return Row(
                children: [
                  for (final bar in bars)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 8,
                        children: [
                          Expanded(
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: bar.value),
                              duration: motion.slow,
                              curve: motion.curve,
                              builder: (context, value, _) => CustomPaint(
                                size: Size.infinite,
                                painter: _BarPainter(
                                  hue: t.hues.iris,
                                  floor: t.colorScheme.border,
                                  empty: t.colorScheme.textTertiary,
                                  value: value,
                                  top: top,
                                  lit: bar.now,
                                ),
                              ),
                            ),
                          ),
                          Text(
                            narrow ? bar.short(w) : bar.label(w),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            style: bar.now
                                ? style.copyWith(
                                    color: t.colorScheme.textPrimary,
                                    fontWeight: FontWeight.w700,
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
        ),
      ),
    );
  }
}
