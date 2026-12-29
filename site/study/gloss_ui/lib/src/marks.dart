part of '../stint_gloss.dart';

/// The sizes of the words, from Gloss's own scale; nothing on a page is outside them.
///
/// The clock 62, 52 on a phone; a figure 32; a page's title 24, 18 on a phone; the
/// name of a thing 18; a row, a key, a field and running words 15; the line under a
/// name 14; what is small, and the head over a list with its count, 13.
///
/// A round key is as high as the keys and the fields it stands beside.
GlossThemeData _sized(GlossThemeData theme) {
  final type = theme.textTheme;
  return theme.copyWith(
    textTheme: type.copyWith(
      label: type.label.copyWith(fontSize: 15, height: 20 / 15),
      body: type.body.copyWith(fontSize: 15, height: 22 / 15),
    ),
    iconButtonStyle: GlossIconButton.styleFrom(
      fixedSize: Size.square(theme.controlHeight),
    ).merge(theme.iconButtonStyle),
  );
}

extension on GlossThemeData {
  /// The radius of a corner that is [drawn] in Gloss's own shapes: smaller by as
  /// much as a style's corners are.
  double corner(double drawn) =>
      math.min(drawn, drawn * shapeScheme.corners.small / 12);
}

/// A bar of the window, in the theme the style has for its bars.
class _Barred extends StatelessWidget {
  const _Barred({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bar = _sized(
      siteBarTheme(context.host.c.settings.preset, context.glossTheme),
    );
    // A black bar stands under a phone's signs by day too.
    return StintUnderSigns(
      ground: bar.colors.page,
      child: GlossTheme(data: bar, child: child),
    );
  }
}

/// What is small: a date, a count, the words of a chart.
TextStyle _small(GlossThemeData t) => t.textTheme.secondary.copyWith(
  fontSize: 13,
  height: 18 / 13,
  fontFeatures: const [FontFeature.tabularFigures()],
);

/// [style] in another weight: the face carries its weight as an axis too.
TextStyle _set(TextStyle style, FontWeight weight) =>
    style.copyWith(fontWeight: weight, fontVariations: glossWeightAxis(weight));

/// A line of text that names something: a row's first words.
TextStyle _name(GlossThemeData t) => _set(t.textTheme.label, FontWeight.w500);

/// Figures in the running text's own face, all of one width.
TextStyle _figure(GlossThemeData t, {bool strong = false}) => _set(
  t.textTheme.label.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  ),
  strong ? FontWeight.w600 : FontWeight.w400,
);

/// What a row stands on: the ground at rest, a glaze that catches the light under a
/// pointer or the keys, the floor lit under it where it is [chosen].
class _RowFace extends StatelessWidget {
  const _RowFace(
    this.states, {
    this.chosen = false,
    this.radius = 10,
    required this.child,
  });

  final Set<WidgetState> states;
  final bool chosen;
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.glossTheme, c = t.colors;
    final radius = t.corner(this.radius);
    final on = states.contains(WidgetState.pressed)
        ? 1.0
        : states.contains(WidgetState.hovered)
        ? .6
        : 0.0;
    return AnimatedGlossSurface(
      decoration: chosen
          ? glossLitFloor(c, radius: radius)
          : glossRowGlaze(
              c,
              highlight: on,
              keyed: states.contains(WidgetState.focused) ? 1 : 0,
              radius: radius,
            ),
      child: child,
    );
  }
}

/// [face] as [states] have it: pressed home, lit from its foot under a pointer or
/// the keys.
GlossSurfaceDecoration _lit(
  GlossColors c,
  GlossSurfaceDecoration face,
  Set<WidgetState> states,
) => face.copyWith(
  travel: face.lift > 0 && states.contains(WidgetState.pressed) ? 1 : 0,
  focus: glossFocusOf(c, focused: states.contains(WidgetState.focused)),
  glow: states.contains(WidgetState.focused)
      ? glossKeyedGlow(c)
      : states.contains(WidgetState.hovered)
      ? glossKeyedGlow(c).withValues(alpha: .3)
      : null,
);

/// How many wait, on a bead: red, or in the colours of the theme's badges.
class _Bead extends StatelessWidget {
  const _Bead(this.count, {this.on});

  final int count;

  /// The colour it stands on when that is a gel: the bead is white there.
  final Color? on;

