# Sound bars: `HyperSoundBars`

Sound bars draw how loud a recording is from moment to moment, fill up as it plays, and take the reader to any place in it. The part plays and records nothing itself.

**Use them** for a voice message, a memo or a podcast.

**Use instead:**

- [`HyperSlider`](slider.md) for a value people set, such as the volume.
- [`HyperProgressBar`](linear-progress.md) for how much of a task is left.

## How it is made

`HyperSoundBars(…)`

- `required List<double> levels`: How loud each moment is, from 0 to 1.
- `required Duration position`: How much has played.
- `required Duration duration`: The length of the recording.
- `ValueChanged<Duration>? onSeek`: Called with the new position when someone presses or drags along the bars.
- `String? semanticLabel`: The name of the recording, for a screen reader.

`HyperSoundBars.recording(…)`: Sound coming in now, at `level`, 0 to 1: a bar comes in at the end ten times a second and the others move over. Also takes `double level`. Without `levels`, `position`, `duration`, `onSeek`.

## Its pieces

`HyperIcon(icon, …)`

- `HyperIconData icon`: The icon.
- `double? size`: Its size; the `IconTheme`'s when null.
- `Color? color`: Its colour; the `IconTheme`'s when null.
- `double? weight`: How thick its lines are, in the units of its box; 1.75 when null, and finer where a part shows it large.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the reader's text size; the `IconTheme`'s when null (in Hyper's own theme, it does).

Used with it: [`HyperIconButton`](icon-button.md), [`HyperSwap`](swap.md).

## Play a voice message

Play the message, then tap further along to move to that place. This example runs a clock and makes no sound.

```dart
import 'dart:async';

import 'package:hyper_design_ui/hyper_design_ui.dart';

class PlayMessage extends StatefulWidget {
  const PlayMessage({super.key});
  @override
  State<PlayMessage> createState() => _PlayMessageState();
}

class _PlayMessageState extends State<PlayMessage> {
  static const length = Duration(seconds: 12);
  static const levels = [
    .2, .5, .8, .4, .6, .9, .7, .3, .2, .1, .4, .7, .9, .6, .5, .8, .4, .2, //
    .1, .3, .6, .8, .5, .7, .9, .4, .3, .6, .2, .1, .5, .7, .4, .3, .2, .1,
  ];
  Timer? player;
  Duration position = Duration.zero;

  void playOrPause() => setState(() {
    if (player != null) return stop();
    player = Timer.periodic(const Duration(milliseconds: 50), (_) {
      setState(() {
        position += const Duration(milliseconds: 50);
        if (position < length) return;
        position = Duration.zero;
        stop();
      });
    });
  });

  void stop() {
    player?.cancel();
    player = null;
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Row(
            spacing: 12,
            children: [
              HyperIconButton(
                icon: HyperSwap(
                  value: player != null,
                  builder: (context, playing) =>
                      HyperIcon(playing ? HyperIcons.pause : HyperIcons.play),
                ),
                semanticLabel: player != null ? 'Pause' : 'Play',
                onPressed: playOrPause,
              ),
              Expanded(
                child: HyperSoundBars(
                  levels: levels,
                  position: position,
                  duration: length,
                  onSeek: (to) => setState(() => position = to),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
```
