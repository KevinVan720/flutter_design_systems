part of '../stint_frosted.dart';

/// A talk: its messages, the newest at the foot, and the field to write in.
/// It runs to the window's sides, so that no card's shadow is cut; its words
/// keep to a column in the middle.
class _TalkView extends StatefulWidget {
  const _TalkView(this.talk, {super.key, this.beside = false});
  final Talk talk;

  /// Whether something stands at its end, where the talk then stops short.
  final bool beside;

  /// How wide the column is.
  static const width = 800.0;

  @override
  State<_TalkView> createState() => _TalkViewState();
}

class _TalkViewState extends State<_TalkView> {
  final scroll = ScrollController();
  final field = RawMentionsController();
  final focus = FocusNode();
  int seen = 0;
  bool atEnd = true, speaking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.host.c.crew.read(widget.talk);
    });
  }

  @override
  void dispose() {
    scroll.dispose();
    field.dispose();
    focus.dispose();
    super.dispose();
  }

  void _send(String text) {
    if (text.trim().isEmpty) return;
    context.host.c.crew.say(widget.talk, text);
    _toEnd();
  }

  // What was said into the microphone: the study hears a suggestion.
  void _spoke(Duration length) {
    final crew = context.host.c.crew, talk = widget.talk;
    setState(() => speaking = false);
    final offer = crew.offersIn(talk).firstOrNull;
    if (offer == null) {
      crew.say(talk, 'Thank you, that’s all for now.', voice: length);
    } else {
      crew.ask(talk, offer, voice: length);
    }
    _toEnd();
  }

  void _toEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!scroll.hasClients) return;
    scroll.animateTo(
      scroll.position.maxScrollExtent,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  });

  // The page's margins, which the talk runs over.
  EdgeInsets _bleed(BuildContext context) {
    final wide = FrostedBreakpoints.isWide(context);
    final room = wide ? FrostedInsets.screenWide : FrostedInsets.screen;
    final beside = WideWindow.beside(context);
    final end = widget.beside ? 12.0 : room.right + beside;
    final ltr = Directionality.of(context) == TextDirection.ltr;
    return EdgeInsets.only(
      left: ltr ? room.left + beside : end,
      right: ltr ? end : room.right + beside,
      top: wide ? 0 : FrostedBreakpoints.gap(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, talk = widget.talk;
    final messages = talk.messages, phone = context.isPhone;
    if (atEnd) seen = messages.length;
    final offers = crew.offersIn(talk);
    final bleed = _bleed(context);
    // Between two, what Maya writes stands on her side, as in every chat; in
    // a room everybody has a face and the lines stand under each other.
    final sides = !talk.isRoom;
    final list = FrostedFollowEnd(
      controller: scroll,
      newCount: atEnd ? 0 : messages.length - seen,
      onFollowingChanged: (following) => setState(() {
        atEnd = following;
        seen = messages.length;
      }),
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          controller: scroll,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: Padding(
              padding: EdgeInsets.only(left: bleed.left, right: bleed.right),
              child: _TalkColumn(
                // A short talk stands at the foot, over the field.
                alignment: Alignment.bottomCenter,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: _GoesOut.reach + 4),
                    if (messages.isEmpty) _TalkStart(talk),
                    for (final (i, m) in messages.indexed)
                      _MessageLine(
                        m,
                        key: ObjectKey(m),
                        sides: sides,
                        follows: i > 0 && _follows(messages[i - 1], m),
                        followed:
                            i + 1 < messages.length &&
                            _follows(m, messages[i + 1]),
                      ),
                    const SizedBox(height: _GoesOut.reach),
                  ],
                ),
              ),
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
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: -bleed.left,
                right: -bleed.right,
                top: -bleed.top,
                bottom: 0,
                child: Stack(
                  fit: StackFit.expand,
                  children: [list, const _GoesOut()],
                ),
              ),
            ],
          ),
        ),
        _TalkColumn(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (offers.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    child: Row(
                      spacing: 8,
                      children: [
                        for (final offer in offers)
                          FrostedButton.glass(
                            size: FrostedButtonSize.small,
                            onPressed: () {
                              crew.ask(talk, offer);
                              _toEnd();
                            },
                            icon: _Face(offer.agent, size: 18),
                            child: Text(offer.text),
                          ),
                      ],
                    ),
                  ),
                ),
              if (speaking)
                _Speaking(
                  onCancel: () => setState(() => speaking = false),
                  onSend: _spoke,
                )
              else
                _Writing(
                  field: field,
                  focus: focus,
                  hint: talk.isRoom
                      ? phone
                            ? 'Message, or @ an agent'
                            : 'Write a message, or type @ to ask an agent'
                      : 'Message ${crew.titleOf(talk)}',
                  onSend: _send,
                  onVoice: () => setState(() => speaking = true),
                ),
              SizedBox(height: FrostedBreakpoints.isWide(context) ? 20 : 8),
            ],
          ),
        ),
      ],
    );
  }

  // Whether [next] goes on with what [message] said: the same author, within
  // ten minutes.
  static bool _follows(Message message, Message next) =>
      message.who == next.who &&
      next.at.difference(message.at).inMinutes.abs() < 10;
}

