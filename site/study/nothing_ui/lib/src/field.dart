part of '../stint_nothing.dart';

/// The field one writes in: a pill with the microphone at its start and the way
/// to send at its end. Return sends, with Shift it starts a line.
class _Field extends StatefulWidget {
  const _Field({
    required this.controller,
    required this.hint,
    required this.triggers,
    required this.onSend,
    this.focusNode,
    this.onVoice,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hint;
  final List<RawMentionTrigger> triggers;
  final ValueChanged<String> onSend;
  final VoidCallback? onVoice;

  @override
  State<_Field> createState() => _FieldState();
}

class _FieldState extends State<_Field> {
  bool _focused = false;

  /// The height of a line of words.
  double get _line {
    final words = context.look.textTheme.body;
    return MediaQuery.textScalerOf(context).scale(words.fontSize!) *
        words.height!;
  }

  /// The room over and under the words: with one line the field is as high as the
  /// buttons beside it.
  double get _room => math.max(8, (40 - _line) / 2);

  void _send() {
    final text = widget.controller.text.trim();
    if (text.isEmpty) return;
    // Whom the words name is read before they go.
    widget.onSend(text);
    widget.controller.clear();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: widget.controller,
    builder: (context, value, _) {
      final c = context.colors, w = context.words;
      final field = NothingTextField(
        controller: widget.controller,
        focusNode: widget.focusNode,
        hintText: widget.hint,
        semanticLabel: widget.hint,
        minLines: 1,
        maxLines: 6,
        style: NothingStyle(
          backgroundColor: const WidgetStatePropertyAll(Color(0x00000000)),
          sideColor: const WidgetStatePropertyAll(Color(0x00000000)),
          side: const WidgetStatePropertyAll(BorderSide.none),
          minimumSize: const WidgetStatePropertyAll(Size(0, 40)),
          padding: WidgetStatePropertyAll(
            EdgeInsets.symmetric(vertical: _room),
          ),
        ),
      );
      return NothingSurface(
        face: NothingFace(
          fill: c.card,
          line: _focused ? c.ink : c.line,
          radius: math.min(28, context.look.corners.control),
        ),
        child: Padding(
          padding: const EdgeInsets.all(7),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 4,
            children: [
              if (widget.onVoice case final speak?)
                _atLine(
                  _Tool(
                    NothingIcons.microphone,
                    label: w.speak,
                    onPressed: speak,
                    plain: true,
                  ),
                )
              else
                const SizedBox(width: 8),
              Expanded(
                child: Focus(
                  canRequestFocus: false,
                  skipTraversal: true,
                  onFocusChange: (focused) =>
                      setState(() => _focused = focused),
                  child: RawEnterToSend(
                    controller: widget.controller,
                    onSend: _send,
                    child: widget.triggers.isEmpty
                        ? field
                        : NothingMentions(
                            triggers: widget.triggers,
                            child: field,
                          ),
                  ),
                ),
              ),
              _atLine(
                NothingIconButton.primary(
                  icon: const NothingIcon(NothingIcons.arrowUp),
                  semanticLabel: w.send,
                  onPressed: value.text.trim().isEmpty ? null : _send,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  /// [button] on the middle of the field's last line.
  Widget _atLine(Widget button) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: _line + 2 * _room),
    child: Center(widthFactor: 1, heightFactor: 1, child: button),
  );
}
