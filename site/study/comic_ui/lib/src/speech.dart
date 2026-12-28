part of '../stint_comic.dart';

/// What a teammate says in a talk, in a balloon under their name. One that
/// [follows] another has no second tail. The reader's own is in their colour.
class _Says extends StatelessWidget {
  const _Says(this.who, {required this.follows, required this.child});

  final String who;
  final bool follows;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.comicTheme.colors, own = who == 'maya';
    return Padding(
      padding: EdgeInsets.only(top: follows ? 0 : ComicSpace.tight),
      child: ComicBalloon(
        null,
        style: ComicStyle(
          backgroundColor: WidgetStatePropertyAll(
            own ? c.currentUserBackground : c.paper,
          ),
          foregroundColor: WidgetStatePropertyAll(own ? c.text : c.onPaper),
        ),
        tail: follows ? ComicTail.none : ComicTail.side,
        child: child,
      ),
    );
  }
}

/// What an agent is at before it says anything: a cloud.
class _Thinks extends StatelessWidget {
  const _Thinks({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: ComicSpace.close),
    child: _Cloud(
      child: ComicLetteringScope(
        context.comicTheme.colors.onPaper,
        // A thought is short, and stands clear of its puffs.
        child: Container(
          width: MediaQuery.textScalerOf(context).scale(250),
          padding: const EdgeInsets.symmetric(
            horizontal: ComicSpace.close,
            vertical: ComicSpace.tight,
          ),
          child: child,
        ),
      ),
    ),
  );
}

/// A cloud, its two bubbles going back to whose thought it is. It begins where a
/// balloon with a tail begins.
class _Cloud extends StatelessWidget {
  const _Cloud({this.small = false, required this.child});

  final bool small;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.comicTheme, c = t.colors;
    Widget bubble(double size) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.paper,
        shape: BoxShape.circle,
        border: Border.all(color: c.outline, width: t.rule()),
      ),
    );
    // A small one's words begin where those of a small balloon do: its bubbles
    // stand in the room before it.
    final start = small ? 5.0 : 16.0;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(start: start),
          child: ComicBalloon(
            null,
            small: small,
            form: ComicBalloonForm.cloud,
            tail: ComicTail.none,
            child: child,
          ),
        ),
        PositionedDirectional(start: start - 16, bottom: 4, child: bubble(7)),
        PositionedDirectional(start: start - 9, bottom: 10, child: bubble(11)),
      ],
    );
  }
}

/// The hand a message is written in: long answers are read, not lettered.
TextStyle _handOf(BuildContext context) =>
    context.comicTheme.type.body.copyWith(
      fontSize: 16,
      height: 1.4,
      // The balloon sets the ink.
      color: DefaultTextStyle.of(context).style.color,
    );

/// Words as they come.
class _Arrives extends StatelessWidget {
  const _Arrives(this.span, {required this.isNew});

  final InlineSpan span;
  final bool isNew;

  @override
  Widget build(BuildContext context) => ComicArrivingText.rich(
    switch (span) {
      TextSpan(:final text, :final children?) => TextSpan(
        text: text,
        children: children,
      ),
      final span => span,
    },
    done: true,
    isNew: isNew,
    textStyle: _handOf(context),
  );
}

/// A question as a scene: the agent before a print of its own colour, the
/// question in its balloon, and under them what it is about and the answers.
class _Scene extends StatelessWidget {
  const _Scene({
    required this.who,
    required this.says,
    required this.caption,
    required this.act,
    required this.child,
  });

  final String who, says, caption;
  final Widget act, child;

