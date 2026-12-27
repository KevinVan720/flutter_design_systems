import 'package:spectrum_ui/spectrum_ui.dart';

class ChooseChannel extends StatefulWidget {
  const ChooseChannel({super.key});

  @override
  State<ChooseChannel> createState() => _ChooseChannelState();
}

class _ChooseChannelState extends State<ChooseChannel> {
  String channel = 'Email';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SpectrumSectionHeader(title: Text('Delivery')),
          SpectrumList(
            semanticLabel: 'Delivery',
            children: [
              SpectrumListTile(
                title: const Text('Email'),
                isSelected: channel == 'Email',
                onPressed: () => setState(() => channel = 'Email'),
              ),
              SpectrumListTile(
                title: const Text('Post'),
                isSelected: channel == 'Post',
                onPressed: () => setState(() => channel = 'Post'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('Deliver by $channel'),
        ],
      ),
    ),
  );
}
