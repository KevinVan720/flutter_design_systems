import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntChatBubble(
            side: AntChatSide.incoming,
            text: 'Are we still on for tonight?',
            position: AntChatRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          AntChatBubble(
            side: AntChatSide.incoming,
            text: 'I booked the table for six.',
            position: AntChatRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          AntChatBubble(
            side: AntChatSide.outgoing,
            text: 'Yes, see you at six',
            position: AntChatRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: AntChatStatus.read,
          ),
          AntChatBubble(
            side: AntChatSide.outgoing,
            text: "I'll bring the tickets",
            position: AntChatRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent ? AntChatStatus.sent : AntChatStatus.failed,
            onRetry: () => setState(() => sent = true),
          ),
        ],
      ),
    ),
  );
}
