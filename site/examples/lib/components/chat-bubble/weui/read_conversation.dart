import 'package:we_design_ui/we_design_ui.dart';

class ReadConversation extends StatefulWidget {
  const ReadConversation({super.key});

  @override
  State<ReadConversation> createState() => _ReadConversationState();
}

class _ReadConversationState extends State<ReadConversation> {
  // Whether the message that was not sent went on a second try.
  var sent = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          WeChatBubble(
            side: WeChatSide.incoming,
            text: 'Are we still on for tonight?',
            position: WeChatRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          WeChatBubble(
            side: WeChatSide.incoming,
            text: 'I booked the table for six.',
            position: WeChatRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          WeChatBubble(
            side: WeChatSide.outgoing,
            text: 'Yes, see you at six',
            position: WeChatRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: WeChatStatus.read,
          ),
          WeChatBubble(
            side: WeChatSide.outgoing,
            text: "I'll bring the tickets",
            position: WeChatRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent ? WeChatStatus.sent : WeChatStatus.failed,
            onRetry: () => setState(() => sent = true),
          ),
        ],
      ),
    ),
  );
}
