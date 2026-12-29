part of '../stint_sketch.dart';

/// A question an agent has pencilled in: who asks, what, and under it what it is
/// about and the answers. It is gone over, or rubbed out.
class _Question extends StatelessWidget {
  const _Question({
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
    final t = context.sketchTheme.textTheme, phone = context.isPhone;
    return _Sheet(
      pencilled: true,
      seed: says.length + 0x40,
      padding: EdgeInsets.all(phone ? SketchSpacing.regular : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Face(who, size: _faceSize),
              const SizedBox(width: SketchSpacing.medium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(says, style: phone ? t.title : t.headline),
                    Facts(facts),
                  ],
                ),
              ),
              _ToEdge(child: act),
            ],
          ),
          const SizedBox(height: SketchSpacing.medium),
          child,
        ],
      ),
    );
  }

  static const _faceSize = 44.0;
}

/// What somebody says: Maya in her pen, an agent in pencil, and the others
/// straight on the page.
class _Says extends StatelessWidget {
  const _Says(this.who, {required this.child});

  final String who;
  final Widget child;

  static const _room = EdgeInsets.symmetric(horizontal: 14, vertical: 10);

  @override
  Widget build(BuildContext context) {
    final t = context.sketchTheme, c = t.colors;
    if (who == 'maya') {
      return Padding(
        padding: const EdgeInsets.only(top: SketchSpacing.tight),
        child: SketchFrame(
          seed: 0x3a9a,
          decoration: SketchDecoration(
            fill: SketchColors.mix(c.accent, .12, c.surface),
            edge: c.accent,
            stroke: t.stroke,
            wobbleScale: 1.1,
            radii: _sheetCornersOf(context),
          ),
          child: Padding(padding: _room, child: child),
        ),
      );
    }
    if (agentOf(who) == null) return child;
    return Padding(
      padding: const EdgeInsets.only(top: SketchSpacing.tight),
      child: _Sheet(pencilled: true, padding: _room, child: child),
    );
  }
}

/// A talk on the page, its field at the page's foot under a line.
class _TalkFrame extends StatelessWidget {
  const _TalkFrame({required this.talk, required this.field});

  final Widget talk, field;

  @override
  Widget build(BuildContext context) {
    final inset = _Sides.of(context);
    return LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: talk),
          // A notice stands over the field, not on it.
          RawToasterKeepClear(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SketchDivider(seed: 0x7a1),
                SafeArea(
                  top: false,
                  left: false,
                  right: false,
                  child: Padding(
                    padding: inset.copyWith(
                      top: SketchSpacing.medium,
                      bottom: SketchSpacing.medium,
                    ),
                    child: ConstrainedBox(
                      // Large type leaves the talk its room.
                      constraints: BoxConstraints(
                        maxHeight: box.maxHeight * .6,
                      ),
                      child: SingleChildScrollView(
                        reverse: true,
                        primary: false,
                        clipBehavior: Clip.none,
                        child: field,
                      ),
                    ),
                  ),
                ),
              ],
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
      final field = SketchTextField(
        controller: text,
        focusNode: focusNode,
        hintText: hint,
        semanticLabel: hint,
        minLines: 1,
        maxLines: 6,
      );
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: SketchSpacing.small,
        children: [
          Expanded(
            // A line drawn by hand runs a little past its corners.
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 1),
              child: triggers.isEmpty
                  ? field
                  : SketchMentions(triggers: triggers, child: field),
            ),
          ),
          _FieldKey(
            icon: speaks ? LucideIcons.mic : LucideIcons.arrowUp,
            label: speaks ? w.speak : w.send,
            act: speaks ? onVoice : send,
            main: !speaks,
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
    final t = context.sketchTheme, c = t.colors, w = context.words;
    return Row(
      spacing: SketchSpacing.small,
      children: [
        Expanded(
          child: SketchFrame(
            seed: 0x51ea,
            decoration: SketchDecoration(
              fill: c.surface,
              edge: c.accent,
              stroke: t.stroke,
              radii: _cornersOf(context),
            ),
            child: ConstrainedBox(
              // As high as the field it stands for.
              constraints: BoxConstraints(
                minHeight: _FieldKey.heightOf(context),
              ),
              child: Row(
                children: [
                  _IconAct(icon: LucideIcons.x, label: w.cancel, act: onCancel),
                  Expanded(child: SketchSoundBars.recording(level)),
                  const SizedBox(width: SketchSpacing.medium),
                  Text(length, style: context.kit.text(context).small),
                  const SizedBox(width: SketchSpacing.medium),
                ],
              ),
            ),
          ),
        ),
        _FieldKey(
          icon: LucideIcons.arrowUp,
          label: w.send,
          act: onSend,
          main: true,
        ),
      ],
    );
  }
}
