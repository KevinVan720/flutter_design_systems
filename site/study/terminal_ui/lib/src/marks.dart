part of '../stint_terminal.dart';

/// Terminal's signs: characters its faces draw, one cell each but for the
/// boxes.
const _signs = {
  StudioSign.add: '+',
  StudioSign.back: '←',
  StudioSign.close: '×',
  StudioSign.check: '✓',
  StudioSign.again: '↩',
  StudioSign.more: '⋮',
  StudioSign.edit: '±',
  StudioSign.delete: '⌫',
  StudioSign.move: '→',
  StudioSign.complete: '✓',
  StudioSign.selectSeveral: '∷',
  StudioSign.picked: '[x]',
  StudioSign.notPicked: '[ ]',
  StudioSign.filters: '≡',
  StudioSign.play: '▶',
  StudioSign.pause: '‖',
  StudioSign.printer: '⇪',
  StudioSign.tour: '?',
  StudioSign.chat: '>',
  StudioSign.project: '#',
  StudioSign.task: '○',
  StudioSign.entry: '◔',
  StudioSign.write: '+',
  StudioSign.talks: '»',
  StudioSign.folder: '▸',
  StudioSign.text: '¶',
  StudioSign.map: '◇',
  StudioSign.picture: '◫',
  StudioSign.sheet: '⊞',
  StudioSign.today: '~',
  StudioSign.tasks: '✓',
  StudioSign.projects: '#',
  StudioSign.time: '◔',
  StudioSign.chats: '>',
  StudioSign.settings: '=',
  StudioSign.open: '○',
  StudioSign.light: '○',
  StudioSign.dark: '●',
};

/// Before a chat's name: with an agent, a person, or several.
const _agentSign = r'$', _personSign = '@', _groupSign = '&';

const _sendSign = '⏎';

/// [sign] in the theme's own characters, where it has one.
String _signIn(BuildContext context, StudioSign sign) {
  final glyphs = context.termGlyphs;
  return switch (sign) {
    StudioSign.back =>
      Directionality.of(context) == TextDirection.ltr
          ? glyphs.back
          : glyphs.forward,
    StudioSign.close => glyphs.close,
    _ => _signs[sign]!,
  };
}

const _agentInks = [TermAnsi.magenta, TermAnsi.yellow, TermAnsi.cyan];
const _personInks = [
  TermAnsi.blue,
  TermAnsi.green,
  TermAnsi.brightMagenta,
  TermAnsi.brightCyan,
  TermAnsi.brightYellow,
];

/// A teammate's colour: before their words, in a bar, on their picture.
Color _inkOf(BuildContext context, String who) {
  final palette = context.termTheme.palette;
  final agent = agents.indexWhere((agent) => agent.id == who);
  return agent >= 0
      ? _agentInks[agent % _agentInks.length].of(palette)
      : _personInks[math.max(0, team.indexWhere((p) => p.id == who)) %
                _personInks.length]
            .of(palette);
}

/// [color] where it can be read on the ground under it: on the dark bar of a
/// chosen row, the bar's own.
Color _readable(BuildContext context, Color color) {
  final ink = context.termTheme;
  return RawPalette.contrastRatio(color, ink.background) < 3
      ? ink.foreground
      : color;
}

const _projectInks = [
  TermAnsi.blue,
  TermAnsi.green,
  TermAnsi.magenta,
  TermAnsi.yellow,
  TermAnsi.cyan,
];

/// A project's colour.
Color _projectInk(BuildContext context, String? project) {
  final i =
      context.crew.signOf(project ?? '')?.hue ??
      math.max(0, everyProject.indexWhere((p) => p.id == project));
  return _projectInks[i % _projectInks.length].of(context.termTheme.palette);
}

/// A teammate's picture, four cells wide. People are their initials in
/// brackets, an agent a block with its first letters, so that nobody takes one
/// for the other.
class _Face extends StatelessWidget {
  const _Face(this.who) : more = 0;

