import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// The larger parts of the gallery, each to be tried on its own.

Widget _note(String text) => DefaultGlassTextTone(
  tone: GlassTextTone.secondary,
  child: Text(text, style: const TextStyle(fontSize: 13)),
);

/// Steps that should not happen by accident: slid, or held.
class ConfirmTrial extends StatefulWidget {
  const ConfirmTrial({super.key});

  @override
  State<ConfirmTrial> createState() => _ConfirmTrialState();
}

class _ConfirmTrialState extends State<ConfirmTrial> {
  int _round = 0;
  String _said = 'One goes through, the other fails.';

  static Future<void> _pay() =>
      Future.delayed(const Duration(milliseconds: 1600));

  static Future<void> _fails() async {
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    throw StateError('no network');
  }

  @override
  Widget build(BuildContext context) => Column(
    key: ValueKey(_round),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      const GlassSlideToConfirm(
        label: r'Slide to pay $48.00',
        doneLabel: r'Paid $48.00',
        onConfirm: _pay,
      ),
      GlassSlideToConfirm(
        label: 'Slide to end the walk',
        isDestructiveAction: true,
        onConfirm: _fails,
        onError: (_, _) => setState(() => _said = 'No network. Try again.'),
      ),
      const GlassHoldToConfirm(
        label: 'Hold to delete',
        isDestructiveAction: true,
        onConfirm: _pay,
      ),
      Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          GlassButton(
            size: GlassButtonSize.small,
            onPressed: () => setState(() => _round++),
            child: const Text('Start again'),
          ),
          _note(_said),
        ],
      ),
    ],
  );
}

/// Small pictures that open over the whole app.
class ViewerTrial extends StatelessWidget {
  const ViewerTrial({super.key, this.actions = true});

  /// Whether the viewer has buttons of the app's own.
  final bool actions;

  static const _titles = ['Hurricane Ridge', 'Cosmic Cliffs', 'Night street'];
  static final photos = [
    for (var i = 0; i < 9; i++)
      RawViewerImage(
        AssetImage('assets/${const ['meadow', 'cliffs', 'night'][i % 3]}.jpg'),
        title: i < 3 ? _titles[i] : '${_titles[i % 3]}, ${i + 1}',
        caption: i == 1
            ? 'The edge of a young star cluster in the Carina Nebula.'
            : null,
      ),
  ];

  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: 3,
    mainAxisSpacing: 2,
    crossAxisSpacing: 2,
    padding: EdgeInsets.zero,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    children: [
      for (var i = 0; i < photos.length; i++)
        GlassThumbnail(
          images: photos,
          index: i,
          onPressed: !actions
              ? null
              : () => showGlassImageViewer(
                  context,
                  images: photos,
                  initialIndex: i,
                  actionsBuilder: (context, index) => [
                    GlassButtonGroup(
                      items: [
                        GlassBarItem(
                          icon: const _Mark(heart: true),
                          semanticLabel: 'Like',
                          onPressed: () {},
                        ),
                      ],
                    ),
                    const GlassBarSpacer(),
                    GlassButtonGroup(
                      items: [
                        GlassBarItem(
                          icon: const _Mark(heart: false),
                          semanticLabel: 'Details',
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ],
                ),
        ),
    ],
  );
}

// A heart, or an i in a circle.
class _Mark extends StatelessWidget {
  const _Mark({required this.heart});

  final bool heart;

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme.of(context);
    return CustomPaint(
      size: Size.square(icon.size ?? 24),
      painter: _MarkPainter(
        icon.color ?? const Color(0xFF000000),
        heart: heart,
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.color, {required this.heart});

  final Color color;
  final bool heart;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.shortestSide / 24);
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      heart
          ? (Path()
              ..moveTo(12, 20)
              ..cubicTo(-3, 10, 6, 0, 12, 7.5)
              ..cubicTo(18, 0, 27, 10, 12, 20))
          : (Path()
              ..addOval(const Rect.fromLTRB(3, 3, 21, 21))
              ..moveTo(12, 11.2)
              ..lineTo(12, 16.4)
              ..moveTo(12, 7.6)
              ..lineTo(12, 7.7)),
      pen,
    );
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.color != color || old.heart != heart;
}

/// Words that say how a text could go on.
class SuggestTrial extends StatefulWidget {
  const SuggestTrial({super.key});

  @override
  State<SuggestTrial> createState() => _SuggestTrialState();
}

class _SuggestTrialState extends State<SuggestTrial> {
  final _reply = TextEditingController(text: 'Thanks'),
      _message = TextEditingController();
  static const _ways = [
    'Thanks, see you at the hut on Friday',
    'The ferry leaves at nine',
    'I will bring the map',
  ];

  String? _next(String text) {
    if (text.isEmpty) return null;
    for (final way in _ways) {
      if (way.toLowerCase().startsWith(text.toLowerCase())) {
        return text + way.substring(text.length);
      }
    }
    return null;
  }

  @override
  void dispose() {
    _reply.dispose();
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      ListenableBuilder(
        listenable: _reply,
        builder: (context, _) => GlassTextField(
          controller: _reply,
          hintText: 'Reply',
          suggestion: _next(_reply.text),
        ),
      ),
      ListenableBuilder(
        listenable: _message,
        builder: (context, _) => GlassTextField(
          controller: _message,
          hintText: 'Type “The” or “I will”',
          maxLines: 4,
          minLines: 2,
          suggestion: _next(_message.text),
        ),
      ),
    ],
  );
}

/// People after an @ and commands after a /.
class MentionsTrial extends StatefulWidget {
  const MentionsTrial({super.key});

  @override
  State<MentionsTrial> createState() => _MentionsTrialState();
}

