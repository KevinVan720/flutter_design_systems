part of '../stint_terminal.dart';

/// A message as a line of a log: when, who and what, each in a column of its
/// own with a rule before the words. A narrow talk has who and when on a line
/// over them. What Maya writes in a chat is a command: it stands after the
/// prompt, on a shade.
class _LogEntry extends StatelessWidget {
  const _LogEntry(this.line);

  final MessageLine line;

  @override
  Widget build(BuildContext context) {
    final ink = context.termTheme, grid = context.termGrid;
    final crew = context.crew, w = context.words, m = line.message;
    final command = line.sides && m.who == 'maya';
    final head = !line.follows || line.startsDay;
    final clock = w.shortClock(minuteOfDay(m.at));
    final color = _inkOf(context, m.who);
    final Widget said = command
        ? ColoredBox(
            color: ink.surface,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: Text(
                    '> ',
                    style: ink.boldStyle.copyWith(color: ink.accent),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (m.voice case final length?) VoiceBars(length),
                      Text(w.text(m.text)),
                    ],
                  ),
                ),
              ],
            ),
          )
        : MessageBody(m);
    final entry = LayoutBuilder(
      builder: (context, box) {
        if (grid.colsIn(box.maxWidth) < 64) {
          return Padding(
            padding: EdgeInsets.only(top: head ? grid.lineHeight : 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (head && !command)
                  Row(
                    spacing: grid.cellWidth,
                    children: [
                      Flexible(
                        child: Text(
                          crew.shortName(m.who),
                          style: ink.boldStyle.copyWith(color: color),
                        ),
                      ),
                      Text(clock, style: ink.dimStyle),
                    ],
                  ),
                said,
              ],
            ),
          );
        }
        final names = _namesWidth(context);
        final gap = EdgeInsets.only(top: head ? grid.lineHeight : 0);
        return Stack(
          children: [
            // The rule runs from one message into the next.
            PositionedDirectional(
              start: grid.cols(6) + names + grid.cellWidth,
              top: 0,
              bottom: 0,
              width: grid.cellWidth,
              child: Center(
                child: SizedBox(
                  width: termStrokeWidth(ink, grid),
                  height: double.infinity,
                  child: ColoredBox(color: ink.rule),
                ),
              ),
            ),
            Padding(
              padding: gap,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: grid.cols(6),
                    child: head
                        ? Text(clock, style: ink.dimStyle, softWrap: false)
                        : null,
                  ),
                  SizedBox(
                    width: names,
                    child: head
                        ? Text(
                            crew.shortName(m.who),
                            textAlign: TextAlign.end,
                            softWrap: false,
                            style: ink.boldStyle.copyWith(color: color),
                          )
                        : null,
                  ),
                  SizedBox(width: grid.cols(3)),
                  Expanded(child: said),
                ],
              ),
            ),
          ],
        );
      },
    );
    if (!line.startsDay) return entry;
    final day = calendarDay(m.at), ago = studyToday.difference(day).inDays;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(top: grid.lineHeight),
          child: TermDivider(
            label: Text(
              ago == 0
                  ? w.today
                  : ago < 6
                  ? w.weekday(day)
                  : w.shortDate(day),
            ),
          ),
        ),
        entry,
      ],
    );
  }

  /// The column of names is as wide as the longest of them.
  static double _namesWidth(BuildContext context) {
    final grid = context.termGrid, crew = context.crew;
    return everybody
        .map((who) => grid.widthOf(crew.shortName(who)))
        .fold(0, math.max);
  }
}

/// What somebody wrote about a task: who and when over the words.
class _Comment extends StatelessWidget {
  const _Comment(
    this.text, {
    required this.own,
    required this.follows,
    this.sender,
    this.time,
    this.status,
  });

  final String text;
  final bool own, follows;
  final String? sender;
  final DateTime? time;
  final RawChatStatus? status;

  @override
  Widget build(BuildContext context) {
    final ink = context.termTheme, grid = context.termGrid, w = context.words;
    final name = own ? context.crew.c.personName('maya') : sender;
    final who = everybody.firstWhere(
      (id) => context.crew.c.personName(id) == name,
      orElse: () => 'maya',
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!follows)
          Row(
            spacing: grid.cellWidth,
            children: [
              if (name != null)
                Flexible(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ink.boldStyle.copyWith(color: _inkOf(context, who)),
                  ),
                ),
              if (time case final time?)
                Text(w.shortClock(minuteOfDay(time)), style: ink.dimStyle),
              if (status == RawChatStatus.sending) const TermSpinner(),
            ],
          ),
        Text(text),
      ],
    );
  }
}

/// The line a talk is written on: a prompt, and the key that sends, or that
/// listens while nothing is written.
class _Prompt extends StatelessWidget {
  const _Prompt({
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
    final words = controller.text.trim();
    if (words.isEmpty) return;
    controller.clear();
    onSend(words);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final empty = controller.text.trim().isEmpty;
        return TermTextField(
          controller: controller,
          focusNode: focusNode,
          prompt: const Text('>'),
          hintText: hint,
          textInputAction: TextInputAction.send,
          // Return on a phone's screen; it keeps the focus.
          onEditingComplete: _send,
          suffix: empty && onVoice != null
              ? _SignKey('●', label: w.speak, onPressed: onVoice)
              : _SignKey(
                  _sendSign,
                  label: w.send,
                  onPressed: empty ? null : _send,
                ),
        );
      },
    );
  }
}