  @override
  Widget build(BuildContext context) {
    final t = context.glossTheme, c = t.colors;
    final fill = t.badgeStyle?.backgroundColor?.resolve(const {});
    final ink = t.badgeStyle?.foregroundColor?.resolve(const {});
    final red = GlossSurfaceDecoration.ruby(c, radius: 9).copyWith(lift: .4);
    final face = on != null
        ? GlossSurfaceDecoration.pearl(c, radius: 9).copyWith(lift: .3)
        : fill == null
        ? red
        : red.glazed(fill);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: GlossSurface(
        decoration: face,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 22, minHeight: 18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                context.words.number(count),
                style: _figure(t, strong: true).copyWith(
                  fontSize: 13,
                  height: 18 / 13,
                  color: on ?? ink ?? c.onDanger,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const _agentSigns = {
  'quill': LucideIcons.feather,
  'tally': LucideIcons.tally5,
  'pin': LucideIcons.pin,
};

/// A teammate's picture: a person's initials on a pearl, an agent as an app's
/// icon, its sign in the gel.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36}) : more = 0;

  /// The face for [more] of a team, who have no room beside the others.
  const _Face.more(this.more, {this.size = 36}) : who = '';

  final String who;
  final int more;
  final double size;

  @override
  Widget build(BuildContext context) {
    final name = nameOnFace(context, who, more: more), sign = _agentSigns[who];
    // It keeps its size beside words that grow.
    return sign == null
        ? MediaQuery.withNoTextScaling(
            child: GlossAvatar(name: name, size: size),
          )
        : Semantics(
            image: true,
            label: name,
            child: ExcludeSemantics(child: _AppIcon(sign, size: size)),
          );
  }
}

/// A sign on a tile of gel with round corners.
class _AppIcon extends StatelessWidget {
  const _AppIcon(this.sign, {required this.size});

  final IconData sign;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.glossTheme, c = t.colors;
    return SizedBox.square(
      dimension: size,
      child: GlossSurface(
        decoration: GlossSurfaceDecoration.gel(
          c,
          radius: t.corner(size * .27),
        ).copyWith(lift: size > 30 ? .7 : .3),
        child: Icon(sign, size: size * .54, color: c.onJade),
      ),
    );
  }
}

// The colours a bar's parts have: gels, then the same a step paler.
Color _ink(GlossColors c, int i) {
  final gels = glossGels(c);
  return i < gels.length
      ? gels[i]
      : Color.lerp(gels[i % gels.length], c.well, .5)!;
}

Color _inkOf(BuildContext context, String who) => _ink(
  context.glossTheme.colors,
  [
    for (final person in team) person.id,
    for (final agent in agents) agent.id,
  ].indexOf(who),
);

Color _projectInk(BuildContext context, String? project) => _ink(
  context.glossTheme.colors,
  math.max(0, context.crew.c.projects.indexWhere((p) => p.id == project)),
);

const _projectSigns = {
  'studio': LucideIcons.panelsTopLeft,
  'guide': LucideIcons.bookOpen,
  'workshops': LucideIcons.shapes,
  'signs': LucideIcons.signpost,
  'fair': LucideIcons.printer,
};

/// A project's sign.
class _ProjectMark extends StatelessWidget {
  const _ProjectMark(this.project, {this.small = false});

  final String project;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final t = context.glossTheme;
    final sign = Icon(
      _projectSigns[project] ?? LucideIcons.folder,
      size: small ? 18 : 20,
      color: small ? t.colors.textSecondary : t.colors.text,
    );
    return ExcludeSemantics(
      child: small
          ? SizedBox(
              width: _markWidth,
              child: Center(child: sign),
            )
          : SizedBox.square(
              dimension: 40,
              child: GlossSurface(
                decoration: GlossSurfaceDecoration.pearl(
                  t.colors,
                  radius: t.corner(11),
                ),
                child: sign,
              ),
            ),
    );
  }
}

/// A sign to press without a cap of its own, at the end of a line: its slot
/// comes under the pointer.
class _SignAct extends StatelessWidget {
  const _SignAct({required this.icon, required this.label, required this.act});

  final IconData icon;
  final String label;
  final VoidCallback? act;

  /// How far its slot runs past the sign. A sign that ends a line ends on the
  /// edge, its slot over it.
  static const over = 9.0;

