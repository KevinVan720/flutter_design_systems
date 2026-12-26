import 'package:northern_lights_ui/northern_lights_ui.dart';

class TrackParcel extends StatefulWidget {
  const TrackParcel({super.key});

  @override
  State<TrackParcel> createState() => _TrackParcelState();
}

class _TrackParcelState extends State<TrackParcel> {
  bool delivered = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AuroraTimeline(
            entries: [
              const AuroraTimelineEntry(
                title: Text('Packed'),
                time: Text('10 am'),
              ),
              if (delivered)
                const AuroraTimelineEntry(
                  title: Text('Delivered'),
                  time: Text('2 pm'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          AuroraButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
