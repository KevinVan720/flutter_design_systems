part of '../stint_one_design.dart';

/// The field one writes in: a floating pill with one button at its end, the
/// microphone until there is something to send. Return sends, with Shift it
/// starts a line.
class _Field extends StatelessWidget {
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

  void _send() {
    final text = controller.text.trim();
    if (text.isEmpty) return;
    // Whom the words name is read before they go.
    onSend(text);
    controller.clear();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: controller,
    builder: (context, value, _) {
      final c = context.colors, w = context.words;
      final empty = value.text.trim().isEmpty,
          speaks = empty && onVoice != null;
      final field = OneTextField(
        controller: controller,
        focusNode: focusNode,
        hintText: hint,
        semanticLabel: hint,
        isFloating: true,
        minLines: 1,
        maxLines: 6,
        trailing: OneFieldButton(
          icon: OneIcon(speaks ? OneIcons.microphone : OneIcons.arrowUp),
          semanticLabel: speaks ? w.speak : w.send,
          onPressed: speaks
              ? onVoice
              : empty
              ? null
              : _send,
          style: empty
              ? null
              : OneStyle(iconColor: WidgetStatePropertyAll(c.accent)),
        ),
      );
      return RawEnterToSend(
        controller: controller,
        onSend: _send,
        child: triggers.isEmpty
            ? field
            : OneMentions(triggers: triggers, child: field),
      );
    },
  );
}