  @override
  Widget build(BuildContext context) {
    final phone = context.isPhone;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Print(
          color: _printOf(context, who),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: ComicCaption(Text(caption))),
                  // The panel's other corner.
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: context.comicTheme.colors.card,
                      border: BorderDirectional(
                        start: _ink(context, 2.5),
                        bottom: _ink(context, 2.5),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: 2.5,
                        bottom: 2.5,
                      ),
                      child: act,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  ComicSpace.gap,
                  ComicSpace.fine,
                  ComicSpace.gap,
                  ComicSpace.gap,
                ),
                child: Row(
                  spacing: ComicSpace.close,
                  children: [
                    _Face(who, size: phone ? 48 : 60),
                    Expanded(
                      child: ComicBalloon(
                        null,
                        tail: ComicTail.side,
                        child: Text(
                          says,
                          style: _lettered(context, says, phone ? 20 : 24)
                              .copyWith(
                                color: context.comicTheme.colors.onPaper,
                                height: 1.1,
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(padding: const EdgeInsets.all(ComicSpace.gap), child: child),
      ],
    );
  }
}

/// A teammate at a task: a person says what they are at, an agent thinks of it.
class _AtTask extends StatelessWidget {
  /// Where the words in a small balloon begin, after its tail and its rim.
  static const words = 33.5;

  const _AtTask({
    required this.who,
    required this.title,
    required this.facts,
    required this.time,
    required this.onPressed,
  });

  final String who, title, facts;
  final Widget time;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.comicTheme, agent = agentOf(who) != null;
    // Large words need the end's room.
    final under = context.isPhone && largeText(context);
    return _InkRow(
      onPressed: onPressed,
      leading: _Face(who, size: 40),
      trailing: under ? null : time,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: ComicSpace.tight,
        children: [
          if (agent)
            _Cloud(small: true, child: Text(title, style: t.type.balloon))
          else
            ComicBalloon(
              null,
              small: true,
              tail: ComicTail.side,
              child: Text(title, style: t.type.balloon),
            ),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: words),
            child: Text(facts, style: t.type.small),
          ),
          if (under)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: words),
              child: time,
            ),
        ],
      ),
    );
  }
}

/// The field of a talk and the one button after it: to speak while it is empty,
/// to send once there are words.
class _Writes extends StatelessWidget {
  const _Writes({
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.triggers,
    required this.onSend,
    required this.onVoice,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hint;
  final List<RawMentionTrigger> triggers;
  final ValueChanged<String> onSend;
  final VoidCallback? onVoice;

  @override
  Widget build(BuildContext context) => CommentField(
    controller: controller,
    onSend: onSend,
    builder: (context, text, send) {
      final w = context.words, speaks = send == null && onVoice != null;
      final field = ComicTextField(
        controller: text,
        focusNode: focusNode,
        labelText: hint,
        showLabel: false,
        hintText: hint,
        minLines: 1,
        maxLines: 6,
      );
      return _WithKey(
        sleeps: onVoice == null,
        row: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: ComicSpace.close,
          children: [
            Expanded(
              child: triggers.isEmpty
                  ? field
                  : ComicMentions(triggers: triggers, child: field),
            ),
            _IconAct(
              icon: speaks ? LucideIcons.mic : LucideIcons.arrowUp,
              label: speaks ? w.speak : w.send,
              act: speaks ? onVoice : send,
              main: !speaks,
            ),
          ],
        ),
      );
    },
  );
}

/// A field's [row] with its key, whose shadow ends where the talk does.
class _WithKey extends StatelessWidget {
  const _WithKey({required this.row, this.sleeps = false});

  final Widget row;

  /// Whether the key has no shadow until there are words to send.
  final bool sleeps;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(end: sleeps ? 0 : ComicSpace.nib),
    child: row,
  );
}

/// The field's place while a message is spoken.
class _Speaks extends StatelessWidget {
  const _Speaks({
    required this.level,
    required this.length,
    required this.onCancel,
    required this.onSend,
  });

  final double level;
  final String length;
  final VoidCallback onCancel, onSend;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return _WithKey(
      row: Row(
        spacing: ComicSpace.close,
        children: [
          Expanded(
            child: ComicPanel(
              padding: const EdgeInsetsDirectional.only(end: ComicSpace.near),
              child: Row(
                spacing: ComicSpace.close,
                children: [
                  _IconAct(
                    icon: LucideIcons.x,
                    label: w.cancel,
                    act: onCancel,
                    bare: true,
                  ),
                  Expanded(child: ComicSoundBars.recording(level)),
                  Text(length, style: context.kit.text(context).small),
                ],
              ),
            ),
          ),
          _IconAct(
            icon: LucideIcons.arrowUp,
            label: w.send,
            act: onSend,
            main: true,
          ),
        ],
      ),
    );
  }
}

/// A talk over its field, with an inked rule between them. It runs over the
/// page's margins.
class _TalkFrame extends StatelessWidget {
  const _TalkFrame({required this.talk, required this.field});

  final Widget talk, field;

  @override
  Widget build(BuildContext context) {
    final inset = _Inset.of(context), margins = _Page.marginsOf(context);
    final over = -inset.left;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        PositionedDirectional(
          start: over,
          end: over,
          top: -inset.top,
          bottom: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: ClipRect(child: talk)),
              // A notice stands over the field, not on it.
              RawToasterKeepClear(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.comicTheme.colors.card,
                    border: Border(top: _ink(context)),
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      margins.left,
                      ComicSpace.near,
                      margins.right,
                      ComicSpace.near + MediaQuery.paddingOf(context).bottom,
                    ),
                    child: field,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