/// The one column of a talk: its messages and its field.
class _TalkColumn extends StatelessWidget {
  const _TalkColumn({
    required this.child,
    this.alignment = Alignment.topCenter,
  });
  final Widget child;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => Align(
    alignment: alignment,
    heightFactor: alignment == Alignment.topCenter ? 1 : null,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _TalkView.width),
      child: child,
    ),
  );
}

/// What stands in a talk before its first message.
class _TalkStart extends StatelessWidget {
  const _TalkStart(this.talk);
  final Talk talk;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew;
    final agent = switch (talk.only) {
      final who? => agentOf(who),
      null => null,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        spacing: 12,
        children: [
          _TalkFace(talk, size: 52),
          Text(crew.titleOf(talk), style: context.type.titleLarge),
          Text(
            agent?.about ??
                (talk.isRoom
                    ? 'Nobody has written here yet.'
                    : 'Say hello, or ask something.'),
            textAlign: TextAlign.center,
            style: context.quietStyle,
          ),
        ],
      ),
    );
  }
}

/// The field, with the lists that open after an @ and a #.
class _Writing extends StatelessWidget {
  const _Writing({
    required this.field,
    required this.focus,
    required this.hint,
    required this.onSend,
    this.onVoice,
  });

  final RawMentionsController field;
  final FocusNode focus;
  final String hint;
  final ValueChanged<String> onSend;
  final VoidCallback? onVoice;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c;
    return FrostedMentions(
      triggers: [
        RawMentionTrigger(
          '@',
          label: 'Agents and people',
          options: [
            for (final id in [
              for (final agent in agents) agent.id,
              for (final person in team)
                if (person.id != 'maya') person.id,
            ])
              RawMentionOption(
                '@${crew.shortName(id)}',
                title: c.personName(id),
                subtitle: agentOf(id)?.job ?? c.roleOf(id),
                leading: _Face(id, size: 28),
                value: id,
              ),
          ],
        ),
        RawMentionTrigger(
          '#',
          label: 'Tasks',
          options: [
            for (final task in c.data.tasks)
              if (!task.done)
                RawMentionOption(
                  c.words.text(task.title),
                  title: c.words.text(task.title),
                  subtitle: c.projectName(task.project),
                  value: task,
                ),
          ],
        ),
      ],
      hueOf: (m) => switch (m.value) {
        final String who when agentOf(who) != null => _hueOf(context, who),
        _ => context.frostedTheme.hue(0),
      },
      child: FrostedComposer(
        controller: field,
        focusNode: focus,
        hintText: hint,
        onSend: onSend,
        onVoice: onVoice,
      ),
    );
  }
}

/// The field while Maya speaks: the sound of it, how long it is, and the two
/// ways out.
class _Speaking extends StatefulWidget {
  const _Speaking({required this.onCancel, required this.onSend});
  final VoidCallback onCancel;
  final ValueChanged<Duration> onSend;

  @override
  State<_Speaking> createState() => _SpeakingState();
}