  @override
  Widget build(BuildContext context) {
    final t = context.glossTheme;
    return GlossTooltip(
      message: label,
      child: RawButton(
        onPressed: act,
        semanticLabel: label,
        excludeSemantics: true,
        builder: (context, states, _) => _RowFace(
          states,
          child: SizedBox.square(
            dimension: 34,
            child: Icon(icon, size: 18, color: t.colors.text),
          ),
        ),
      ),
    );
  }
}

/// A row on a plate: words between what leads them and what stands at the end.
class _Line extends StatelessWidget {
  const _Line({
    super.key,
    this.leading,
    required this.words,
    this.trailing,
    this.act,
    this.selected = false,
    this.opensHere = false,
    this.onPressed,
  });

  final Widget? leading;
  final Widget words;
  final Widget? trailing;

  /// A control at its end, with a press of its own.
  final Widget? act;
  final bool selected, opensHere;
  final VoidCallback? onPressed;

  static const reach = 12.0;

  /// How far the slot of [act] runs past what is drawn in it: a face, or the dots
  /// of a menu. They end on the edge.
  static double _past(Widget? act) => switch (act) {
    GiveTo() => 4,
    StintRowMenu() || Row(children: [..., StintRowMenu()]) => _SignAct.over + 2,
    _ => 0,
  };

  @override
  Widget build(BuildContext context) {
    final t = context.glossTheme;
    final line = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: reach,
        vertical: math.max(4, 10 + t.density.height(44) / 2 - 22),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 32),
        child: Row(
          spacing: GlossSpacing.medium,
          children: [
            ?leading,
            Expanded(child: words),
            ?trailing,
            if (act != null) const StintRowSpace(),
          ],
        ),
      ),
    );
    return StintRow(
      reach: const EdgeInsets.symmetric(horizontal: reach),
      control: act,
      past: _past(act),
      row: onPressed == null
          ? MergeSemantics(
              child: _RowFace(const {}, chosen: selected, child: line),
            )
          : MergeSemantics(
              child: RawButton(
                role: opensHere ? RawButtonRole.button : RawButtonRole.link,
                onPressed: onPressed,
                selected: selected,
                builder: (context, states, _) =>
                    _RowFace(states, chosen: selected, child: line),
              ),
            ),
    );
  }
}

/// What stands over a well or cards: its name, and at the end of the line a count or
/// a sum in the same size, over the end of what is under it.
class _Head extends StatelessWidget {
  const _Head(this.title, {this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => GlossSectionHeader(
    trailing: switch (trailing) {
      null => null,
      final trailing => Padding(
        padding: const EdgeInsetsDirectional.only(
          end: _Well.inset - GlossSpacing.tight,
        ),
        child: trailing is Text && trailing.data != null
            ? Text(
                trailing.data!,
                semanticsLabel: trailing.semanticsLabel,
                style: _small(context.glossTheme),
              )
            : trailing,
      ),
    },
    child: Text(title),
  );
}

/// [rows] under each other in a well, an engraved line between two.
class _Rows extends StatelessWidget {
  const _Rows(this.rows);

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => _Well(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, row) in rows.indexed) ...[if (i > 0) const _Seam(), row],
      ],
    ),
  );
}

/// A line that folds what is under it away, with a triangle that turns.
class _Fold extends StatelessWidget {
  const _Fold({
    required this.value,
    required this.name,
    this.facts,
    this.figure,
    required this.child,
  });

  /// What it is to the accordion it stands in.
  final Object value;
  final String name;
  final String? facts, figure;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.glossTheme;
    final turned = Directionality.of(context) == TextDirection.rtl ? .5 : 0.0;
    return RawDisclosure(
      value: value,
      heading: true,
      regionLabel: name,
      motion: t.motion.panel,
      headerBuilder: (context, details) => StintRow(
        reach: const EdgeInsets.symmetric(horizontal: _Line.reach),
        row: RawButton(
          onPressed: details.toggle,
          semanticLabel: [
            name,
            ?facts,
            ?figure,
          ].join(context.words.listSeparator),
          excludeSemantics: true,
          builder: (context, states, _) => _RowFace(
            states,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: _Line.reach,
                vertical: 10,
              ),
              child: Row(
                spacing: 9,
                children: [
                  RotationTransition(
                    turns: Tween(
                      begin: turned,
                      end: .25,
                    ).animate(details.animation),
                    child: CustomPaint(
                      size: const Size(9, 10),
                      painter: _TrianglePainter(t.colors.textSecondary),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: _set(_name(t), FontWeight.w600)),
                        if (facts case final facts?)
                          Text(facts, style: t.textTheme.secondary),
                      ],
                    ),
                  ),
                  if (figure case final figure?)
                    Text(figure, style: _figure(t, strong: true)),
                ],
              ),
            ),
          ),
        ),
      ),
      bodyBuilder: (context, _) => Padding(
        padding: const EdgeInsetsDirectional.only(start: 18, bottom: 12),
        child: child,
      ),
    );
  }
}

