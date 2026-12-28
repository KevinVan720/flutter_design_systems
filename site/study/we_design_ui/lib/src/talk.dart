part of '../stint_we_design.dart';

/// The ink on a bubble's light green, by day and by night.
const _onGreen = Color(0xE6000000);

/// What somebody says, on white or, in Maya's own words, on light green. A
/// small corner points at who speaks.
class _Bubble extends StatelessWidget {
  const _Bubble({this.own = false, required this.child});

  final bool own;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors, ground = own ? c.lightGreen : c.raised;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        PositionedDirectional(
          top: 13,
          start: own ? null : -4,
          end: own ? -4 : null,
          child: Transform.rotate(
            angle: math.pi / 4,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: ground,
                borderRadius: BorderRadius.circular(1),
              ),
              child: const SizedBox.square(dimension: 10),
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: ground,
            borderRadius: BorderRadius.circular(context.look.corners.tag),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40, maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: child,
            ),
          ),
        ),
      ],
    );
  }
}

/// A line of the talk that isn't Maya's: the face, who it is and when, and the
/// words in their bubble.
class _Said extends StatelessWidget {
  const _Said(this.line);

  final MessageLine line;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, m = line.message;
    return Padding(
      padding: EdgeInsets.only(top: line.follows ? 8 : 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          SizedBox(width: 36, child: line.follows ? null : _Face(m.who)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!line.follows) ...[
                  Text(
                    [
                      crew.shortName(m.who),
                      crew.stamp(m.at),
                    ].join(context.words.dot),
                    style: context.type.caption,
                  ),
                  const SizedBox(height: 2),
                ],
                MessageBody(m, follows: line.follows),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A talk over the bar in which one writes.
class _TalkFrame extends StatelessWidget {
  const _TalkFrame({required this.talk, required this.field});

  final Widget talk, field;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(child: talk),
      _Foot(
        EdgeInsets.symmetric(horizontal: _Page.sideOf(context)),
        child: field,
      ),
    ],
  );
}

/// The white ground of what one writes or says.
class _ComposerFace extends StatelessWidget {
  const _ComposerFace({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.raised,
      borderRadius: BorderRadius.circular(context.look.corners.small),
    ),
    child: child,
  );
}

/// The green key that sends.
class _SendKey extends StatelessWidget {
  const _SendKey({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final WeIconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(4),
    child: WeIconButton.primary(
      icon: WeIcon(icon, size: 20),
      semanticLabel: label,
      onPressed: onPressed,
      style: WeStyle(
        minimumSize: const WidgetStatePropertyAll(Size.square(32)),
        borderRadius: WidgetStatePropertyAll(
          BorderRadius.circular(context.look.corners.tag),
        ),
      ),
    ),
  );
}

/// What one writes in: a white field that grows with the words, and at its end
/// the microphone, or the green key once there is something to send.
class _Composer extends StatefulWidget {
  const _Composer({
    required this.controller,
    this.focusNode,
    required this.hint,
    required this.onSend,
    this.onVoice,
    this.onStop,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hint;
  final ValueChanged<String> onSend;
  final VoidCallback? onVoice, onStop;

  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  void _send() {
    final words = widget.controller.text;
    if (words.trim().isEmpty) return;
    widget.controller.clear();
    widget.onSend(words);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors, w = context.words, style = context.type.body;
    final line =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
    return _ComposerFace(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: RawEnterToSend(
              controller: widget.controller,
              onSend: _send,
              child: Semantics(
                container: true,
                label: widget.hint,
                child: RawTextField(
                  controller: widget.controller,
                  focusNode: widget.focusNode,
                  minLines: 1,
                  maxLines: 6,
                  textInputAction: TextInputAction.newline,
                  textCapitalization: TextCapitalization.sentences,
                  style: style,
                  cursorColor: c.accent,
                  builder: (context, details) => Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: math.max(4, (40 - line) / 2),
                    ),
                    child: Stack(
                      children: [
                        if (details.isEmpty)
                          Positioned.fill(
                            child: ExcludeSemantics(
                              child: Text(
                                widget.hint,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: style.copyWith(color: c.inkFaint),
                              ),
                            ),
                          ),
                        details.editableText,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) {
              final empty = widget.controller.text.trim().isEmpty;
              if (empty && widget.onStop != null) {
                return _SendKey(
                  icon: WeIcons.stop,
                  label: w.stopTimer,
                  onPressed: widget.onStop,
                );
              }
              return empty && widget.onVoice != null
                  ? _Tool(
                      WeIcons.mike,
                      label: w.speak,
                      onPressed: widget.onVoice,
                    )
                  : _SendKey(
                      icon: WeIcons.arrowUp,
                      label: w.send,
                      onPressed: empty ? null : _send,
                    );
            },
          ),
        ],
      ),
    );
  }
}
