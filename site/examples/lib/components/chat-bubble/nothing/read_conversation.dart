import 'package:nothing_ui/nothing_ui.dart';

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
          NothingChatBubble(
            side: NothingChatSide.incoming,
            text: 'Are we still on for tonight?',
            position: NothingChatRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          NothingChatBubble(
            side: NothingChatSide.incoming,
            text: 'I booked the table for six.',
            position: NothingChatRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          NothingChatBubble(
            side: NothingChatSide.outgoing,
            text: 'Yes, see you at six',
            position: NothingChatRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: NothingChatStatus.read,
          ),
          NothingChatBubble(
            side: NothingChatSide.outgoing,
            text: "I'll bring the tickets",
            position: NothingChatRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent ? NothingChatStatus.sent : NothingChatStatus.failed,
            onRetry: () => setState(() => sent = true),
          ),
        ],
      ),
    ),
  );
}
