part of '../stint_retro_desktop.dart';

/// The views of a page or of its list, as keys joined in one frame, the open one
/// held in. In the hand they are as wide as the screen.
class _Views extends StatelessWidget {
  const _Views({
    super.key,
    required this.label,
    required this.names,
    this.spoken,
    this.counts,
    required this.open,
    required this.onChanged,
    this.choice = false,
    this.wide = false,
  });

  final String label;
  final List<String> names;
  final List<String>? spoken;
  final List<String>? counts;
  final int open;
  final ValueChanged<int> onChanged;

  /// Whether they are a choice in a form, rather than the views of a page.
  final bool choice, wide;

  @override
  Widget build(BuildContext context) {
    final style = context.desk.textTheme.chrome;
    double widest(List<String> names) => [
      for (final name in names)
        widthOfAll(context, [TextSpan(text: name)], style),
    ].reduce(math.max);
    return LayoutBuilder(
      builder: (context, box) {
        final counted = [
          for (final (i, name) in names.indexed)
            [name, ?counts?[i]].join('\u{a0}'),
        ];
        final across =
            box.hasBoundedWidth &&
            (wide || context.isPhone || (choice && _InWindow.of(context)));
        final fits = (widest(counted) + 24) * names.length <= box.maxWidth;
        final shown = fits ? counted : names;
        final own = (widest(shown) + 30).ceilToDouble();
        final keys = RetroDesktopSegmentedButton<int>(
          // Four long names share a phone's width a size smaller.
          style:
              across && widest(shown) + 26 > (box.maxWidth - 5) / names.length
              ? RetroDesktopStyle(
                  textStyle: WidgetStatePropertyAll(
                    style.copyWith(fontSize: 17),
                  ),
                )
              : null,
          label: Text(label),
          showLabel: false,
          rowSegmentWidth: across ? box.maxWidth / names.length : own,
          value: open < 0 ? null : open,
          onChanged: onChanged,
          segments: [
            for (final (i, name) in shown.indexed)
              RetroDesktopButtonSegment(i, name, name: spoken?[i] ?? names[i]),
          ],
        );
        // In a bounded room a desk's keys are as wide as their words: these are
        // as wide as the fields round them.
        return across &&
                context.desk.desk &&
                widest(shown) + 30 <= box.maxWidth / names.length
            ? UnconstrainedBox(constrainedAxis: Axis.vertical, child: keys)
            : keys;
      },
    );
  }
}

/// A question, as the machine asks one: an alert with who asks in the place of
/// its sign.
class _Alert extends StatelessWidget {
  const _Alert({
    required this.who,
    required this.says,
    required this.facts,
    required this.act,
    required this.child,
  });

  final String who, says;
  final List<String> facts;

  /// The way to the talk it came from.
  final Widget act;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.desk, c = t.colors;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.platinumLight,
        border: Border.all(color: c.outline),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(color: c.outline, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Row(
              spacing: 14,
              children: [
                _Face(who, size: 44),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(says, style: t.textTheme.sub),
                      Facts(facts),
                    ],
                  ),
                ),
                Align(alignment: Alignment.topCenter, child: act),
              ],
            ),
            child,
          ],
        ),
      ),
    );
  }
}

/// A talk on paper in a sunken box, its field on the machine under it.
class _TalkFrame extends StatelessWidget {
  const _TalkFrame({
    required this.talk,
    required this.field,
    this.paper = true,
  });

  final Widget talk, field;
  final bool paper;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        // On a desk the window's scroll bar stands beside the box ([_Followed]).
        child: paper && _BarRoom.of(context) == 0
            ? RetroDesktopWell(padding: EdgeInsets.zero, child: talk)
            : talk,
      ),
      // A notice stands over the field, not on it.
      RawToasterKeepClear(
        child: SafeArea(
          top: false,
          left: false,
          right: false,
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              top: 10,
              end: _BarRoom.of(context),
            ),
            // What Maya could ask goes on past a small window's edge: the mouse
            // pulls it along too.
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context)
                  .copyWith(dragDevices: PointerDeviceKind.values.toSet()),
              child: field,
            ),
          ),
        ),
      ),
    ],
  );
}

/// A talk that follows its end. In a window on the desk it has the window's scroll
/// bar, as a page has.
class _Followed extends StatelessWidget {
  const _Followed({
    required this.controller,
    required this.newCount,
    required this.onFollowing,
    required this.child,
  });

  final ScrollController controller;
  final int newCount;
  final ValueChanged<bool> onFollowing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final end = _BarRoom.of(context);
    final talk = RetroDesktopFollowEnd(
      controller: controller,
      newCount: newCount,
      onFollowingChanged: onFollowing,
      child: child,
    );
    return end == 0
        ? talk
        : _Barred(
            controller: controller,
            child: Padding(
              padding: EdgeInsetsDirectional.only(end: end),
              child: RetroDesktopWell(padding: EdgeInsets.zero, child: talk),
            ),
          );
  }
}

/// The field of a talk and the one key after it: to speak while it is empty, to
/// send once there are words.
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
      final field = ScrollConfiguration(
        // In the field the mouse chooses words.
        behavior: ScrollConfiguration.of(context).copyWith(
          dragDevices: PointerDeviceKind.values
              .where((kind) => kind != PointerDeviceKind.mouse)
              .toSet(),
        ),
        child: RetroDesktopTextField(
          controller: text,
          focusNode: focusNode,
          hintText: hint,
        ),
      );
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 8,
        children: [
          Expanded(
            child: triggers.isEmpty
                ? field
                : RetroDesktopMentions(triggers: triggers, child: field),
          ),
          _IconAct(
            icon: speaks ? LucideIcons.mic : LucideIcons.arrowUp,
            label: speaks ? w.speak : w.send,
            act: speaks ? onVoice : send,
          ),
        ],
      );
    },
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
    return Row(
      spacing: 8,
      children: [
        _IconAct(icon: LucideIcons.x, label: w.cancel, act: onCancel),
        Expanded(
          child: RetroDesktopWell(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              spacing: 10,
              children: [
                Expanded(child: RetroDesktopSoundBars.recording(level)),
                Text(length, style: context.kit.text(context).small),
              ],
            ),
          ),
        ),
        _IconAct(icon: LucideIcons.arrowUp, label: w.send, act: onSend),
      ],
    );
  }
}
