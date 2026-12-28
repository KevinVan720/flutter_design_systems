import 'package:we_design_ui/we_design_ui.dart';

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
          WeCard(
            child: WeDescriptionList(
              items: [
                WeDescription(
                  term: const Text('Room'),
                  details: Text(second ? 'Loft' : 'Hall'),
                ),
                WeDescription(
                  term: const Text('Day'),
                  details: Text(second ? 'Friday' : 'Monday'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          WeButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}
