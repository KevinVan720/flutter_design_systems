import 'package:spectrum_ui/spectrum_ui.dart';

class AdjustZoom extends StatefulWidget {
  const AdjustZoom({super.key});

  @override
  State<AdjustZoom> createState() => _AdjustZoomState();
}

class _AdjustZoomState extends State<AdjustZoom> {
  int zoom = 100;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SpectrumActionButtonGroup(
        semanticLabel: 'Zoom',
        density: SpectrumGroupDensity.compact,
        children: [
          SpectrumActionButton.icon(
            icon: const SpectrumIcon(SpectrumIcons.zoomOut),
            semanticLabel: 'Zoom out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          SpectrumActionButton.icon(
            icon: const SpectrumIcon(SpectrumIcons.zoomIn),
            semanticLabel: 'Zoom in',
            onPressed: () => setState(() => zoom += 10),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text('Zoom: $zoom%'),
    ],
  );
}
