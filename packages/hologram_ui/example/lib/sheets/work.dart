import 'package:hologram_ui/hologram_ui.dart';

import 'kit.dart';

/// Parts for one step of work: a step to confirm, people in a comment, pictures
/// to open, cards to move, rows that open and a meter of several parts.
/// (`#/work`).
class WorkSheet extends StatelessWidget {
  /// The sheet.
  const WorkSheet({super.key});

  @override
  Widget build(BuildContext context) => SheetPage(
    children: [
      Text(
        'Boards, pictures and confirming',
        style: HologramTheme.of(context).textTheme.headline,
      ),
      const SizedBox(height: 20),
      const SheetSection('Confirm', [
        SizedBox(width: 360, child: _PayInvoice()),
      ]),
      const SheetSection('Mentions', [
        SizedBox(width: 440, child: _WriteComment()),
      ]),
      const SheetSection('Image viewer', [
        SizedBox(width: 520, child: _OpenPictures()),
      ]),
      const SheetSection('Board', [SizedBox(width: 760, child: _MoveTasks())]),
      const SheetSection('Rows that open', [
        SizedBox(width: 440, child: _OpenOrders()),
      ]),
      const SheetSection('A meter of several parts', [
        SizedBox(width: 440, child: _SplitStorage()),
      ]),
    ],
  );
}

class _PayInvoice extends StatefulWidget {
  const _PayInvoice();

  @override
  State<_PayInvoice> createState() => _PayInvoiceState();
}

class _PayInvoiceState extends State<_PayInvoice> {
  bool deleted = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      HologramSlideToConfirm(
        label: r'Slide to pay $48.00',
        workingLabel: 'Paying',
        doneLabel: 'Paid',
        onConfirm: () => Future<void>.delayed(const Duration(seconds: 1)),
      ),
      HologramHoldToConfirm(
        label: 'Hold to delete the draft',
        isDestructiveAction: true,
        onConfirm: () => setState(() => deleted = true),
      ),
      Text(deleted ? 'The draft is deleted' : 'Draft: Autumn plans'),
    ],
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
  Widget build(BuildContext context) => HologramMentions(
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
    child: HologramTextField(
      labelText: 'Comment',
      hintText: 'Write a comment. @ finds a person.',
      controller: comment,
      minLines: 3,
      maxLines: 6,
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
  Widget build(BuildContext context) => Row(
    spacing: 12,
    children: [
      for (var i = 0; i < pictures.length; i++)
        Expanded(
          child: AspectRatio(
            aspectRatio: 3 / 2,
            child: HologramThumbnail(images: pictures, index: i),
          ),
        ),
    ],
  );
}

class _Hill extends CustomPainter {
  const _Hill(this.sky, this.hill);

  final Color sky, hill;

  @override
  void paint(Canvas canvas, Size size) => canvas
    ..clipRect(Offset.zero & size)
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
    child: HologramBoard<String>(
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
  final orders = HologramDataTableController<(String, String)>(
    rows: const [
      ('A-104', 'Two field guides and a tote bag'),
      ('A-105', 'One set of postcards'),
    ],
    rowKey: (order) => order.$1,
    columns: [
      HologramDataColumn(
        id: 'order',
        label: 'Order',
        sortKey: (order) => order.$1,
      ),
    ],
  );

  @override
  void dispose() {
    orders.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HologramDataTable<(String, String)>(
    controller: orders,
    cellBuilder: (context, order, column) => Text(order.$1),
    selectable: false,
    detailBuilder: (context, order) => Text(order.$2),
  );
}

class _SplitStorage extends StatelessWidget {
  const _SplitStorage();

  @override
  Widget build(BuildContext context) => HologramMeter.parts(
    const [
      RawMeterPart('Photos', 84.2),
      RawMeterPart('Videos', 61),
      RawMeterPart('Documents', 22.4),
    ],
    semanticLabel: 'Storage',
    total: 256,
    freeLabel: 'Free',
    formatValue: (value) => '$value GB',
  );
}