/// The triangle that points to what is folded away.
class _TrianglePainter extends CustomPainter {
  const _TrianglePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()
      ..lineTo(size.width, size.height / 2)
      ..lineTo(0, size.height)
      ..close(),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_TrianglePainter old) => old.color != color;
}

/// Whether what a section holds stands on the page by itself: cards of their own.
class _OnPage extends InheritedWidget {
  const _OnPage({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OnPage>() != null;

  @override
  bool updateShouldNotify(_OnPage old) => false;
}

/// A well pressed into the porcelain.
class _Well extends StatelessWidget {
  const _Well({this.vertical = 5, required this.child});

  /// What it leaves free over and under [child].
  final double vertical;
  final Widget child;

  static const inset = 16.0;

  @override
  Widget build(BuildContext context) => GlossSurface(
    decoration: GlossSurfaceDecoration.well(
      context.glossTheme.colors,
      radius: context.glossTheme.corner(14),
    ),
    child: GlossGroundScope(
      ground: GlossGround.well,
      child: StintRoom(
        padding: EdgeInsets.symmetric(horizontal: inset, vertical: vertical),
        child: child,
      ),
    ),
  );
}

/// The engraved line between two rows.
class _Seam extends StatelessWidget {
  const _Seam();

  @override
  Widget build(BuildContext context) => const GlossEngravedLine();
}

/// Names and what they are, one to a line.
class _Terms extends StatelessWidget {
  const _Terms(this.terms);

  final List<(String, String, VoidCallback?)> terms;

  @override
  Widget build(BuildContext context) {
    final t = context.glossTheme, text = context.kit.text(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (name, value, onPressed) in terms)
          () {
            final line = Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: GlossSpacing.regular,
                children: [
                  Text(name, style: text.quiet),
                  Expanded(
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: text.quiet.copyWith(
                        color: onPressed == null
                            ? t.colors.text
                            : t.colors.jadeText,
                      ),
                    ),
                  ),
                ],
              ),
            );
            return onPressed == null
                ? MergeSemantics(child: line)
                : RawButton(
                    onPressed: onPressed,
                    semanticLabel: '$name, $value',
                    excludeSemantics: true,
                    builder: (context, states, _) =>
                        _RowFace(states, child: line),
                  );
          }(),
      ],
    );
  }
}

/// The people and what they worked on, in columns that add up both ways.
class _HoursTable extends StatelessWidget {
  const _HoursTable({
    required this.label,
    required this.projects,
    required this.rows,
  });

  final String label;
  final List<String> projects;
  final List<(String, List<int>)> rows;

