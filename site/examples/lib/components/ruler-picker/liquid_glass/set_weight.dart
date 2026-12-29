import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class SetWeight extends StatefulWidget {
  const SetWeight({super.key});

  @override
  State<SetWeight> createState() => _SetWeightState();
}

class _SetWeightState extends State<SetWeight> {
  double kg = 68;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('${kg.round()} kg'),
        const SizedBox(height: 12),
        GlassRulerPicker(
          semanticLabel: 'Weight',
          semanticFormatterCallback: (kg) => '${kg.round()} kg',
          min: 30,
          max: 200,
          interval: 1,
          value: kg,
          onChanged: (next) => setState(() => kg = next),
        ),
      ],
    ),
  );
}
