import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class SplitStorage extends StatelessWidget {
  const SplitStorage({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Padding(
      // Room for the bubble that names a part and its size.
      padding: const EdgeInsets.only(top: 16),
      child: GlassMeter.parts(
        parts: const [
          RawMeterPart('Photos', 84),
          RawMeterPart('Videos', 62),
          RawMeterPart('Documents', 23),
        ],
        semanticLabel: 'Storage',
        total: 256,
        freeLabel: 'Free',
        formatValue: (size) => '${size.round()} GB',
        label: const Text('Storage'),
        valueLabel: const Text('169 of 256 GB used'),
      ),
    ),
  );
}