  /// The face for [more] of a team, who have no room beside the others.
  const _Face.more(this.more) : who = '';

  final String who;
  final int more;

  static const cols = 4;

  @override
  Widget build(BuildContext context) {
    final ink = context.termTheme, grid = context.termGrid;
    final agent = agentOf(who);
    final color = agent == null
        ? _readable(context, _inkOf(context, who))
        : _inkOf(context, who);
    final name = nameOnFace(context, who, more: more);
    // An agent's letters take the darker or the lighter of the two grounds.
    final style = ink.boldStyle.copyWith(
      color: agent == null
          ? color
          : RawPalette.contrastRatio(ink.background, color) >=
                RawPalette.contrastRatio(ink.foreground, color)
          ? ink.background
          : ink.foreground,
    );
    return Semantics(
      image: true,
      label: name,
      excludeSemantics: true,
      child: SizedBox(
        width: grid.cols(cols),
        height: grid.lineHeight,
        child: ColoredBox(
          color: agent == null ? color.withValues(alpha: 0) : color,
          child: Center(
            child: agent != null
                ? Text(agent.name.characters.take(2).string, style: style)
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '[${initialsOf(context.words.avatarName(name))}]',
                      style: style,
                      softWrap: false,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// A project's sign, as a channel has it, in the project's colour.
class _ProjectMark extends StatelessWidget {
  const _ProjectMark(this.project);

  final String project;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Text(
      '#',
      style: context.termTheme.boldStyle.copyWith(
        color: _readable(context, _projectInk(context, project)),
      ),
    ),
  );
}

/// A key with a sign in its brackets, its name beside it under a pointer.
class _SignKey extends StatelessWidget {
  const _SignKey(
    this.sign, {
    required this.label,
    required this.onPressed,
    this.hint,
    this.badge,
  });

  final String sign, label;
  final String? hint;
  final VoidCallback? onPressed;

  /// How much stands behind it, and the same in words.
  final (int, String)? badge;

  @override
  Widget build(BuildContext context) {
    final key = TermTooltip(
      message: hint ?? label,
      child: TermIconButton(
        glyph: TermSwap<String>(
          value: sign,
          alignment: Alignment.center,
          builder: (_, sign) => Text(sign),
        ),
        semanticLabel: [
          label,
          if (badge case (final count, final said) when count > 0) said,
        ].join(context.words.listSeparator),
        onPressed: onPressed,
      ),
    );
    return switch (badge) {
      (final count, _) when count > 0 => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          key,
          ExcludeSemantics(child: TermBadge(count: count)),
        ],
      ),
      _ => key,
    };
  }
}

/// Something to press that has no brackets of its own: the accent on its words
/// under a pointer, and the cursor on it with the keys.
class _Press extends StatelessWidget {
  const _Press({
    required this.label,
    required this.onPressed,
    required this.builder,
  });

  final String label;
  final VoidCallback onPressed;

  /// Builds it in the colour its words have now; null for their own.
  final Widget Function(BuildContext context, Color? color) builder;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    semanticLabel: label,
    excludeSemantics: true,
    builder: (context, states, _) {
      final ink = context.termTheme;
      final focused = states.contains(WidgetState.focused);
      return TermCursorSpan(
        focus: focused ? 1 : 0,
        child: builder(
          context,
          focused
              ? ink.onAccent
              : states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.pressed)
              ? ink.accent
              : null,
        ),
      );
    },
  );
}

/// Whose hours went into something, in one bar of blocks; with a [legend] each
/// part is named under it.
class _HoursBar extends StatelessWidget {
  const _HoursBar({
    required this.label,
    required this.say,
    required this.parts,
    required this.left,
    required this.legend,
  });

  final String label;
  final String Function(int minutes) say;
  final List<RawMeterPart> parts;
  final (int, String)? left;
  final bool legend;

