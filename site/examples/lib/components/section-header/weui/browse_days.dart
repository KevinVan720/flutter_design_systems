import 'package:we_design_ui/we_design_ui.dart';

class BrowseDays extends StatefulWidget {
  const BrowseDays({super.key});

  @override
  State<BrowseDays> createState() => _BrowseDaysState();
}

class _BrowseDaysState extends State<BrowseDays> {
  bool tomorrow = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WeSectionHeader(title: Text(tomorrow ? 'Tomorrow' : 'Today')),
          const SizedBox(height: 8),
          WeListGroup(
            children: [
              WeListTile(
                title: Text(tomorrow ? 'Walk' : 'Workshop'),
                trailing: Text(tomorrow ? '10 am' : '2 pm'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Center(
            child: WeButton(
              onPressed: () => setState(() => tomorrow = !tomorrow),
              child: Text(tomorrow ? 'Show today' : 'Show tomorrow'),
            ),
          ),
        ],
      ),
    ),
  );
}
