/// What goes on by itself: work under way, a number that counts, rows that come and go, a log, code and sound.
library;

import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import '../kit.dart';

Widget kitLiveDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Work, code and sound',
  sections: [
    kitSection('Work under way', children: [kitSpecimenWork()]),
    kitSection('Changes in place', children: [kitSpecimenChanges()]),
    kitSection('Words as they come', children: [kitSpecimenArriving()]),
    kitSection('Rows that move', children: [kitSpecimenMovingRows()]),
    kitSection('The newest line', children: [kitSpecimenNewest()]),
    kitSection('Code', children: [kitSpecimenCodeBlock()]),
    kitSection('A voice message', children: [kitSpecimenSound()]),
  ],
);

/// A mark for each state, told apart by its drawing alone.
Widget kitSpecimenWork() => Wrap(
  spacing: 16,
  runSpacing: 12,
  children: [
    for (final state in RawWorkState.values)
      RetroDesktopWorkMark(state: state, size: 24),
  ],
);

/// The number steps to the next, and so does the button's word.
Widget kitSpecimenChanges() => kitValue(
  0,
  (count, onChanged) => Wrap(
    spacing: 16,
    runSpacing: 12,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Builder(
        builder: (context) => RetroDesktopCounter(
          value: 1204 + 97 * count,
          textStyle: context.retroDesktopTheme.textTheme.title,
        ),
      ),
      RetroDesktopButton(
        RetroDesktopSwap<bool>(
          value: count.isOdd,
          builder: (context, counted) =>
              Text(counted ? 'Count again' : 'Count on'),
        ),
        onPressed: () => onChanged(count + 1),
      ),
    ],
  ),
);

/// Words that come in pieces, all of them here.
Widget kitSpecimenArriving() => RetroDesktopArrivingText(
  'The disk holds 212 files in 14 folders, with 3.2 MB left.',
  done: true,
);

/// The first row goes to the end; the others make room.
Widget kitSpecimenMovingRows() => kitValue(0, (count, onChanged) {
  const files = ['Read me', 'Letters', 'Drawings'];
  return KitColumn(
    gap: 12,
    children: [
      RetroDesktopWell(
        child: RetroDesktopAnimatedRows<String>(
          items: [
            for (var i = 0; i < files.length; i++)
              files[(i + count) % files.length],
          ],
          itemBuilder: (context, name) =>
              RetroDesktopListTile(title: Text(name)),
        ),
      ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: RetroDesktopButton(
          const Text('First to last'),
          onPressed: () => onChanged(count + 1),
        ),
      ),
    ],
  );
});

/// A list that stays at its newest line until it is scrolled up.
Widget kitSpecimenNewest() => const _Newest();

class _Newest extends StatefulWidget {
  const _Newest();

  @override
  State<_Newest> createState() => _NewestState();
}

class _NewestState extends State<_Newest> {
  final _lines = ScrollController();
  var _count = 6;
  var _unread = 0;
  var _atEnd = true;

  @override
  void dispose() {
    _lines.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => KitColumn(
    gap: 12,
    children: [
      RetroDesktopWell(
        child: SizedBox(
          height: 160,
          child: RetroDesktopFollowEnd(
            controller: _lines,
            newCount: _unread,
            onFollowingChanged: (following) => setState(() {
              _atEnd = following;
              if (following) _unread = 0;
            }),
            child: ListView(
              controller: _lines,
              children: [
                for (var n = 1; n <= _count; n++)
                  RetroDesktopListTile(title: Text('File $n copied')),
              ],
            ),
          ),
        ),
      ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: RetroDesktopButton(
          const Text('Copy one more'),
          onPressed: () => setState(() {
            _count++;
            if (!_atEnd) _unread++;
          }),
        ),
      ),
    ],
  );
}

/// A change to look over, line by line.
Widget kitSpecimenCodeBlock() => const RetroDesktopCodeBlock.lines(
  [
    RawCodeLine('int room(Disk disk) {'),
    RawCodeLine('  return disk.size;', change: RawLineChange.removed),
    RawCodeLine('  return disk.size - disk.used;', change: RawLineChange.added),
    RawCodeLine('}'),
  ],
  label: 'disk.dart',
  lineNumbers: true,
);

/// Drag along it to hear another part.
Widget kitSpecimenSound() => kitValue(
  const Duration(seconds: 7),
  (heard, onChanged) => RetroDesktopSoundBars(
    levels: const [.3, .6, .9, .7, .4, .8, 1, .6, .3, .5, .8, .4],
    position: heard,
    duration: const Duration(seconds: 21),
    onSeek: onChanged,
  ),
);
