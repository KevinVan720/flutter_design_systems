import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class SplitStorage extends StatelessWidget {
  const SplitStorage({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 16,
          children: [
            Text('Storage'),
            Opacity(opacity: 0.6, child: Text('169 of 256 GB used')),
          ],
        ),
        // Room for the bubble that names a part and its size: two lines of 16
        // and 14, its edges and its tail.
        SizedBox(height: 30 + MediaQuery.textScalerOf(context).scale(30)),
        GlassMeter.parts(
          parts: const [
            RawMeterPart('Photos', 84),
            RawMeterPart('Videos', 62),
            RawMeterPart('Documents', 23),
          ],
          semanticLabel: 'Storage',
          total: 256,
          freeLabel: 'Free',
          formatValue: (size) => '${size.round()} GB',
        ),
      ],
    ),
  );
}