  @override
  Widget build(BuildContext context) {
    final ink = context.termTheme, grid = context.termGrid;
    final sum = parts.fold(0.0, (sum, part) => sum + part.value);
    return RawPartsMeter(
      parts: parts,
      total: left == null ? null : sum + left!.$1,
      freeLabel: left?.$2,
      formatValue: (minutes) => say(minutes.round()),
      semanticLabel: label,
      builder: (context, details) {
        final all = [...details.parts, ?details.free];
        Color colorOf(int i) => i < parts.length ? parts[i].color! : ink.rule;
        final active = details.active;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RawPartsMeterBar(
              child: SizedBox(
                height: grid.lineHeight,
                child: LayoutBuilder(
                  builder: (context, box) {
                    final cells = _cellsOf([
                      for (final part in all) part.share,
                    ], grid.colsIn(box.maxWidth));
                    return Row(
                      children: [
                        for (final (i, count) in cells.indexed)
                          AnimatedOpacity(
                            opacity: active == null || active == i ? 1 : .35,
                            duration: rawReduceMotionOf(context)
                                ? Duration.zero
                                : ink.motion.screen,
                            child: SizedBox(
                              width: grid.cols(count),
                              height: grid.lineHeight * .5,
                              child: ColoredBox(color: colorOf(i)),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
            if (legend)
              for (final (i, part) in all.indexed)
                RawPartsMeterItem(
                  index: i,
                  child: Row(
                    spacing: grid.cellWidth,
                    children: [
                      Text('■', style: TextStyle(color: colorOf(i))),
                      Expanded(child: Text(part.label)),
                      Text(part.valueText, style: ink.dimStyle),
                    ],
                  ),
                ),
          ],
        );
      },
    );
  }

  /// [shares] in whole cells of [cells], none that is something left out.
  static List<int> _cellsOf(List<double> shares, int cells) {
    final counts = [
      for (final share in shares)
        share <= 0 ? 0 : math.max(1, (share * cells).round()),
    ];
    // What rounding gave or took, the longest makes good.
    final longest = counts.indexOf(counts.fold(0, math.max));
    counts[longest] = math.max(
      1,
      counts[longest] + cells - counts.fold(0, (a, b) => a + b),
    );
    return counts;
  }
}

/// A few days' minutes as columns of blocks on one rule, over their names.
class _Days extends StatelessWidget {
  const _Days({
    required this.label,
    required this.names,
    required this.minutes,
    required this.today,
  });

  final String label;
  final List<String> names;
  final List<int> minutes;
  final int today;

  static const _lines = 3;

  @override
  Widget build(BuildContext context) {
    final ink = context.termTheme, grid = context.termGrid, w = context.words;
    final stroke = termStrokeWidth(ink, grid);
    final most = minutes.fold(1, math.max);
    Widget row(List<Widget> cells) => Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [for (final cell in cells) Expanded(child: cell)],
    );
    return Semantics(
      container: true,
      image: true,
      label:
          '$label. ${[for (final (i, name) in names.indexed) '$name ${w.duration(minutes[i])}'].join(w.listSeparator)}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: grid.lines(_lines) - stroke,
            child: row([
              for (final (i, value) in minutes.indexed)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: SizedBox(
                    width: grid.cols(3),
                    // In eighths of a line, as the block characters are.
                    height:
                        (value / most * _lines * 8).round().clamp(
                          1,
                          _lines * 8,
                        ) *
                        grid.lineHeight /
                        8,
                    child: ColoredBox(
                      color: value == 0
                          ? ink.rule
                          : i == today
                          ? ink.accent
                          : ink.accent.withValues(alpha: .55),
                    ),
                  ),
                ),
            ]),
          ),
          SizedBox(
            height: stroke,
            child: ColoredBox(color: ink.rule),
          ),
          row([
            for (final (i, name) in names.indexed)
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  name,
                  softWrap: false,
                  style: i == today ? ink.boldStyle : ink.dimStyle,
                ),
              ),
          ]),
        ],
      ),
    );
  }
}

