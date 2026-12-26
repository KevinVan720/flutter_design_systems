import 'dart:async';
import 'dart:math';

import 'package:polariscope_ui/polariscope_ui.dart';

import 'common.dart';

/// Parts that change where they stand: a word in a button, a number, rows that
/// come and go, words as they are spoken, a list at its newest row, work under
/// way, a change to code and a recording.
/// (`#/changes`).
class ChangesSheet extends StatelessWidget {
  const ChangesSheet({super.key});

  @override
  Widget build(BuildContext context) => const SheetPage(
    groups: [
      SheetGroup(title: 'Swap', children: [_FollowMaker()]),
      SheetGroup(title: 'Counter', children: [_ChooseTickets()]),
      SheetGroup(title: 'Rows that come and go', children: [_PackBag()]),
      SheetGroup(title: 'Arriving text', children: [_ReadCaptions()]),
      SheetGroup(
        title: 'A list at its newest row',
        children: [_ReadMessages()],
      ),
      SheetGroup(title: 'Work under way', children: [_WatchUpload()]),
      SheetGroup(title: 'Code with a change', children: [_ReviewChange()]),
      SheetGroup(title: 'Sound bars', children: [_PlayMessage()]),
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
    spacing: 12,
    children: [
      const Text('Ada Moreau, ceramics'),
      PolariscopeButton.primary(
        onPressed: () => setState(() => following = !following),
        child: PolariscopeSwap(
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
    spacing: 12,
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          const Text('Tickets'),
          PolariscopeCounter(value: tickets),
        ],
      ),
      Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          const Text('To pay'),
          PolariscopeCounter(value: tickets * 14, format: (euros) => '€$euros'),
        ],
      ),
      Wrap(
        spacing: 12,
        runSpacing: 8,
        children: [
          PolariscopeButton(
            onPressed: tickets == 1 ? null : () => setState(() => tickets--),
            child: const Text('Fewer'),
          ),
          PolariscopeButton.primary(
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
    spacing: 12,
    children: [
      PolariscopeAnimatedRows(
        items: bag,
        itemBuilder: (context, item) => PolariscopeListTile(
          title: Text(item),
          subtitle: const Text('Take out'),
          onTap: () => takeOut(item),
        ),
      ),
      Wrap(
        spacing: 12,
        runSpacing: 8,
        children: [
          PolariscopeButton.primary(
            onPressed: spare.isEmpty ? null : add,
            child: const Text('Add'),
          ),
          PolariscopeButton(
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
    spacing: 12,
    children: [
      PolariscopeArrivingText(
        words.substring(0, come),
        done: come == words.length,
      ),
      PolariscopeButton.primary(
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
    spacing: 12,
    children: [
      SizedBox(
        height: 180,
        child: PolariscopeFollowEnd(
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
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text('Message ${i + 1}'),
            ),
          ),
        ),
      ),
      PolariscopeButton.primary(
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
    spacing: 12,
    children: [
      const PolariscopeListTile(
        leading: PolariscopeWorkMark(state: RawWorkState.done),
        title: Text('cover.jpg'),
      ),
      PolariscopeListTile(
        leading: PolariscopeWorkMark(state: chapter),
        title: const Text('chapter.pdf'),
      ),
      const PolariscopeListTile(
        leading: PolariscopeWorkMark(state: RawWorkState.waiting),
        title: Text('index.pdf'),
      ),
      PolariscopeButton.primary(
        onPressed: chapter == RawWorkState.failed ? tryAgain : null,
        child: const Text('Try again'),
      ),
    ],
  );
}

class _ReviewChange extends StatelessWidget {
  const _ReviewChange();

  @override
  Widget build(BuildContext context) => PolariscopeCodeBlock.lines(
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
    spacing: 12,
    children: [
      Row(
        spacing: 12,
        children: [
          PolariscopeIconButton(
            semanticLabel: player != null ? 'Pause' : 'Play',
            onPressed: playOrPause,
            icon: PolariscopeSwap(
              value: player != null,
              builder: (context, playing) => PolariscopeIcon(
                playing ? PolariscopeIcons.pause : PolariscopeIcons.play,
              ),
            ),
          ),
          Expanded(
            child: PolariscopeSoundBars(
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