class _SpeakingState extends State<_Speaking>
    with SingleTickerProviderStateMixin {
  late final Ticker ticker;
  Duration length = Duration.zero;

  @override
  void initState() {
    super.initState();
    ticker = createTicker((elapsed) => setState(() => length = elapsed))
      ..start();
  }

  @override
  void dispose() {
    ticker.dispose();
    super.dispose();
  }

  // The study listens to nothing: a voice's rise and fall, reckoned.
  double get level {
    final t = length.inMilliseconds / 1000;
    final phrase = math.max(0.0, math.sin(t * 1.9)) * .5 + .35;
    return (phrase * (.55 + .45 * math.sin(t * 11.3).abs())).clamp(.08, 1);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.crew.c.words;
    return FrostedSurface(
      material: FrostedMaterial.well,
      borderRadius: BorderRadius.circular(24),
      padding: const EdgeInsets.all(4),
      child: Row(
        spacing: 10,
        children: [
          FrostedIconButton(
            const Icon(LucideIcons.x),
            semanticLabel: w.cancel,
            onPressed: widget.onCancel,
          ),
          Expanded(child: FrostedSoundBars.recording(level)),
          Text(
            _lengthOf(length),
            style: context.quietStyle.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          FrostedIconButton(
            const Icon(LucideIcons.arrowUp),
            semanticLabel: w.send,
            onPressed: () => widget.onSend(
              length < const Duration(seconds: 1)
                  ? const Duration(seconds: 1)
                  : length,
            ),
          ),
        ],
      ),
    );
  }
}

String _lengthOf(Duration length) =>
    '${length.inMinutes}:${(length.inSeconds % 60).toString().padLeft(2, '0')}';

/// A spoken message: play it, or read what was heard.
class _VoiceBars extends StatefulWidget {
  const _VoiceBars(this.length);
  final Duration length;

  @override
  State<_VoiceBars> createState() => _VoiceBarsState();
}

class _VoiceBarsState extends State<_VoiceBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController play =
      AnimationController(vsync: this, duration: widget.length)
        ..addListener(() => setState(() {}))
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) play.value = 0;
        });

  static final _levels = [
    for (var i = 0; i < 36; i++)
      .2 + .75 * (math.sin(i * .7).abs() * (.5 + .5 * math.cos(i * 1.7).abs())),
  ];

  @override
  void dispose() {
    play.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.crew.c.words;
    return FrostedCard(
      padding: const EdgeInsetsDirectional.fromSTEB(6, 6, 14, 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          FrostedIconButton(
            Icon(play.isAnimating ? LucideIcons.pause : LucideIcons.play),
            size: FrostedIconButtonSize.small,
            semanticLabel: play.isAnimating ? w.pause : w.play,
            onPressed: () =>
                setState(() => play.isAnimating ? play.stop() : play.forward()),
          ),
          SizedBox(
            width: 170,
            child: FrostedSoundBars(
              levels: _levels,
              position: widget.length * play.value,
              duration: widget.length,
              onSeek: (at) => play.value =
                  at.inMilliseconds / math.max(1, widget.length.inMilliseconds),
              semanticLabel: w.voiceMessage,
            ),
          ),
          Text(_lengthOf(widget.length), style: context.quietStyle),
        ],
      ),
    );
  }
}

/// One message: who, when, the words, and what came with them.
class _MessageLine extends StatelessWidget {
  const _MessageLine(
    this.message, {
    super.key,
    required this.sides,
    required this.follows,
    required this.followed,
  });
  final Message message;

  /// Whether Maya's words stand on her side of the talk.
  final bool sides;

