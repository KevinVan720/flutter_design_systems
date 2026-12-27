import 'package:frosted_ui/frosted_ui.dart';

class SplitStorage extends StatefulWidget {
  const SplitStorage({super.key});
  @override
  State<SplitStorage> createState() => _SplitStorageState();
}

class _SplitStorageState extends State<SplitStorage> {
  static const names = ['Photos', 'Videos', 'Documents', 'Free'];
  static const sizes = [84, 62, 23, 87];

  int? picked;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            picked == null
                ? '169 of 256 GB used'
                : '${names[picked!]}: ${sizes[picked!]} GB',
          ),
          const SizedBox(height: 12),
          FrostedTrack(
            size: FrostedTrackSize.small,
            label: 'Storage',
            legend: true,
            bands: [
              for (var i = 0; i < 3; i++)
                FrostedBand(sizes[i], hue: t.hue(i), name: names[i]),
              FrostedBand(
                sizes[3],
                variant: FrostedBandVariant.left,
                name: names[3],
              ),
            ],
            formatValue: (size) => '${size.round()} GB',
            onActiveBandChanged: (i) => setState(() => picked = i),
          ),
        ],
      ),
    );
  }
}
