part of '../stint_carbon.dart';

/// The deck's prompt: a sign before the words and one button at its end, the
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
      final w = context.words;
      final empty = value.text.trim().isEmpty,
          speaks = empty && onVoice != null;
      final field = CarbonTextField(
        controller: controller,
        focusNode: focusNode,
        hintText: hint,
        semanticLabel: hint,
        minLines: 1,
        maxLines: 6,
        trailing: CarbonIconButton(
          icon: Icon(speaks ? CarbonIcons.microphone : CarbonIcons.send),
          semanticLabel: speaks ? w.speak : w.send,
          onPressed: speaks
              ? onVoice
              : empty
              ? null
              : _send,
          style: empty
              ? null
              : CarbonStyle(
                  iconColor: WidgetStatePropertyAll(context.colors.interactive),
                ),
        ),
      );
      return RawEnterToSend(
        controller: controller,
        onSend: _send,
        child: triggers.isEmpty
            ? field
            : CarbonMentions(triggers: triggers, child: field),
      );
    },
  );
}
