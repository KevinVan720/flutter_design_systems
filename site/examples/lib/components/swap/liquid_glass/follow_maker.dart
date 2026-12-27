import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class FollowMaker extends StatefulWidget {
  const FollowMaker({super.key});

  @override
  State<FollowMaker> createState() => _FollowMakerState();
}

class _FollowMakerState extends State<FollowMaker> {
  bool following = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Text('Ada Moreau, ceramics'),
      const SizedBox(height: 12),
      GlassButton(
        onPressed: () => setState(() => following = !following),
        child: GlassSwap(
          value: following,
          builder: (context, following) =>
              Text(following ? 'Following' : 'Follow'),
        ),
      ),
    ],
  );
}
