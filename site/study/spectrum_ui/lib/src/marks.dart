part of '../stint_spectrum.dart';

/// Each teammate's two hues: the tint of the picture, and the colour in a bar.
const _hues = <String, (SpectrumHue, SpectrumHue)>{
  'maya': (SpectrumHue.seafoam, SpectrumHue.purple),
  'sam': (SpectrumHue.orange, SpectrumHue.indigo),
  'noor': (SpectrumHue.purple, SpectrumHue.orange),
  'inez': (SpectrumHue.cyan, SpectrumHue.magenta),
  'leo': (SpectrumHue.pink, SpectrumHue.turquoise),
  'quill': (SpectrumHue.indigo, SpectrumHue.blue),
  'tally': (SpectrumHue.turquoise, SpectrumHue.green),
  'pin': (SpectrumHue.magenta, SpectrumHue.fuchsia),
};

/// Spectrum's order for the parts of a chart.
const _inOrder = [
  SpectrumHue.turquoise,
  SpectrumHue.indigo,
  SpectrumHue.orange,
  SpectrumHue.magenta,
  SpectrumHue.purple,
  SpectrumHue.blue,
  SpectrumHue.green,
];

const _agentIcons = <String, SpectrumIconData>{
  'quill': SpectrumIcons.edit,
  'tally': SpectrumIcons.chartBarVert,
  'pin': SpectrumIcons.pinOn,
};

const _projectIcons = [
  SpectrumIcons.layout,
  SpectrumIcons.tutorials,
  SpectrumIcons.shapes,
  SpectrumIcons.location,
  SpectrumIcons.print,
];

/// The signs a new project can have.
const _newProjectIcons = [
  SpectrumIcons.discover,
  SpectrumIcons.camera,
  SpectrumIcons.color,
  SpectrumIcons.promote,
  SpectrumIcons.briefcase,
  SpectrumIcons.building,
  SpectrumIcons.lightbulb,
  SpectrumIcons.ribbon,
];

SpectrumIconData _projectIcon(BuildContext context, String project) =>
    switch (context.crew.signOf(project)) {
      (:final sign, hue: _)? => _newProjectIcons[sign],
      null =>
        _projectIcons[math.max(
          0,
          everyProject.indexWhere((p) => p.id == project),
        )],
    };

/// A teammate's picture: a person's initials, an agent's sign, each on a tint
/// of its own.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36});

  final String who;
  final double size;

  @override
  Widget build(BuildContext context) {
    final name = context.crew.c.personName(who), icon = _agentIcons[who];
    return SpectrumAvatar(
      size: size,
      semanticLabel: name,
      hue: _hues[who]?.$1,
      initials: icon == null
          ? initialsOf(context.words.avatarName(name))
          : null,
      child: icon == null
          ? null
          : Center(
              child: SpectrumIcon(
                icon,
                size: size * .55,
                color: context.colors.gray[1000],
                applyTextScaling: false,
              ),
            ),
    );
  }
}

/// A tool: a sign for its words, which stand beside it under a pointer.
class _Tool extends StatelessWidget {
  const _Tool(
    this.icon, {
    required this.label,
    required this.onPressed,
    this.hint,
    this.small = false,
  });

  final SpectrumIconData icon;
  final String label;
  final String? hint;
  final VoidCallback? onPressed;
  final bool small;

  @override
  Widget build(BuildContext context) => SpectrumTooltip(
    message: hint ?? label,
    wait: const Duration(milliseconds: 600),
    child: SpectrumActionButton.icon(
      icon: SpectrumIcon(icon),
      semanticLabel: label,
      quiet: true,
      size: small ? SpectrumSize.s : SpectrumSize.m,
      onPressed: onPressed,
    ),
  );
}

/// Names and what they are, two beside each other where they have room.
class _Terms extends StatelessWidget {
  const _Terms(this.terms);

  final List<(String, String, VoidCallback?)> terms;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        for (final (name, value, onPressed) in terms)
          SizedBox(
            width: largeText(context)
                ? box.maxWidth
                : ((box.maxWidth - 16) / 2).floorToDouble(),
            child: SpectrumLabeledValue(
              labelText: name,
              child: onPressed == null
                  ? Text(value)
                  : SpectrumLink(onPressed: onPressed, child: Text(value)),
            ),
          ),
      ],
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

/// Whether a row stands in the frame of a list.
class _InList extends InheritedWidget {
  const _InList({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InList>() != null;

  @override
  bool updateShouldNotify(_InList oldWidget) => false;
}

/// A quiet line that unfolds what is under it.
class _Fold extends StatelessWidget {
  const _Fold(this.label, {required this.open, required this.onPressed});

  final String label;
  final bool open;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      expanded: open,
      child: RawButton(
        onPressed: onPressed,
        semanticLabel: label,
        excludeSemantics: true,
        builder: (context, states, _) {
          final c = context.colors, style = context.type.ui.s;
          final active =
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed);
          final ink = active ? c.body : c.subdued;
          return SpectrumSurface(
            face: SpectrumFace(
              radius: 4,
              focus: states.contains(WidgetState.focused),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 24),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  Flexible(
                    child: Text(label, style: style.copyWith(color: ink)),
                  ),
                  SpectrumIcon(
                    open
                        ? SpectrumIcons.chevronDown
                        : SpectrumIcons.chevronRight,
                    size: 14,
                    color: ink,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
}