  /// Whether the message before is from the same teammate, and the one after.
  final bool follows, followed;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, m = message, phone = context.isPhone;
    final style = context.type.bodyLarge.copyWith(height: 1.5);
    if (sides && m.who == 'maya') {
      return Padding(
        padding: EdgeInsets.only(top: follows ? 3 : 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 8,
          children: [
            if (m.voice case final length?) _VoiceBars(length),
            SizedBox(
              width: double.infinity,
              child: FrostedMessageBubble(
                side: RawChatSide.outgoing,
                text: m.text,
                position: switch ((follows, followed)) {
                  (false, false) => RawChatRunPosition.single,
                  (false, true) => RawChatRunPosition.first,
                  (true, true) => RawChatRunPosition.middle,
                  (true, false) => RawChatRunPosition.last,
                },
              ),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.only(top: follows ? 8 : 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: phone ? 10 : 14,
        children: [
          SizedBox(width: 36, child: follows ? null : _Face(m.who)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!follows)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    spacing: 8,
                    children: [
                      Flexible(
                        child: Text(
                          crew.shortName(m.who),
                          style: context.type.titleMedium,
                        ),
                      ),
                      Text(crew.stamp(m.at), style: context.type.labelSmall),
                    ],
                  ),
                if (m.work != null) _WorkLine(m),
                if (m.voice case final length?)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: _VoiceBars(length),
                  ),
                if (m.arrived) ...[
                  const SizedBox(height: 2),
                  FrostedArrivingText.rich(
                    _spoken(context, m.text, style),
                    done: true,
                    isNew: m.isNew && m.work != null,
                    textStyle: style,
                  ),
                  if (m.card != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: _Appear(isNew: m.isNew, child: _MessageCard(m)),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Comes in softly when it is new.
class _Appear extends StatelessWidget {
  const _Appear({required this.isNew, required this.child});
  final bool isNew;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: isNew ? 0 : 1, end: 1),
    duration: const Duration(milliseconds: 420),
    curve: Curves.easeOutCubic,
    // The glass forms with its own words; a blur under an Opacity turns grey.
    builder: (context, v, child) => FrostedPresence(
      value: v,
      child: Transform.translate(offset: Offset(0, 10 * (1 - v)), child: child),
    ),
    child: child,
  );
}

/// What the agent did for its answer: live while it works, then one line that
/// unfolds.
class _WorkLine extends StatefulWidget {
  const _WorkLine(this.message);
  final Message message;

  @override
  State<_WorkLine> createState() => _WorkLineState();
}

class _WorkLineState extends State<_WorkLine> {
  bool open = false;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, work = widget.message.work!;
    final small = context.type.bodySmall;
    final steps = work.stopped
        ? const <String>[]
        : work.finished
        ? (open ? work.steps : const <String>[])
        : work.steps.take(work.done).toList();
    final length = work.seconds < 60
        ? '${work.seconds} s'
        : '${(work.seconds / 60).round()} min';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FrostedSwap<(bool, bool)>(
          value: (work.finished, work.stopped),
          builder: (context, state) => state.$2
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    Text('Stopped', style: small),
                    FrostedButton.quiet(
                      size: FrostedButtonSize.small,
                      onPressed: () => crew.start(widget.message),
                      child: const Text('Try again'),
                    ),
                  ],
                )
              : state.$1
              ? FrostedPressable(
                  onPressed: () => setState(() => open = !open),
                  expanded: open,
                  radius: 8,
                  semanticLabel: 'Worked for $length',
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 4,
                      children: [
                        Text('Worked for $length', style: small),
                        AnimatedRotation(
                          turns: open ? .25 : 0,
                          duration: FrostedMotion.of(context).fast,
                          child: Icon(
                            LucideIcons.chevronRight,
                            size: 14,
                            color: context.ink.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    const FrostedWorkMark(
                      state: RawWorkState.working,
                      size: 18,
                    ),
                    Text('Working', style: small),
                    FrostedButton.quiet(
                      size: FrostedButtonSize.small,
                      onPressed: () => crew.stop(widget.message),
                      child: const Text('Stop'),
                    ),
                  ],
                ),
        ),
        FrostedAnimatedRows<String>(
          items: steps,
          keyOf: (s) => s,
          itemBuilder: (context, step) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              spacing: 8,
              children: [
                Icon(
                  LucideIcons.check,
                  size: 14,
                  color: context.ink.textTertiary,
                ),
                Expanded(child: Text(step, style: small)),
              ],
            ),
          ),
        ),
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
