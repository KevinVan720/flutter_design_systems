import 'package:one_design_ui/one_design_ui.dart';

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
          OneChatBubble(
            side: OneChatSide.incoming,
            text: 'Are we still on for tonight?',
            position: OneChatRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          OneChatBubble(
            side: OneChatSide.incoming,
            text: 'I booked the table for six.',
            position: OneChatRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          OneChatBubble(
            side: OneChatSide.outgoing,
            text: 'Yes, see you at six',
            position: OneChatRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: OneChatStatus.read,
          ),
          OneChatBubble(
            side: OneChatSide.outgoing,
            text: "I'll bring the tickets",
            position: OneChatRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent ? OneChatStatus.sent : OneChatStatus.failed,
            onRetry: () => setState(() => sent = true),
          ),
        ],
      ),
    ),
  );
}
