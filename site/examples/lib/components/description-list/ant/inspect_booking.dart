import 'package:ant_design_ui/ant_design_ui.dart';

class InspectBooking extends StatefulWidget {
  const InspectBooking({super.key});

  @override
  State<InspectBooking> createState() => _InspectBookingState();
}

class _InspectBookingState extends State<InspectBooking> {
  bool second = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AntDescriptions(
            items: [
              AntDescription(
                label: const Text('Room'),
                child: Text(second ? 'Loft' : 'Hall'),
              ),
              AntDescription(
                label: const Text('Day'),
                child: Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AntButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}
