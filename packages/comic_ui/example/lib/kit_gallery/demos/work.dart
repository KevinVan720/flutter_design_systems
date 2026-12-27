/// Parts for one step of work: a step to confirm, people in a comment, pictures
/// to open, cards to move, rows that open and a meter of several parts.
library;

import 'package:comic_ui/comic_ui.dart';

import '../kit.dart';

Widget kitWorkDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Board, pictures, confirm',
  sections: [
    kitSection('Confirm', children: [kitSpecimenConfirm()]),
    kitSection('Mentions', children: [kitSpecimenMentions()]),
    kitSection('Image viewer', children: [kitSpecimenViewer()]),
    kitSection('Board', children: [kitSpecimenBoard()]),
    kitSection('Rows that open', children: [kitSpecimenOpenRows()]),
    kitSection('Storage by kind', children: [kitSpecimenStorage()]),
  ],
);

/// Two steps that take a push or a hold.
Widget kitSpecimenConfirm() => const _PayInvoice();

/// A field that finds people.
Widget kitSpecimenMentions() => const _WriteComment();

/// Three pictures to open.
Widget kitSpecimenViewer() => const _OpenPictures();

/// Cards to move over three columns.
Widget kitSpecimenBoard() => const _MoveTasks();

/// Orders that open to what is in them.
Widget kitSpecimenOpenRows() => const _OpenOrders();

/// A strip of several parts, one of them free.
Widget kitSpecimenStorage() => const _SplitStorage();

class _PayInvoice extends StatefulWidget {
  const _PayInvoice();

  @override
  State<_PayInvoice> createState() => _PayInvoiceState();
}

class _PayInvoiceState extends State<_PayInvoice> {
  bool deleted = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        ComicSlideToConfirm(
          label: r'Slide to pay $48.00',
          workingLabel: 'Paying',
          doneLabel: 'Paid',
          onConfirm: () => Future<void>.delayed(const Duration(seconds: 1)),
        ),
        ComicHoldToConfirm(
          label: 'Hold to delete the draft',
          isDestructiveAction: true,
          onConfirm: () => setState(() => deleted = true),
        ),
        Text(deleted ? 'The draft is deleted' : 'Draft: Autumn plans'),
      ],
    ),
  );
}

class _WriteComment extends StatefulWidget {
  const _WriteComment();

  @override
  State<_WriteComment> createState() => _WriteCommentState();
}

class _WriteCommentState extends State<_WriteComment> {
  static const team = ['Ada Moreau', 'Ben Okafor', 'Chloe Park'];

  final comment = RawMentionsController();

  @override
  void dispose() {
    comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: ComicMentions(
      triggers: [
        RawMentionTrigger(
          '@',
          label: 'People',
          options: [
            for (final name in team)
              RawMentionOption('@$name', title: name, value: name),
          ],
        ),
      ],
      child: ComicTextArea(
        labelText: 'Comment',
        hintText: 'Write a comment. @ finds a person.',
        controller: comment,
      ),
    ),
  );
}

class _OpenPictures extends StatelessWidget {
  const _OpenPictures();

  static final pictures = [
    for (final (title, sky, hill) in const [
      ('Morning by the lake', Color(0xFFBFDDEE), Color(0xFF1F5C73)),
      ('Evening in the hills', Color(0xFFFFC9A3), Color(0xFF8A3B4F)),
      ('Meadow in May', Color(0xFFCFE8C6), Color(0xFF2F6B45)),
    ])
      RawViewerImage.builder(
        (context) => CustomPaint(painter: _Hill(sky, hill)),
        size: const Size(1200, 800),
        title: title,
      ),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: Row(
      spacing: 12,
      children: [
        for (var i = 0; i < pictures.length; i++)
          Expanded(
            child: AspectRatio(
              aspectRatio: 3 / 2,
              child: ComicThumbnail(images: pictures, index: i),
            ),
          ),
      ],
    ),
  );
}

class _Hill extends CustomPainter {
  const _Hill(this.sky, this.hill);

  final Color sky, hill;

  @override
  void paint(Canvas canvas, Size size) => canvas
    ..drawRect(Offset.zero & size, Paint()..color = sky)
    ..drawOval(
      Rect.fromLTWH(
        -size.width * .2,
        size.height * .55,
        size.width * 1.4,
        size.height,
      ),
      Paint()..color = hill,
    );

  @override
  bool shouldRepaint(_Hill old) => old.sky != sky || old.hill != hill;
}

class _MoveTasks extends StatefulWidget {
  const _MoveTasks();

  @override
  State<_MoveTasks> createState() => _MoveTasksState();
}

class _MoveTasksState extends State<_MoveTasks> {
  final columns = <String, List<String>>{
    'To do': ['Order the paper', 'Choose a cover'],
    'Doing': ['Check the proofs'],
    'Done': ['Ask the printer'],
  };

  @override
  Widget build(BuildContext context) => SizedBox(
    height: MediaQuery.textScalerOf(context).scale(280),
    child: ComicBoard<String>(
      columns: [
        for (final MapEntry(:key, :value) in columns.entries)
          RawBoardColumn(id: key, label: key, items: value),
      ],
      labelOf: (task) => task,
      onMove: (move) => setState(() {
        columns[move.from.column]!.remove(move.item);
        columns[move.to.column]!.insert(move.to.index, move.item);
      }),
      itemBuilder: (context, task) => Text(task),
    ),
  );
}

class _OpenOrders extends StatefulWidget {
  const _OpenOrders();

  @override
  State<_OpenOrders> createState() => _OpenOrdersState();
}

class _OpenOrdersState extends State<_OpenOrders> {
  final orders = RawDataTableController<(String, String)>(
    rows: const [
      ('A-104', 'Two field guides and a tote bag'),
      ('A-105', 'One set of postcards'),
    ],
    rowKey: (order) => order.$1,
    columns: [
      RawDataColumn(id: 'order', label: 'Order', sortKey: (order) => order.$1),
    ],
  );

  @override
  void dispose() {
    orders.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ComicDataTable<(String, String)>(
    controller: orders,
    cellBuilder: (context, order, column) => Text(order.$1),
    selectable: false,
    detailBuilder: (context, order) => Text(order.$2),
  );
}

class _SplitStorage extends StatelessWidget {
  const _SplitStorage();

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: ComicShares(
      parts: const [
        ComicShare('Photos', 84.2),
        ComicShare('Videos', 61),
        ComicShare('Documents', 22.4),
      ],
      semanticLabel: 'Storage',
      total: 256,
      freeLabel: 'Free',
      formatValue: (value) => '$value GB',
    ),
  );
}
