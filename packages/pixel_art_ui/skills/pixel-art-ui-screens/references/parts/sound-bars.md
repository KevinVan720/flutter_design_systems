# Sound bars: `PixelSoundBars`

Sound bars draw how loud a recording is from moment to moment, fill up as it plays, and take the reader to any place in it. The part plays and records nothing itself.

**Use them** for a voice message, a memo or a podcast.

**Use instead:**

- [`PixelSlider`](slider.md) for a value people set, such as the volume.
- [`PixelProgressBar`](linear-progress.md) for how much of a task is left.

## How it is made

`PixelSoundBars(…)`

- `required List<double> levels`: How loud the sound is, from its start to its end, each from 0 to 1.
- `required Duration position`: The current position of the player.
- `required Duration duration`: The length of the sound.
- `ValueChanged<Duration>? onSeek`: Called with the new position; null means it can't be changed.
- `String? semanticLabel`: The name for a screen reader; "Voice message" or "Recording" in the app's language when null.

`PixelSoundBars.recording(…)`: The bars of a sound that is being recorded, with the current `level`. Also takes `double level`. Without `levels`, `position`, `duration`, `onSeek`.

Used with it: [`PixelGrid`](drawn-in-pixels.md), [`PixelIcon`](drawn-in-pixels.md), [`PixelIconButton`](icon-button.md), [`PixelSwap`](swap.md).

## Play a voice message

Play the message, then tap further along to move to that place. This example runs a clock and makes no sound.

```dart
import 'dart:async';

import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        spacing: PixelGrid.of(context).art(6),
        children: [
          Row(
            spacing: PixelGrid.of(context).art(6),
            children: [
              PixelIconButton(
                semanticLabel: player != null ? 'Pause' : 'Play',
                onPressed: playOrPause,
                icon: PixelSwap(
                  value: player != null,
                  builder: (context, playing) =>
                      PixelIcon(playing ? PixelIcons.pause : PixelIcons.play),
                ),
              ),
              Expanded(
                child: PixelSoundBars(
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
