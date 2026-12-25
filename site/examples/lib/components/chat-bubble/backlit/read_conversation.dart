import 'package:backlit_ui/backlit_ui.dart';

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
          BacklitChatBubble(
            side: BacklitChatSide.incoming,
            text: 'Are we still on for tonight?',
            position: BacklitChatRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          BacklitChatBubble(
            side: BacklitChatSide.incoming,
            text: 'I booked the table for six.',
            position: BacklitChatRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          BacklitChatBubble(
            side: BacklitChatSide.outgoing,
            text: 'Yes, see you at six',
            position: BacklitChatRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: BacklitChatStatus.read,
          ),
          BacklitChatBubble(
            side: BacklitChatSide.outgoing,
            text: "I'll bring the tickets",
            position: BacklitChatRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent ? BacklitChatStatus.sent : BacklitChatStatus.failed,
            onRetry: () => setState(() => sent = true),
          ),
        ],
      ),
    ),
  );
}
