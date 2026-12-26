/// What goes on by itself: work under way, a number that counts, rows that come and go, a talk, code and sound.
library;

import 'package:comic_ui/comic_ui.dart';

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
      ComicWorkMark(state: state, size: 24),
  ],
);

/// The number cuts to the next, and so does the button's word.
Widget kitSpecimenChanges() => kitState(
  0,
  (context, count, onChanged) => Wrap(
    spacing: 16,
    runSpacing: 12,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      ComicCounter(
        value: 1204 + 97 * count,
        textStyle: context.comicTheme.type.title,
      ),
      ComicButton(
        onPressed: () => onChanged(count + 1),
        child: ComicSwap<bool>(
          value: count.isOdd,
          builder: (context, counted) =>
              Text(counted ? 'Count again' : 'Count on'),
        ),
      ),
    ],
  ),
);

/// Words that come in pieces, all of them here.
Widget kitSpecimenArriving() => ComicArrivingText(
  'Issue 24 goes to the printer on Friday, with two pages more than the last.',
  done: true,
);

/// The first row goes to the end; the others make room.
Widget kitSpecimenMovingRows() => kitState(0, (context, count, onChanged) {
  const pages = ['Cover', 'Splash page', 'Letters'];
  return ComicColumn(
    gap: 12,
    children: [
      ComicAnimatedRows<String>(
        items: [
          for (var i = 0; i < pages.length; i++)
            pages[(i + count) % pages.length],
        ],
        spacing: 8,
        itemBuilder: (context, page) => ComicListTile(title: Text(page)),
      ),
      ComicButton(
        onPressed: () => onChanged(count + 1),
        child: const Text('First to last'),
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
  Widget build(BuildContext context) => ComicColumn(
    gap: 12,
    children: [
      SizedBox(
        height: 180,
        child: ComicFollowEnd(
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
                ComicListTile(title: Text('Page $n is inked')),
            ],
          ),
        ),
      ),
      ComicButton(
        onPressed: () => setState(() {
          _count++;
          if (!_atEnd) _unread++;
        }),
        child: const Text('Next page'),
      ),
    ],
  );
}

/// A change to look over, line by line.
Widget kitSpecimenCodeBlock() => const ComicCodeBlock.lines(
  [
    RawCodeLine('int pages(Issue issue) {'),
    RawCodeLine('  return issue.pages;', change: RawLineChange.removed),
    RawCodeLine(
      '  return issue.pages + issue.letters;',
      change: RawLineChange.added,
    ),
    RawCodeLine('}'),
  ],
  label: 'issue.dart',
  lineNumbers: true,
);

/// Drag along it to hear another part.
Widget kitSpecimenSound() => kitState(
  const Duration(seconds: 7),
  (context, heard, onChanged) => ComicSoundBars(
    levels: const [.3, .6, .9, .7, .4, .8, 1, .6, .3, .5, .8, .4],
    position: heard,
    duration: const Duration(seconds: 21),
    onSeek: onChanged,
  ),
);
