import 'package:flutter/widgets.dart';

import 'icons/icons.dart';
import 'parts/action_sheet.dart';
import 'parts/button.dart';
import 'parts/common.dart';
import 'parts/drawer.dart';
import 'parts/dropdown.dart';
import 'parts/modal.dart';
import 'parts/picker.dart';
import 'parts/popup.dart';
import 'surface/face.dart';
import 'surface/surface.dart';
import 'theme/shape.dart';
import 'theme/theme.dart';

// Not exported.

/// What an app on the web draws once before it is needed: each kind of piece
/// that opens over a page, on its way in and where it comes to stand.
final List<WidgetBuilder> antDrawnAhead = [
  for (var i = 0; i < _onPhone.length; i++)
    (context) => ExcludeFocus(
      child: AntTheme.of(context).isMobile
          ? _onPhone[i]
          : i < _onComputer.length
          ? _onComputer[i]
          : const SizedBox.shrink(),
    ),
];

/// What it draws right on the window, too faint to be seen: a page that begins to
/// darken, and what stands between the round corners of a piece over it.
final List<WidgetBuilder> antDrawnOnWindow = [
  (_) => const ColoredBox(color: _faint, child: SizedBox.expand()),
  (_) => const _Between(shift: 0.4),
  (_) => const _Between(shift: 0),
];

const Color _faint = Color(0x01808080);

void _none() {}

const Widget _words = Text('08');

const List<Widget> _onComputer = [
  _Coming(
    scale: Offset(1, 0.9),
    child: SizedBox(width: 180, child: _Menu()),
  ),
  _Coming(scale: Offset(0.7, 0.7), child: _Modal()),
  _Coming(stands: true, child: _Modal()),
  _Coming(shift: Offset(120.4, 0), place: Alignment.topRight, child: _Side()),
  _Coming(child: _Message()),
];

const List<Widget> _onPhone = [
  _Coming(
    shift: Offset(0, 120.4),
    place: Alignment.bottomCenter,
    child: _Actions(),
  ),
  _Coming(stands: true, place: Alignment.bottomCenter, child: _Actions()),
  _Coming(scale: Offset(0.93, 0.93), child: _Question()),
  _Coming(stands: true, child: _Question()),
  _Coming(
    shift: Offset(0, 60.4),
    place: Alignment.bottomCenter,
    child: _Popup(),
  ),
  _Coming(
    shift: Offset(0, 60.4),
    place: Alignment.bottomCenter,
    child: _Wheels(),
  ),
  _Coming(stands: true, place: Alignment.bottomCenter, child: _Wheels()),
  _Coming(child: _Message()),
];

// A piece on its way in.
class _Coming extends StatelessWidget {
  const _Coming({
    this.shift = Offset.zero,
    this.scale = const Offset(1, 1),
    this.stands = false,
    this.place = Alignment.center,
    required this.child,
  });

  final Offset shift, scale;
  // Whether it has come, and the page behind it is dark.
  final bool stands;
  final Alignment place;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = AntTheme.of(context).colors.mask;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: dark.withValues(alpha: dark.a * (stands ? 1 : 0.5))),
        Align(
          alignment: place,
          child: Transform.translate(
            offset: shift,
            child: Transform.scale(
              scaleX: scale.dx,
              scaleY: scale.dy,
              child: stands ? child : Opacity(opacity: 0.9, child: child),
            ),
          ),
        ),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions();

  @override
  Widget build(BuildContext context) => const AntActionSheet(
    extra: _words,
    actions: [
      AntAction('08', description: '08', onPressed: _none),
      AntAction('08', onPressed: null),
      AntAction('08', danger: true, onPressed: _none),
    ],
    onCancel: _none,
  );
}

class _Popup extends StatelessWidget {
  const _Popup();

  @override
  Widget build(BuildContext context) => const AntPopup(
    onClose: _none,
    child: SizedBox(
      height: 160,
      width: double.infinity,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: AntButton(
          type: AntButtonType.primary,
          block: true,
          onPressed: _none,
          child: _words,
        ),
      ),
    ),
  );
}

class _Menu extends StatelessWidget {
  const _Menu();