bool _inPane(BuildContext context) =>
    context.findAncestorWidgetOfExactType<TermPane>() != null;

/// Something without a frame of its own, set on the edge the words of frames
/// have; in a frame it stands there already.
class _OnKeyline extends StatelessWidget {
  const _OnKeyline({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => _inPane(context)
      ? child
      : Padding(
          padding: EdgeInsets.symmetric(horizontal: context.termGrid.cols(2)),
          child: child,
        );
}

/// Names and what they are, in two columns.
class _Terms extends StatelessWidget {
  const _Terms(this.terms);

  final List<(String, String, VoidCallback?)> terms;

  @override
  Widget build(BuildContext context) {
    final ink = context.termTheme, grid = context.termGrid;
    return LayoutBuilder(
      builder: (context, box) {
        final names = grid.cols(grid.colsIn(box.maxWidth * .4));
        // Where a word of a name is wider than that, each stands over its value.
        final over = terms.any(
          (term) =>
              term.$1.split(' ').any((word) => grid.widthOf(word) > names),
        );
        Widget said(String value, VoidCallback? onPressed) => onPressed == null
            ? Text(value)
            : Align(
                alignment: AlignmentDirectional.centerStart,
                child: TermLink(label: Text(value), onPressed: onPressed),
              );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (name, value, onPressed) in terms)
              if (over) ...[
                Text(name, style: ink.dimStyle),
                said(value, onPressed),
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: grid.cellWidth,
                  children: [
                    SizedBox(
                      width: names,
                      child: Text(name, style: ink.dimStyle),
                    ),
                    Expanded(child: said(value, onPressed)),
                  ],
                ),
          ],
        );
      },
    );
  }
}

/// Parts beside each other, each as many whole cells wide as its share of the
/// line. One is heard after the other, and Tab goes through one before it
/// comes to the next.
class _Beside extends StatelessWidget {
  const _Beside(this.parts, {this.shares});

  final List<Widget> parts;

  /// How wide each part is to the others; all alike without it.
  final List<int>? shares;

  static const _gap = 2;

  @override
  Widget build(BuildContext context) {
    final grid = context.termGrid;
    final shares = this.shares ?? List.filled(parts.length, 1);
    final all = shares.reduce((a, b) => a + b);
    return LayoutBuilder(
      builder: (context, box) {
        final cols = grid.colsIn(box.maxWidth) - _gap * (parts.length - 1);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: grid.cols(_gap),
          children: [
            for (final (i, part) in parts.indexed)
              if (i == parts.length - 1)
                Expanded(child: PagePart(child: part))
              else
                SizedBox(
                  width: grid.cols(cols * shares[i] ~/ all),
                  child: PagePart(child: part),
                ),
          ],
        );
      },
    );
  }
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

/// One of Stint's pages: a line with its name and what can be done there, its
/// views under it, then the page itself, no wider than is easy to read and in
/// the middle of a wide window.
class _Page extends StatelessWidget {
  const _Page({
    required this.title,
    this.facts,
    this.back,
    this.acts = const [],
    this.views,
    this.scroll = true,
    this.footer,
    required this.body,
  });

  final String title;
  final String? facts;
  final VoidCallback? back;
  final List<Widget> acts;
  final Widget? views;
  final bool scroll;
  final Widget? footer;
  final Widget body;

  /// The most cells a page takes.
  static const _measure = 132;

