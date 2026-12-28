import 'package:we_design_ui/we_design_ui.dart';

class ChooseAlerts extends StatefulWidget {
  const ChooseAlerts({super.key});

  @override
  State<ChooseAlerts> createState() => _ChooseAlertsState();
}

class _ChooseAlertsState extends State<ChooseAlerts> {
  static const options = ['Orders', 'Messages', 'Offers'];
  Set<String> alerts = {'Orders'};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WeCheckboxGroup<String>(
            legendText: 'Send me alerts about',
            helperText: 'Choose at least one.',
            errorText: alerts.isEmpty ? 'Choose at least one alert.' : null,
            options: options,
            selectAllLabel: 'All alerts',
            labelOf: (option) => option,
            value: alerts,
            onChanged: (next) => setState(() => alerts = next),
          ),
          const SizedBox(height: 12),
          Text(
            alerts.isEmpty
                ? 'No alerts chosen'
                : 'Alerts: ${options.where(alerts.contains).join(', ')}',
          ),
        ],
      ),
    ),
  );
}
