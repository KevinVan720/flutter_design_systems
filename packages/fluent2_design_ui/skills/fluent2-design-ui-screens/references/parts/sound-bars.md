# Sound bars: `Fluent2SoundBars`

Sound bars draw how loud a recording is from moment to moment, fill up as it plays, and take the reader to any place in it. The part plays and records nothing itself.

**Use them** for a voice message, a memo or a podcast.

**Use instead:**

- [`Fluent2Slider`](slider.md) for a value people set, such as the volume.
- [`Fluent2ProgressBar`](linear-progress.md) for how much of a task is left.

## How it is made

`Fluent2SoundBars(…)`

- `required List<double> levels`: How loud the sound is from start to end, each from 0 to 1.
- `required Duration position`: How far it has been played.
- `required Duration duration`: How long the sound is.
- `ValueChanged<Duration>? onSeek`: Called with the new position when the user moves it; null doesn't allow that.
- `String? semanticLabel`: The name for a screen reader; "Voice message" or "Recording" in the app's language when null.

`Fluent2SoundBars.recording(…)`: A recording that is `level` loud now, from 0 to 1. Also takes `double level`. Without `levels`, `position`, `duration`, `onSeek`.

Used with it: [`Fluent2IconButton`](icon-button.md), [`Fluent2Swap`](swap.md).

## Play a voice message

Play the message, then tap further along to move to that place. This example runs a clock and makes no sound.

```dart
import 'dart:async';

import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
              Fluent2IconButton(
                Fluent2Swap(
                  value: player != null,
                  builder: (context, playing) =>
                      Icon(playing ? Fluent2Icons.pause : Fluent2Icons.play),
                ),
                semanticLabel: player != null ? 'Pause' : 'Play',
                onPressed: playOrPause,
              ),
              Expanded(
                child: Fluent2SoundBars(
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