class _MentionsTrialState extends State<MentionsTrial> {
  static const _hello = 'Ask @Mira Okafor about the hut. ';
  final _note = RawMentionsController(
    text: _hello,
    mentions: const [RawMention(start: 4, text: '@Mira Okafor')],
  );
  static const _people = [
    ('Mira Okafor', 'Route and maps'),
    ('Tomás Vidal', 'Food'),
    ('Ines Laurent', 'Huts'),
    ('Bo Lind', 'First aid'),
    ('Mateo Rossi', 'Photographs'),
  ];

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GlassMentions(
    triggers: [
      RawMentionTrigger(
        '@',
        label: 'People',
        options: [
          for (final (name, does) in _people)
            RawMentionOption(
              '@$name',
              title: name,
              subtitle: does,
              leading: GlassAvatar(
                initials: [for (final part in name.split(' ')) part[0]].join(),
                size: 28,
              ),
            ),
        ],
      ),
      const RawMentionTrigger(
        '/',
        label: 'Insert',
        options: [
          RawMentionOption.list(
            'Priority',
            options: [
              RawMentionOption('High'),
              RawMentionOption('Medium'),
              RawMentionOption('Low'),
            ],
          ),
          RawMentionOption('Today'),
          RawMentionOption('Tomorrow'),
        ],
      ),
    ],
    child: GlassTextField(
      controller: _note,
      hintText: 'Type @ or /',
      minLines: 3,
      maxLines: 6,
    ),
  );
}

/// What fills a phone, each part in its colour.
class PartsTrial extends StatefulWidget {
  const PartsTrial({super.key});

  @override
  State<PartsTrial> createState() => _PartsTrialState();
}

class _PartsTrialState extends State<PartsTrial> {
  double _photos = 47;

  @override
  Widget build(BuildContext context) {
    final used = 46 + _photos + 11 + 1.5 + 26 + 19;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        GlassMeter.parts(
          semanticLabel: 'Storage',
          parts: [
            const RawMeterPart('Apps', 46),
            RawMeterPart('Photos', _photos),
            const RawMeterPart('Messages', 11),
            const RawMeterPart('Music', 1.5),
            const RawMeterPart('System', 26, color: Color(0xFFAEAEB2)),
            const RawMeterPart('System Data', 19, color: Color(0xFFC7C7CC)),
          ],
          total: 256,
          freeLabel: 'Free',
          formatValue: (value) => '${value.toStringAsFixed(1)} GB',
          label: const Text('Phone'),
          valueLabel: Text('${used.toStringAsFixed(1)} of 256 GB'),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: GlassButton(
            size: GlassButtonSize.small,
            onPressed: () => setState(() => _photos = _photos < 60 ? 92 : 47),
            child: Text(_photos < 60 ? 'Take more photos' : 'Clear them out'),
          ),
        ),
      ],
    );
  }
}

/// A table whose rows open.
class OpenRowsTrial extends StatefulWidget {
  const OpenRowsTrial({super.key});

  @override
  State<OpenRowsTrial> createState() => _OpenRowsTrialState();
}

class _OpenRowsTrialState extends State<OpenRowsTrial> {
  static const _walks = [
    ('Ridge walk', '14 km', 'Tomás', 'Leaves at 6:40. Two huts on the way.'),
    ('Lake loop', '9 km', 'Mira', 'Flat, and good for children.'),
    ('Coast path', '21 km', 'Ines', 'Low tide is at 11:20.'),
    ('Rest day', '', 'Everyone', null),
  ];
  final _open = {'Ridge walk'};
  String? _chosen;

  @override
  Widget build(BuildContext context) => GlassTable(
    columns: const [
      GlassTableColumn(label: Text('Walk')),
      GlassTableColumn(label: Text('Length')),
      GlassTableColumn(label: Text('Leads')),
    ],
    rows: [
      for (final (name, length, leads, more) in _walks)
        GlassTableRow(
          key: ValueKey(name),
          cells: [Text(name), Text(length), Text(leads)],
          selected: _chosen == name,
          onSelectChanged: (on) => setState(() => _chosen = on ? name : null),
          detail: more == null ? null : Text(more),
          expanded: _open.contains(name),
          onExpansionChanged: more == null
              ? null
              : (open) =>
                    setState(() => open ? _open.add(name) : _open.remove(name)),
        ),
    ],
  );
}

/// Cards that move between columns.
class BoardTrial extends StatefulWidget {
  const BoardTrial({
    super.key,
    this.height = 380,
    this.padding = EdgeInsets.zero,
  });

  final double height;
  final EdgeInsets padding;

  @override
  State<BoardTrial> createState() => _BoardTrialState();
}

class _BoardTrialState extends State<BoardTrial> {
  final _lists = {
    'Plan': [
      'Ask about the hut',
      'Reserve the ferry',
      'Print the map and mark the springs on it',
    ],
    'Pack': ['Tent', 'Sleeping bags', 'Stove', 'First aid', 'Rope', 'Lamps'],
    'Food': ['Bread', 'Snacks for the road'],
    'Done': <String>[],
  };

  @override
  Widget build(BuildContext context) => SizedBox(
    height: widget.height,
    child: GlassBoard<String>(
      semanticLabel: 'Walk',
      padding: widget.padding,
      columns: [
        for (final MapEntry(key: name, value: items) in _lists.entries)
          RawBoardColumn(id: name, label: name, items: items),
      ],
      labelOf: (item) => item,
      itemBuilder: (context, item) => Text(item),
      onMove: (move) => setState(() {
        _lists[move.from.column]!.removeAt(move.from.index);
        _lists[move.to.column]!.insert(move.to.index, move.item);
      }),
    ),
  );
}
