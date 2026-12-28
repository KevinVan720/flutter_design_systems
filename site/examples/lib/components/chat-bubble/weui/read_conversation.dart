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
          WeBubble(
            side: WeBubbleSide.incoming,
            text: 'Are we still on for tonight?',
            position: WeBubbleRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          WeBubble(
            side: WeBubbleSide.incoming,
            text: 'I booked the table for six.',
            position: WeBubbleRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          WeBubble(
            side: WeBubbleSide.outgoing,
            text: 'Yes, see you at six',
            position: WeBubbleRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: WeBubbleStatus.read,
          ),
          WeBubble(
            side: WeBubbleSide.outgoing,
            text: "I'll bring the tickets",
            position: WeBubbleRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent ? WeBubbleStatus.sent : WeBubbleStatus.failed,
            onRetry: () => setState(() => sent = true),
          ),
        ],
      ),
    ),
  );
}