  @override
  Widget build(BuildContext context) {
    final grid = context.termGrid, w = context.words;
    return LayoutBuilder(
      builder: (context, box) {
        // Whole cells, so that all frames on it end on one edge.
        // A chat on its own is as wide as its talk, its bar's words too.
        final column = PageColumn.widthOf(context);
        final cols = math.min(
          grid.colsIn(box.maxWidth),
          column == null ? _measure : grid.colsIn(column),
        );
        // The grid counts a cell that is a hair too narrow as a whole one.
        final rest = math.max(0.0, box.maxWidth - grid.cols(cols));
        final left = (rest / 2).floorToDouble();
        final beside = EdgeInsets.only(left: left, right: rest - left);
        final sides = beside + EdgeInsets.symmetric(horizontal: grid.cellWidth);
        final media = MediaQuery.of(context);
        final above = media.viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.only(top: media.padding.top, bottom: above),
          child: MediaQuery(
            data: media.copyWith(
              padding: media.padding.copyWith(
                top: 0,
                bottom: math.max(0, media.padding.bottom - above),
              ),
              viewInsets: EdgeInsets.zero,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TermTopBar(
                  style: TermStyle(padding: WidgetStatePropertyAll(sides)),
                  leading: back == null
                      ? null
                      : _SignKey(
                          _signIn(context, StudioSign.back),
                          label: w.back,
                          onPressed: back,
                        ),
                  title: Text(title),
                  subtitle: stintText(facts),
                  actions: acts,
                ),
                if (views != null)
                  Padding(
                    padding: beside,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: views,
                    ),
                  ),
                Expanded(
                  child: scroll
                      ? StandsAtItsEnd(
                          child: SingleChildScrollView(
                            key: context.scrollKey,
                            padding:
                                beside +
                                EdgeInsets.only(
                                  bottom:
                                      grid.lineHeight + media.padding.bottom,
                                ),
                            child: InsidePage(child: body),
                          ),
                        )
                      : Padding(padding: beside, child: body),
                ),
                if (footer != null)
                  RawToasterKeepClear(
                    child: Padding(
                      // On the line of the page's frames.
                      padding:
                          beside +
                          EdgeInsets.only(
                            bottom: math.max(
                              grid.lineHeight / 2,
                              media.padding.bottom,
                            ),
                          ),
                      child: footer,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A [TermButton] at the start or the end of a line. In a style without brackets
/// it is a block, and the empty cell beside it lies outside the line: the block
/// begins under the words over it.
class _Key extends StatelessWidget {
  const _Key(this.button);

  final Widget button;

  @override
  Widget build(BuildContext context) => context.termTheme.brackets.button.isNone
      ? _WithoutEnds(context.termGrid.cellWidth, child: button)
      : button;
}

/// [child] without a strip [width] wide at both of its ends.
class _WithoutEnds extends SingleChildRenderObjectWidget {
  const _WithoutEnds(this.width, {super.child});

  final double width;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderWithoutEnds(width);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderWithoutEnds renderObject,
  ) => renderObject.width = width;
}

class _RenderWithoutEnds extends RenderShiftedBox {
  _RenderWithoutEnds(this._width) : super(null);

  double _width;
  set width(double value) {
    if (value == _width) return;
    _width = value;
    markNeedsLayout();
  }

  BoxConstraints _inner(BoxConstraints outer) => outer.copyWith(
    minWidth: outer.minWidth + 2 * _width,
    maxWidth: outer.maxWidth + 2 * _width,
  );

  Size _without(BoxConstraints outer, Size size) =>
      outer.constrain(Size(size.width - 2 * _width, size.height));

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.max(0, super.computeMinIntrinsicWidth(height) - 2 * _width);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      math.max(0, super.computeMaxIntrinsicWidth(height) - 2 * _width);

  @override
  double computeMinIntrinsicHeight(double width) =>
      super.computeMinIntrinsicHeight(width + 2 * _width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      super.computeMaxIntrinsicHeight(width + 2 * _width);

  @override
  Size computeDryLayout(BoxConstraints constraints) => switch (child) {
    final child? => _without(
      constraints,
      child.getDryLayout(_inner(constraints)),
    ),
    null => constraints.smallest,
  };

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_inner(constraints), parentUsesSize: true);
    size = _without(constraints, child.size);
    (child.parentData! as BoxParentData).offset = Offset(-_width, 0);
  }
}
