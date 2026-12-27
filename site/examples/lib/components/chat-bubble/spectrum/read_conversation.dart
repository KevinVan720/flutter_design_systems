import 'package:spectrum_ui/spectrum_ui.dart';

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
          SpectrumChatBubble(
            side: SpectrumChatSide.incoming,
            text: 'Are we still on for tonight?',
            position: SpectrumChatRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          SpectrumChatBubble(
            side: SpectrumChatSide.incoming,
            text: 'I booked the table for six.',
            position: SpectrumChatRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          SpectrumChatBubble(
            side: SpectrumChatSide.outgoing,
            text: 'Yes, see you at six',
            position: SpectrumChatRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: SpectrumChatStatus.read,
          ),
          SpectrumChatBubble(
            side: SpectrumChatSide.outgoing,
            text: "I'll bring the tickets",
            position: SpectrumChatRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent ? SpectrumChatStatus.sent : SpectrumChatStatus.failed,
            onRetry: () => setState(() => sent = true),
          ),
        ],
      ),
    ),
  );
}