  @override
  Widget build(BuildContext context) {
    final t = context.glossTheme, c = context.crew.c, w = c.words;
    int sum(Iterable<int> minutes) => minutes.fold(0, (a, b) => a + b);
    final figures = _name(t).copyWith(
      color: t.colors.text,
      fontWeight: FontWeight.w400,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    Widget cell(Widget child, {bool end = true}) => Padding(
      padding: EdgeInsetsDirectional.only(
        start: end ? 12 : 0,
        top: 9,
        bottom: 9,
      ),
      child: Align(
        alignment: end
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: child,
      ),
    );
    Widget figure(int minutes, {bool all = false}) => cell(
      minutes == 0
          ? const SizedBox.shrink()
          : Text(
              w.duration(minutes),
              style: all
                  ? figures.copyWith(fontWeight: FontWeight.w600)
                  : figures,
            ),
    );
    Widget head(String text, {bool end = true}) => cell(
      Text(
        text,
        textAlign: end ? TextAlign.end : TextAlign.start,
        style: _small(t),
      ),
      end: end,
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Table(
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        columnWidths: const {0: FlexColumnWidth(2)},
        border: TableBorder(
          horizontalInside: BorderSide(color: t.colors.hairline),
        ),
        children: [
          TableRow(
            children: [
              head(w.name, end: false),
              for (final project in projects) head(c.projectName(project)),
              head(w.total),
            ],
          ),
          for (final (who, minutes) in rows)
            TableRow(
              children: [
                cell(
                  end: false,
                  Row(
                    spacing: 10,
                    children: [
                      ExcludeSemantics(child: _Face(who, size: 28)),
                      Flexible(
                        child: Text(
                          c.personName(who),
                          style: _name(t).copyWith(color: t.colors.text),
                        ),
                      ),
                    ],
                  ),
                ),
                for (final minutes in minutes) figure(minutes),
                figure(sum(minutes), all: true),
              ],
            ),
          TableRow(
            children: [
              cell(
                Text(
                  w.everybody,
                  style: _name(
                    t,
                  ).copyWith(color: t.colors.text, fontWeight: FontWeight.w600),
                ),
                end: false,
              ),
              for (final (i, _) in projects.indexed)
                figure(
                  sum([for (final (_, minutes) in rows) minutes[i]]),
                  all: true,
                ),
              figure(
                sum([for (final (_, minutes) in rows) sum(minutes)]),
                all: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A value that opens a small menu: the word, and an arrow after it.
class _Pick<T> extends StatelessWidget {
  const _Pick({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.glossTheme;
    final name = options.firstWhere((o) => o.$1 == value).$2;
    return _MenuOver<T>(
      label: label,
      value: value,
      items: [
        for (final (option, name) in options) (option, name, null, false),
      ],
      onChosen: onChanged,
      // Its slot reaches past the line's end, where its arrow stands.
      anchorBuilder: (context, anchor) => Transform.translate(
        offset: Offset(
          Directionality.of(context) == TextDirection.rtl ? -10 : 10,
          0,
        ),
        child: RawButton(
          onPressed: anchor.toggle,
          semanticLabel: '$label: $name',
          excludeSemantics: true,
          expanded: anchor.isOpen,
          builder: (context, states, _) => _RowFace(
            states,
            chosen: anchor.isOpen,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Flexible(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _name(t),
                    ),
                  ),
                  Icon(
                    LucideIcons.chevronDown,
                    size: 16,
                    color: t.colors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Gloss's menu, opened from [anchorBuilder].
class _MenuOver<T> extends StatelessWidget {
  const _MenuOver({
    required this.label,
    this.alignEnd = true,
    this.value,
    required this.items,
    required this.onChosen,
    required this.anchorBuilder,
  });

  final String label;
  final T? value;

  /// Each with its words, what leads them, and whether it destroys something.
  final List<(T, String, Widget?, bool)> items;
  final ValueChanged<T> onChosen;
  final RawOverlayAnchorBuilder anchorBuilder;

  /// Whether it ends where its key does, as a key at the end of a line needs.
  final bool alignEnd;

  @override
  Widget build(BuildContext context) => RawPopover(
    semanticLabel: label,
    arrowKeyNavigation: true,
    placement: RawPopoverPlacement(
      align: alignEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
      gap: GlossSpacing.tight,
      margin: GlossSpacing.small,
      matchAnchorWidth: false,
    ),
    motion: context.glossTheme.motion.panel,
    anchorBuilder: anchorBuilder,
    overlayBuilder: (context, info) => glossPanelArrival(
      info,
      ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: 200,
          maxWidth: math.min(320, info.maxSize.width),
        ),
        child: IntrinsicWidth(
          child: GlossMenuPanel(
            maxHeight: info.maxSize.height,
            children: [
              for (final (option, name, leading, danger) in items)
                RawButton(
                  checked: value == null ? null : option == value,
                  semanticLabel: name,
                  excludeSemantics: true,
                  onPressed: () {
                    info.close();
                    onChosen(option);
                  },
                  builder: (context, states, _) => GlossMenuRow(
                    label: Text(name),
                    states: states,
                    checked: value != null && option == value,
                    isDestructiveAction: danger,
                    icon: leading,
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// A field that starts with [value].
class _StartsWith extends StatefulWidget {
  const _StartsWith(this.value, {required this.builder});

  final String value;
  final Widget Function(BuildContext context, TextEditingController controller)
  builder;

  @override
  State<_StartsWith> createState() => _StartsWithState();
}

class _StartsWithState extends State<_StartsWith> {
  late final controller = TextEditingController(text: widget.value);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, controller);
}
