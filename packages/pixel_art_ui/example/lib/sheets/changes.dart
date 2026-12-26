import 'dart:async';
import 'dart:math';

import 'package:pixel_art_ui/pixel_art_ui.dart';

import 'sheet_kit.dart';

/// Parts that change where they stand: a word in a button, a number, rows that
/// come and go, words as they are spoken, a list at its newest row, work under
/// way, a change to code and a recording.
class ChangesSheet extends StatelessWidget {
  /// The sheet.
  const ChangesSheet({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SheetSection(
        'Swap',
        children: [SizedBox(width: 440, child: _FollowMaker())],
      ),
      SheetSection(
        'Counter',
        children: [SizedBox(width: 440, child: _ChooseTickets())],
      ),
      SheetSection(
        'Rows that come and go',
        children: [SizedBox(width: 440, child: _PackBag())],
      ),
      SheetSection(
        'Arriving text',
        children: [SizedBox(width: 440, child: _ReadCaptions())],
      ),
      SheetSection(
        'A list at its newest row',
        children: [SizedBox(width: 440, child: _ReadMessages())],
      ),
      SheetSection(
        'Work under way',
        children: [SizedBox(width: 440, child: _WatchUpload())],
      ),
      SheetSection(
        'Code with a change',
        children: [SizedBox(width: 440, child: _ReviewChange())],
      ),
      SheetSection(
        'Sound bars',
        children: [SizedBox(width: 440, child: _PlayMessage())],
      ),
    ],
  );
}

class _FollowMaker extends StatefulWidget {
  const _FollowMaker();
  @override
  State<_FollowMaker> createState() => _FollowMakerState();
}

class _FollowMakerState extends State<_FollowMaker> {
  bool following = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: PixelGrid.of(context).art(6),
    children: [
      const PixelText('Ada Moreau, ceramics'),
      PixelButton.primary(
        onPressed: () => setState(() => following = !following),
        child: PixelSwap(
          value: following,
          builder: (context, following) =>
              Text(following ? 'Following' : 'Follow'),
        ),
      ),
    ],
  );
}

class _ChooseTickets extends StatefulWidget {
  const _ChooseTickets();
  @override
  State<_ChooseTickets> createState() => _ChooseTicketsState();
}

class _ChooseTicketsState extends State<_ChooseTickets> {
  int tickets = 2;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: PixelGrid.of(context).art(6),
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        spacing: PixelGrid.of(context).art(4),
        children: [
          const PixelText('Tickets'),
          PixelCounter(value: tickets),
        ],
      ),
      Row(
        mainAxisSize: MainAxisSize.min,
        spacing: PixelGrid.of(context).art(4),
        children: [
          const PixelText('To pay'),
          PixelCounter(value: tickets * 14, format: (euros) => '€$euros'),
        ],
      ),
      Wrap(
        spacing: PixelGrid.of(context).art(6),
        runSpacing: 8,
        children: [
          PixelButton(
            onPressed: tickets == 1 ? null : () => setState(() => tickets--),
            child: const Text('Fewer'),
          ),
          PixelButton.primary(
            onPressed: () => setState(() => tickets++),
            child: const Text('More'),
          ),
        ],
      ),
    ],
  );
}

class _PackBag extends StatefulWidget {
  const _PackBag();
  @override
  State<_PackBag> createState() => _PackBagState();
}

class _PackBagState extends State<_PackBag> {
  final spare = ['Umbrella', 'Camera', 'Socks'];
  List<String> bag = ['Passport', 'Charger', 'Book'];

  void add() => setState(
    () => bag = [...bag.take(1), spare.removeLast(), ...bag.skip(1)],
  );

  void takeOut(String item) => setState(() {
    spare.add(item);
    bag = [...bag]..remove(item);
  });

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: PixelGrid.of(context).art(6),
    children: [
      PixelAnimatedRows(
        items: bag,
        itemBuilder: (context, item) => PixelListTile(
          title: Text(item),
          subtitle: const Text('Take out'),
          onTap: () => takeOut(item),
        ),
      ),
      Wrap(
        spacing: PixelGrid.of(context).art(6),
        runSpacing: 8,
        children: [
          PixelButton.primary(
            onPressed: spare.isEmpty ? null : add,
            child: const Text('Add'),
          ),
          PixelButton(
            onPressed: () => setState(() => bag = [...bag]..sort()),
            child: const Text('Sort'),
          ),
        ],
      ),
    ],
  );
}

