import 'package:northern_lights_ui/northern_lights_ui.dart';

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
          AuroraChatBubble(
            side: AuroraChatSide.incoming,
            text: 'Are we still on for tonight?',
            position: AuroraChatRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          AuroraChatBubble(
            side: AuroraChatSide.incoming,
            text: 'I booked the table for six.',
            position: AuroraChatRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          AuroraChatBubble(
            side: AuroraChatSide.outgoing,
            text: 'Yes, see you at six',
            position: AuroraChatRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: AuroraChatStatus.read,
          ),
          AuroraChatBubble(
            side: AuroraChatSide.outgoing,
            text: "I'll bring the tickets",
            position: AuroraChatRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent ? AuroraChatStatus.sent : AuroraChatStatus.failed,
            onRetry: () => setState(() => sent = true),
          ),
        ],
      ),
    ),
  );
}
