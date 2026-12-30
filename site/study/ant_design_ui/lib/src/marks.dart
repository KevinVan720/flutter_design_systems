part of '../stint_ant_design.dart';

/// Each teammate's colour. People have those of Ant Design's own examples of an
/// avatar, the agents some of its palette.
const _tints = <String, Color>{
  'maya': Color(0xFFF56A00),
  'sam': Color(0xFF7265E6),
  'noor': Color(0xFFFFBF00),
  'inez': Color(0xFF00A2AE),
  'leo': Color(0xFF87D068),
  'quill': Color(0xFF1677FF),
  'tally': Color(0xFF13C2C2),
  'pin': Color(0xFFEB2F96),
};

const _agentIcons = <String, AntIconData>{
  'quill': AntIcons.editOutlined,
  'tally': AntIcons.barChartOutlined,
  'pin': AntIcons.pushpinOutlined,
};

const _projectIcons = [
  AntIcons.layoutOutlined,
  AntIcons.readOutlined,
  AntIcons.toolOutlined,
  AntIcons.environmentOutlined,
  AntIcons.printerOutlined,
];

/// The signs a new project can have.
const _newProjectIcons = [
  AntIcons.compassOutlined,
  AntIcons.cameraOutlined,
  AntIcons.bgColorsOutlined,
  AntIcons.notificationOutlined,
  AntIcons.shoppingOutlined,
  AntIcons.bankOutlined,
  AntIcons.bulbOutlined,
  AntIcons.trophyOutlined,
];

AntIconData _projectIcon(BuildContext context, String project) =>
    switch (context.crew.signOf(project)) {
      (:final sign, hue: _)? => _newProjectIcons[sign],
      null =>
        _projectIcons[math.max(
          0,
          everyProject.indexWhere((p) => p.id == project),
        )],
    };

/// A teammate's picture: a person's initials in a circle, an agent's sign in a
/// square.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 32});

  final String who;
  final double size;

  @override
  Widget build(BuildContext context) {
    final name = context.crew.c.personName(who), icon = _agentIcons[who];
    return AntAvatar(
      dimension: size,
      square: icon != null,
      semanticLabel: name,
      initials: icon == null
          ? initialsOf(context.words.avatarName(name))
          : null,
      icon: icon == null ? null : AntIcon(icon),
      style: AntStyle(
        backgroundColor: WidgetStatePropertyAll(_tints[who]),
        foregroundColor: WidgetStatePropertyAll(
          icon == null
              ? lettersOn(_tints[who]!, dark: const Color(0xE0000000))
              : const Color(0xFFFFFFFF),
        ),
      ),
    );
  }
}

/// A sign for its words, which stand beside it under a pointer.
class _Tool extends StatelessWidget {
  const _Tool(
    this.icon, {
    required this.label,
    required this.onPressed,
    this.hint,
    this.small = false,
  });

  final AntIconData icon;
  final String label;
  final String? hint;
  final VoidCallback? onPressed;
  final bool small;

  @override
  Widget build(BuildContext context) => AntTooltip(
    message: hint ?? label,
    child: AntButton.icon(
      icon: AntIcon(icon),
      semanticLabel: label,
      type: AntButtonType.text,
      size: small ? AntSize.small : AntSize.middle,
      onPressed: onPressed,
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
          final c = context.colors, quiet = context.kit.text(context).quiet;
          final active =
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed);
          final ink = active ? c.text : quiet.color!;
          return AntSurface(
            face: AntFace(
              radius: context.look.corners.sm,
              focus: states.contains(WidgetState.focused),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 24),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Flexible(
                    child: Text(label, style: quiet.copyWith(color: ink)),
                  ),
                  AntIcon(
                    open ? AntIcons.downOutlined : AntIcons.rightOutlined,
                    size: 10,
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

/// Marks what stands in a bubble, which is as wide as what it holds.
class _InBubble extends InheritedWidget {
  const _InBubble({required super.child});

  @override
  bool updateShouldNotify(_InBubble oldWidget) => false;
}

/// Rows that come and go, across the page or, in a bubble, as wide as the widest.
class _Rows extends StatelessWidget {
  const _Rows({required this.rows});

  final Widget rows;

  @override
  Widget build(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InBubble>() == null
      ? rows
      : IntrinsicWidth(child: rows);
}

/// What somebody else says, in a bubble beside their picture.
class _Said extends StatelessWidget {
  const _Said(this.line);

  final MessageLine line;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, text = kit.text(context);
    final crew = context.crew, m = line.message, phone = context.isPhone;
    final corner = context.look.corners.lg;
    return Padding(
      padding: EdgeInsets.only(top: line.follows ? 8 : 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: phone ? 8 : 12,
        children: [
          SizedBox(
            width: 32,
            child: line.follows ? null : kit.face(context, m.who, size: 32),
          ),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                if (!line.follows)
                  Text(
                    [
                      crew.shortName(m.who),
                      crew.stamp(m.at),
                    ].join(context.words.dot),
                    style: text.small,
                  ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    // As a bubble of the package has it, on a phone too.
                    color: context.look.desktop.colors.fillSecondary,
                    borderRadius: BorderRadius.circular(corner),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: phone ? 12 : 16,
                      vertical: 12,
                    ),
                    child: _InBubble(child: MessageBody(m)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
