part of '../stint_cupertino.dart';

/// A talk over its field. It runs over the page's margins, but for its end
/// where something stands [beside] it.
class _TalkFrame extends StatelessWidget {
  const _TalkFrame({
    required this.talk,
    required this.field,
    this.beside = false,
  });

  final Widget talk, field;
  final bool beside;

  @override
  Widget build(BuildContext context) {
    final over = -_Page.marginOf(context);
    // The page has made room for the keyboard already.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        PositionedDirectional(
          start: over,
          end: beside ? 0 : over,
          top: -8,
          bottom: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: talk),
              // What was done is said over the field, not on it.
              RawToasterKeepClear(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    -over,
                    6,
                    -over,
                    (context.isPhone ? 8 : 20) +
                        (keyboard ? 0 : MediaQuery.paddingOf(context).bottom),
                  ),
                  child: field,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The talk, which follows its end, and the way to it when it is out of sight.
class _FollowEnd extends StatelessWidget {
  const _FollowEnd({
    required this.controller,
    required this.newCount,
    required this.onFollowing,
    required this.child,
  });

  final ScrollController controller;
  final int newCount;
  final ValueChanged<bool> onFollowing;
  final Widget child;

  static const _motion = RawMotion.timed(
    duration: Duration(milliseconds: 220),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return RawFollowEnd(
      controller: controller,
      alignment: Alignment.bottomCenter,
      onFollowingChanged: onFollowing,
      motion: _motion,
      builder: (context, details, child) => Stack(
        fit: StackFit.passthrough,
        children: [
          child,
          Positioned(
            left: 0,
            right: 0,
            bottom: 12,
            child: Center(
              child: RawSwap<bool>(
                value: details.isFollowing,
                motion: _motion,
                sizeMotion: RawMotion.none,
                clipBehavior: Clip.none,
                transitionBuilder: (context, details, child) =>
                    FadeTransition(opacity: details.presence, child: child),
                builder: (context, following) => following
                    ? const SizedBox.shrink()
                    : _Press(
                        label: [
                          if (newCount > 0) words.newCountLabel(newCount),
                          words.followEndLabel,
                        ].join(', '),
                        radius: 20,
                        onPressed: details.toEnd,
                        builder: (context, pressed) => _Raised(
                          radius: 20,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: newCount > 0 ? 16 : 10,
                              vertical: 10,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 8,
                              children: [
                                Icon(
                                  CupertinoIcons.arrow_down,
                                  size: 20,
                                  color: context.accent,
                                ),
                                if (newCount > 0)
                                  Text(
                                    words.newCountLabel(newCount),
                                    style: context.type(15, FontWeight.w600),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// The outline of what one writes in a talk.
class _ComposerBox extends StatelessWidget {
  const _ComposerBox({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.ios(CupertinoColors.secondarySystemGroupedBackground),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: context.ios(CupertinoColors.systemGrey4)),
    ),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Padding(padding: const EdgeInsets.all(3), child: child),
    ),
  );
}

/// The round arrow that sends.
class _SendKey extends StatelessWidget {
  const _SendKey({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => _Plain(
    least: const Size(44, 38),
    onPressed: onPressed,
    child: Icon(
      CupertinoIcons.arrow_up_circle_fill,
      size: 32,
      semanticLabel: context.words.send,
    ),
  );
}

/// The field of a talk, with the microphone while it is empty and the arrow
/// that sends once it is not.
class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.onSend,
    required this.onVoice,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hint;
  final ValueChanged<String> onSend;
  final VoidCallback? onVoice;

  void _send() {
    final text = controller.text;
    if (text.trim().isEmpty) return;
    onSend(text);
    controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final style = context.type(17);
    return _ComposerBox(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 6, 8),
              child: RawEnterToSend(
                controller: controller,
                onSend: _send,
                child: RawTextField(
                  controller: controller,
                  focusNode: focusNode,
                  hintText: hint,
                  minLines: 1,
                  maxLines: 6,
                  style: style,
                  cursorColor: context.accent,
                  selectionColor: context.accent.withValues(alpha: .25),
                  builder: (context, field) => RawTextFieldHint(
                    field: field,
                    hint: Text(
                      hint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: style.copyWith(color: context.quiet),
                    ),
                  ),
                ),
              ),
            ),
          ),
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final empty = controller.text.trim().isEmpty;
              return OnLastLine(
                style: style,
                room: 8,
                child: empty && onVoice != null
                    ? _Plain(
                        least: const Size(44, 38),
                        onPressed: onVoice,
                        child: Icon(
                          CupertinoIcons.mic,
                          size: 24,
                          color: context.quiet,
                          semanticLabel: context.words.speak,
                        ),
                      )
                    : _SendKey(onPressed: empty ? null : _send),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// The lists that open after an @ and a # in the field of a talk.
class _Mentions extends StatelessWidget {
  const _Mentions({required this.triggers, required this.child});

  final List<RawMentionTrigger> triggers;
  final Widget child;

  @override
  Widget build(BuildContext context) => RawMentions(
    triggers: triggers,
    optionsPadding: const EdgeInsets.symmetric(vertical: 6),
    pieceStyle: (_) =>
        TextStyle(color: context.accentInk, fontWeight: FontWeight.w600),
    surfaceBuilder: (context, list) => SizedBox(
      width: math.min(
        MediaQuery.textScalerOf(context).scale(300),
        MediaQuery.sizeOf(context).width - 32,
      ),
      child: _Raised(child: list),
    ),
    headerBuilder: (context, label) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: _Heading(label, small: true),
    ),
    optionBuilder: (context, option, states) => ColoredBox(
      color: states.contains(WidgetState.focused)
          ? context.ios(CupertinoColors.systemFill)
          : const Color(0x00000000),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        child: Row(
          spacing: 12,
          children: [
            ?option.leading,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(option.title, style: context.type(17)),
                  if (option.subtitle case final subtitle?)
                    Text(
                      subtitle,
                      style: context.type(13).copyWith(color: context.quiet),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
    child: child,
  );
}

/// The loudness of a spoken message, bar by bar.
class _Sound extends StatelessWidget {
  const _Sound({
    required this.levels,
    required this.position,
    required this.length,
    required this.onSeek,
  }) : level = null;

  const _Sound.recording(double this.level)
    : levels = const [],
      position = Duration.zero,
      length = Duration.zero,
      onSeek = null;

  final List<double> levels;
  final Duration position, length;
  final ValueChanged<Duration>? onSeek;
  final double? level;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    Widget paint(BuildContext context, RawSoundBarsDetails details) =>
        CustomPaint(
          size: Size.infinite,
          painter: _SoundPainter(
            details,
            heard: context.ios(
              level == null ? CupertinoColors.label : CupertinoColors.systemRed,
            ),
            rest: context.ios(CupertinoColors.systemGrey2),
            ring: context.accent,
            rtl: rtl,
          ),
        );
    return switch (level) {
      final level? => RawSoundBars.recording(
        level: level,
        barExtent: 5,
        height: 32,
        builder: paint,
      ),
      null => RawSoundBars(
        levels: levels,
        position: position,
        duration: length,
        onSeek: onSeek,
        semanticLabel: context.words.voiceMessage,
        barExtent: 5,
        height: 32,
        builder: paint,
      ),
    };
  }
}

class _SoundPainter extends CustomPainter {
  const _SoundPainter(
    this.details, {
    required this.heard,
    required this.rest,
    required this.ring,
    required this.rtl,
  });

  final RawSoundBarsDetails details;
  final Color heard, rest, ring;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final whole = Offset.zero & size, count = details.bars.length;
    final each = size.width / count;
    canvas
      ..save()
      ..clipRect(whole);
    for (final (i, level) in details.bars.indexed) {
      final at = (i + .5 - details.shift) * each;
      final share = (details.played * count - i).clamp(0.0, 1.0);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(rtl ? size.width - at : at, size.height / 2),
            width: 3,
            height: math.max(3, size.height * level),
          ),
          const Radius.circular(1.5),
        ),
        Paint()..color = Color.lerp(rest, heard, share)!,
      );
    }
    canvas.restore();
    if (details.states.contains(WidgetState.focused)) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(whole.inflate(3), const Radius.circular(8)),
        Paint()
          ..color = ring
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }
  }

  @override
  bool shouldRepaint(_SoundPainter old) => true;
}

/// A message in its bubble, the reader's own at the end in the accent.
class _Bubble extends StatelessWidget {
  const _Bubble(
    this.text, {
    required this.own,
    required this.position,
    required this.sender,
    required this.time,
    required this.status,
  });

  final String text;
  final bool own;
  final RawChatRunPosition position;
  final String? sender;
  final DateTime? time;
  final RawChatStatus? status;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    final starts =
        position == RawChatRunPosition.single ||
        position == RawChatRunPosition.first;
    final ends =
        position == RawChatRunPosition.single ||
        position == RawChatRunPosition.last;
    const round = Radius.circular(18), joined = Radius.circular(5);
    final ink = own ? context.onAccent : null;
    final small = context.type(13).copyWith(color: context.quiet);
    return Align(
      alignment: own
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: MergeSemantics(
          child: Column(
            crossAxisAlignment: own
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            spacing: 3,
            children: [
              if (sender case final sender? when !own && starts)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(sender, style: small),
                ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: own
                      ? context.accent
                      : context.ios(CupertinoColors.systemGrey5),
                  // The corner by the speaker is the sharp one.
                  borderRadius: BorderRadiusDirectional.only(
                    topStart: round,
                    topEnd: round,
                    bottomStart: !own && ends ? joined : round,
                    bottomEnd: own && ends ? joined : round,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  child: Text(
                    text,
                    style: context.type(17).copyWith(color: ink),
                  ),
                ),
              ),
              if (time case final time? when ends)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    [
                      w.clock(minuteOfDay(time)),
                      if (own && status == RawChatStatus.delivered)
                        RawWidgetsLocalizations.of(context)
                            .chatMessageDeliveredLabel
                      else if (own && status == RawChatStatus.read)
                        RawWidgetsLocalizations.of(context)
                            .chatMessageReadLabel,
                    ].join(w.dot),
                    style: small,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Words that come in where they stand.
class _FadesIn extends RawArrivalPainter {
  const _FadesIn();

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    canvas.saveLayer(
      arrival.box.inflate(2),
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, arrival.presence.clamp(0.0, 1.0)),
    );
    arrival.paint();
    canvas.restore();
  }
}
