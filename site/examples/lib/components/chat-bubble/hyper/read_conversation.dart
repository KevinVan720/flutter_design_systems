import 'package:hyper_design_ui/hyper_design_ui.dart';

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
          HyperChatBubble(
            side: HyperChatSide.incoming,
            text: 'Are we still on for tonight?',
            position: HyperChatRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          HyperChatBubble(
            side: HyperChatSide.incoming,
            text: 'I booked the table for six.',
            position: HyperChatRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          HyperChatBubble(
            side: HyperChatSide.outgoing,
            text: 'Yes, see you at six',
            position: HyperChatRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: HyperChatStatus.read,
          ),
          HyperChatBubble(
            side: HyperChatSide.outgoing,
            text: "I'll bring the tickets",
            position: HyperChatRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent ? HyperChatStatus.sent : HyperChatStatus.failed,
            onRetry: () => setState(() => sent = true),
          ),
        ],
      ),
    ),
  );
}
