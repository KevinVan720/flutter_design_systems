part of '../stint_pixel_art.dart';

/// A question as a game asks one: who asks looks out of a frame, and what they
/// say stands beside them, the answers under it.
class _Dialogue extends StatelessWidget {
  const _Dialogue({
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
    final t = context.px, c = t.colors, grid = context.grid;
    final phone = context.isPhone;
    final said = _set(says, t.textTheme.title), known = Facts(facts);
    return _Reach(
      child: PixelPaint(
        painter: (canvas) =>
            canvas.window(colors: c, effects: t.relief, double: true),
        child: Padding(
          // Inside both its lines, and over its drop.
          padding: EdgeInsets.fromLTRB(
            grid.art(8),
            grid.art(8),
            grid.art(8),
            grid.art(8 + t.relief.drop),
          ),
          child: _On.bare(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: phone
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: [
                    _Portrait(who),
                    const PixelGapX(7),
                    // On a short line the words stand under both.
                    Expanded(
                      child: !phone
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const PixelGapY(1),
                                said,
                                const PixelGapY(2),
                                known,
                              ],
                            )
                          : context.isShort
                          ? const SizedBox()
                          : said,
                    ),
                    const PixelGapX(4),
                    act,
                  ],
                ),
                if (phone) ...[
                  const PixelGapY(4),
                  if (context.isShort) ...[said, const PixelGapY(2)],
                  known,
                ],
                const PixelGapY(7),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Who speaks, looking out of a frame.
class _Portrait extends StatelessWidget {
  const _Portrait(this.who);

  final String who;

  @override
  Widget build(BuildContext context) {
    final t = context.px, c = t.colors, grid = context.grid;
    return PixelPaint(
      size: (30, 30),
      painter: (canvas) {
        canvas
          ..well(colors: c, effects: t.relief, fill: c.selection)
          ..dither(3, 18, 24, 9, c.key.shade, 6);
      },
      child: Center(child: _Face(who, size: grid.art(24))),
    );
  }
}

/// What an agent says, in a box of its own that points at them.
class _Speech extends StatelessWidget {
  const _Speech({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.px, c = t.colors, grid = context.grid;
    return PixelPaint(
      painter: (canvas) {
        canvas.window(
          colors: c,
          effects: t.relief,
          corner: PixelCorners.medium,
          raised: false,
          lightDepth: 0,
        );
        // Its point stands out of the edge it shares with the cards under it.
        for (var i = 0; i < 4; i++) {
          canvas
            ..startRect(i - 3, 6 + i, 4 - i, 1, c.surface.face)
            ..startRect(i - 3, 6 + i, 1, 1, c.surface.edge);
        }
        canvas.startRect(-3, 5, 4, 1, c.surface.edge);
      },
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: grid.art(7),
          vertical: grid.art(5),
        ),
        child: child,
      ),
    );
  }
}

/// A talk on the ground, its field in a bar at the foot.
class _TalkFrame extends StatelessWidget {
  const _TalkFrame({required this.talk, required this.field});

  final Widget talk, field;

  @override
  Widget build(BuildContext context) {
    final c = context.px.colors, grid = context.grid;
    final inset = _Page.marginsOf(context);
    return LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: talk),
          // A notice stands over the field, not on it.
          RawToasterKeepClear(
            child: PixelPaint(
              painter: (canvas) => canvas
                ..rect(0, 0, canvas.width, canvas.height, c.surface.face)
                ..rect(0, 0, canvas.width, 1, c.edge),
              child: SafeArea(
                top: false,
                left: false,
                right: false,
                child: Padding(
                  padding: inset.copyWith(
                    top: grid.art(6),
                    bottom: grid.art(6),
                  ),
                  child: ConstrainedBox(
                    // Large type leaves the talk its room.
                    constraints: BoxConstraints(maxHeight: box.maxHeight * .6),
                    child: SingleChildScrollView(
                      reverse: true,
                      primary: false,
                      child: field,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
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
      final field = PixelTextField(
        controller: text,
        focusNode: focusNode,
        hintText: hint,
        semanticLabel: hint,
      );
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: triggers.isEmpty
                ? field
                : PixelMentions(triggers: triggers, child: field),
          ),
          const PixelGapX(5),
          _IconAct(
            icon: speaks ? _Glyphs.mic : _Glyphs.up,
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
      children: [
        _IconAct(icon: PixelIcons.close, label: w.cancel, act: onCancel),
        const PixelGapX(5),
        Expanded(
          // As high as the field it stands for.
          child: _Well(
            child: SizedBox(
              height: context.grid.art(16),
              child: Row(
                children: [
                  const PixelGapX(3),
                  Expanded(child: PixelSoundBars.recording(level)),
                  const PixelGapX(5),
                  KitText(length, style: context.kit.text(context).small),
                  const PixelGapX(3),
                ],
              ),
            ),
          ),
        ),
        const PixelGapX(5),
        _IconAct(icon: _Glyphs.up, label: w.send, act: onSend),
      ],
    );
  }
}
