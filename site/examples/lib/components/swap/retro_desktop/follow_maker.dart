import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class FollowMaker extends StatefulWidget {
  const FollowMaker({super.key});
  @override
  State<FollowMaker> createState() => _FollowMakerState();
}

class _FollowMakerState extends State<FollowMaker> {
  bool following = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          RetroDesktopSwap(
            value: following,
            builder: (context, following) => Text(
              following ? 'You follow Ada Moreau' : 'Ada Moreau, ceramics',
            ),
          ),
          RetroDesktopButton(
            Text(following ? 'Stop following' : 'Follow'),
            onPressed: () => setState(() => following = !following),
          ),
        ],
      ),
    ),
  );
}