class _ReadCaptions extends StatefulWidget {
  const _ReadCaptions();
  @override
  State<_ReadCaptions> createState() => _ReadCaptionsState();
}

class _ReadCaptionsState extends State<_ReadCaptions> {
  static const words =
      'The ferry leaves from pier four at ten past six. '
      'Please have your ticket ready, and keep to the left on the stairs.';
  Timer? speaker;
  int come = 0;

  void listen() {
    speaker?.cancel();
    setState(() => come = 0);
    speaker = Timer.periodic(const Duration(milliseconds: 160), (speaker) {
      setState(() => come = min(come + 6, words.length));
      if (come == words.length) speaker.cancel();
    });
  }

  @override
  void dispose() {
    speaker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: PixelGrid.of(context).art(6),
    children: [
      PixelArrivingText(words.substring(0, come), done: come == words.length),
      PixelButton.primary(
        onPressed: listen,
        child: Text(come == 0 ? 'Listen' : 'Listen again'),
      ),
    ],
  );
}

class _ReadMessages extends StatefulWidget {
  const _ReadMessages();
  @override
  State<_ReadMessages> createState() => _ReadMessagesState();
}

class _ReadMessagesState extends State<_ReadMessages> {
  final scroll = ScrollController();
  int messages = 12, seen = 12;
  bool atEnd = true;

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: PixelGrid.of(context).art(6),
    children: [
      SizedBox(
        height: 180,
        child: PixelFollowEnd(
          controller: scroll,
          newCount: atEnd ? 0 : messages - seen,
          onFollowingChanged: (following) => setState(() {
            atEnd = following;
            seen = messages;
          }),
          child: ListView.builder(
            controller: scroll,
            itemCount: messages,
            itemBuilder: (context, i) => Padding(
              padding: EdgeInsets.symmetric(
                vertical: PixelGrid.of(context).art(3),
              ),
              child: PixelText('Message ${i + 1}'),
            ),
          ),
        ),
      ),
      PixelButton.primary(
        onPressed: () => setState(() => messages++),
        child: const Text('Receive a message'),
      ),
    ],
  );
}

class _WatchUpload extends StatefulWidget {
  const _WatchUpload();
  @override
  State<_WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<_WatchUpload> {
  Timer? upload;
  RawWorkState chapter = RawWorkState.failed;

  void tryAgain() {
    setState(() => chapter = RawWorkState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = RawWorkState.done),
    );
  }

  @override
  void dispose() {
    upload?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: PixelGrid.of(context).art(6),
    children: [
      const PixelListTile(
        leading: PixelWorkMark(state: RawWorkState.done),
        title: Text('cover.jpg'),
      ),
      PixelListTile(
        leading: PixelWorkMark(state: chapter),
        title: const Text('chapter.pdf'),
      ),
      const PixelListTile(
        leading: PixelWorkMark(state: RawWorkState.waiting),
        title: Text('index.pdf'),
      ),
      PixelButton.primary(
        onPressed: chapter == RawWorkState.failed ? tryAgain : null,
        child: const Text('Try again'),
      ),
    ],
  );
}

class _ReviewChange extends StatelessWidget {
  const _ReviewChange();

  @override
  Widget build(BuildContext context) => PixelCodeBlock.lines(
    const [
      RawCodeLine('void main() {', number: 1),
      RawCodeLine("  print('Hello');", change: RawLineChange.removed),
      RawCodeLine("  print('Good morning');", change: RawLineChange.added),
      RawCodeLine('}'),
    ],
    label: 'main.dart',
    lineNumbers: true,
  );
}

class _PlayMessage extends StatefulWidget {
  const _PlayMessage();
  @override
  State<_PlayMessage> createState() => _PlayMessageState();
}

class _PlayMessageState extends State<_PlayMessage> {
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
  Widget build(BuildContext context) => Column(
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
  );
}