  @override
  Widget build(BuildContext context) {
    final theme = AntTheme.of(context);
    return AntSurface(
      face: AntFace(
        fill: theme.colors.elevated,
        radius: theme.corners.lg,
        shadows: AntElevation.floating.shadows(isDark: theme.colors.isDark),
      ),
      child: const Padding(
        padding: EdgeInsets.all(4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AntRow(
              leading: AntIcon(AntIcons.editOutlined),
              label: _words,
              states: {WidgetState.hovered},
            ),
            AntMenuLine(),
            AntRow(label: _words, states: {}),
          ],
        ),
      ),
    );
  }
}

class _Modal extends StatelessWidget {
  const _Modal();

  @override
  Widget build(BuildContext context) => const AntModal(
    title: _words,
    actions: [
      AntButton(onPressed: _none, child: _words),
      AntButton(type: AntButtonType.primary, onPressed: _none, child: _words),
    ],
    child: _words,
  );
}

class _Side extends StatelessWidget {
  const _Side();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 378,
    height: MediaQuery.sizeOf(context).height,
    child: const AntDrawer(
      title: _words,
      extra: AntButton(
        type: AntButtonType.primary,
        onPressed: _none,
        child: _words,
      ),
      footer: _words,
      onClose: _none,
      child: _words,
    ),
  );
}

class _Wheels extends StatelessWidget {
  const _Wheels();

  @override
  Widget build(BuildContext context) => AntPickerPanel(
    columnsAt: (_) => [
      AntPickerColumn(itemCount: 5, itemLabel: (_) => '08'),
      AntPickerColumn(itemCount: 5, itemLabel: (_) => '08'),
    ],
    initial: const [2, 2],
    title: _words,
    semanticLabel: null,
    onCancel: _none,
    onConfirm: (_) {},
  );
}

// Rows from side to side between round corners, as a phone's dialog has them.
class _Question extends StatelessWidget {
  const _Question();

  @override
  Widget build(BuildContext context) {
    final theme = AntTheme.of(context);
    final c = theme.colors;
    final row = ColoredBox(
      color: c.container,
      child: Text('08' * 40, maxLines: 1, style: theme.textTheme.large),
    );
    return SizedBox(
      width: 300,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            row,
            AntHairline(color: c.border),
            row,
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message();

  @override
  Widget build(BuildContext context) {
    final theme = AntTheme.of(context);
    final c = theme.colors;
    return AntSurface(
      face: AntFace(
        fill: c.elevated,
        radius: theme.corners.lg,
        shadows: AntElevation.floating.shadows(isDark: c.isDark),
      ),
      child: const Padding(
        padding: EdgeInsets.all(12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [AntIcon(AntIcons.checkCircleFilled), _words],
        ),
      ),
    );
  }
}

// A picture, a ground, a line and words cut by round corners, and a control.
class _Between extends StatelessWidget {
  const _Between({required this.shift});

  // Between two pixels, as on its way, or on them.
  final double shift;

  @override
  Widget build(BuildContext context) {
    final type = AntTheme.of(context).textTheme;
    final cut = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Opacity(
          opacity: 1 / 255,
          child: ColoredBox(color: Color(0xFF808080), child: _words),
        ),
        ColoredBox(
          color: _faint,
          child: Text(
            '08' * 200,
            maxLines: 1,
            softWrap: false,
            style: type.large.copyWith(color: _faint),
          ),
        ),
        const Center(
          child: AntSurface(
            face: AntFace(fill: _faint, line: _faint, radius: 6),
            child: SizedBox(width: 80, height: 32),
          ),
        ),
        const Center(
          child: AntSurface(
            face: AntFace(line: _faint, radius: 4),
            child: SizedBox(width: 80, height: 32),
          ),
        ),
        const Opacity(
          opacity: 1 / 255,
          child: ColoredBox(color: Color(0xFF808080), child: _words),
        ),
      ],
    );
    return Transform.translate(
      offset: Offset(0, shift),
      child: Stack(
        fit: StackFit.expand,
        children: [
          for (final (at, corners) in const [
            (
              Alignment.bottomCenter,
              BorderRadius.vertical(top: Radius.circular(8)),
            ),
            (Alignment.center, BorderRadius.all(Radius.circular(8))),
          ])
            Align(
              alignment: at,
              child: ClipRRect(borderRadius: corners, child: cut),
            ),
        ],
      ),
    );
  }
}
