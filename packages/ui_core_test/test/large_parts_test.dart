// The large parts' tests on parts drawn as plainly as they can be: a design
// system that adds nothing passes every one of them.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/large_parts.dart';

Color _ink(BuildContext context) => DefaultTextStyle.of(context).style.color!;

Color _ground(BuildContext context) => _ink(context).computeLuminance() > .5
    ? const Color(0xFF202020)
    : const Color(0xFFF0F0F0);

// The knob is a box as high as the track, the place at its end another.
Widget _track(BuildContext context, RawConfirmDetails details) {
  final ink = _ink(context);
  final near = details.progress < .5;
  Widget box(double along, Color color) => Align(
    alignment: AlignmentDirectional(along, 0),
    child: SizedBox.square(dimension: 56, child: ColoredBox(color: color)),
  );
  return ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 56),
    child: ColoredBox(
      color: _ground(context),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _Filling(
                details.progress,
                ink.withValues(alpha: .15),
                Directionality.of(context),
                knob: 56,
              ),
            ),
          ),
          Padding(
            // Up to the end the knob is not at.
            padding: EdgeInsetsDirectional.only(
              start: near ? 60 : 8,
              end: near && !details.isArmed ? 8 : 60,
              top: 8,
              bottom: 8,
            ),
            child: Center(
              heightFactor: 1,
              child: Text(
                details.label,
                textAlign: TextAlign.center,
                // The test's letters are as wide as they are tall.
                style: const TextStyle(fontSize: 9),
              ),
            ),
          ),
          if (details.isArmed)
            Positioned.fill(child: box(1, ink.withValues(alpha: .3))),
          Positioned.fill(child: box(details.progress * 2 - 1, ink)),
        ],
      ),
    ),
  );
}

Widget _filling(BuildContext context, RawConfirmDetails details) => CustomPaint(
  painter: _Filling(
    details.progress,
    _ink(context).withValues(alpha: .3),
    Directionality.of(context),
  ),
  child: Padding(
    padding: const EdgeInsets.all(12),
    // Both labels, so that its height stays.
    child: IndexedStack(
      alignment: Alignment.center,
      children: [
        Text(details.label, textAlign: TextAlign.center),
        const Text('Hold to delete'),
      ],
    ),
  ),
);

class _Filling extends CustomPainter {
  const _Filling(this.progress, this.color, this.direction, {this.knob = 0});

  final double progress;
  final Color color;
  final TextDirection direction;
  // How wide the knob is that goes over what is filled: it is filled to its far
  // side.
  final double knob;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final width = knob + (size.width - knob) * progress;
    canvas.drawRect(
      Rect.fromLTWH(
        direction == TextDirection.ltr ? 0 : size.width - width,
        0,
        width,
        size.height,
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_Filling old) => old.progress != progress;
}

Widget _field(
  TextEditingController controller,
  String? suggestion, {
  int? maxLines = 1,
}) => Builder(
  builder: (context) => RawTextField(
    controller: controller,
    maxLines: maxLines,
    style: DefaultTextStyle.of(context).style,
    cursorColor: _ink(context),
    suggestion: suggestion,
    suggestionStyle: TextStyle(color: _ink(context).withValues(alpha: .6)),
    suggestionButtonBuilder: (context, take) => RawButton(
      onPressed: take,
      builder: (context, states, _) => SizedBox.square(
        dimension: 20,
        child: ColoredBox(color: _ink(context)),
      ),
    ),
  ),
);

Widget _viewer(
  BuildContext context,
  RawImageViewerDetails details,
  Widget pictures,
) {
  final words = RawWidgetsLocalizations.of(context);
  Widget button(String label, VoidCallback? onPressed) => RawButton(
    onPressed: onPressed,
    semanticLabel: label,
    builder: (context, states, _) => const SizedBox.square(
      dimension: 48,
      child: ColoredBox(color: Color(0xFFFFFFFF)),
    ),
  );
  return DefaultTextStyle(
    style: const TextStyle(color: Color(0xFFFFFFFF)),
    child: Stack(
      children: [
        Positioned.fill(
          child: FadeTransition(
            opacity: details.presence,
            child: const ColoredBox(color: Color(0xFF000000)),
          ),
        ),
        pictures,
        if (details.showsControls) ...[
          Align(
            alignment: AlignmentDirectional.topStart,
            child: button(words.closeButtonLabel, details.close),
          ),
          if (details.hasMouse) ...[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: button(words.previousImageTooltip, details.previous),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: button(words.nextImageTooltip, details.next),
            ),
          ],
          Align(
            alignment: Alignment.bottomCenter,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(details.image.title ?? ''),
                Text(words.positionLabel(details.index + 1, details.count)),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}

// Small enough for a word of the test's wide letters in half a phone.
const _small = TextStyle(fontSize: 9);

void main() => testLargeParts(
  LargeParts(
    app: (child, {required brightness, required locale}) {
      final dark = brightness == Brightness.dark;
      return WidgetsApp(
        color: const Color(0xFF000000),
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        localizationsDelegates: const [
          RawWidgetsLocalizations.delegate,
          RawWidgetsLocalizations.widgetsDelegate,
        ],
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: child,
        builder: (context, child) => ColoredBox(
          color: dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
          child: DefaultTextStyle(
            style: TextStyle(
              fontSize: 14,
              color: dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
            ),
            child: child!,
          ),
        ),
      );
    },
    slideToConfirm: (label, onConfirm) => RawSlideToConfirm(
      label: label,
      onConfirm: onConfirm,
      thumbExtent: 56,
      builder: _track,
    ),
    holdToConfirm: (label, onConfirm) =>
        RawHoldToConfirm(label: label, onConfirm: onConfirm, builder: _filling),
    mentions: (triggers, child) => RawMentions(
      triggers: triggers,
      headerBuilder: (context, label) => Text(label),
      surfaceBuilder: (context, list) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 280),
        child: ColoredBox(color: _ground(context), child: list),
      ),
      optionBuilder: (context, option, states) => Padding(
        padding: const EdgeInsets.all(8),
        child: Text(
          option.title,
          style: TextStyle(
            decoration: states.contains(WidgetState.focused)
                ? TextDecoration.underline
                : null,
          ),
        ),
      ),
      pieceStyle: (mention) => const TextStyle(color: Color(0xFF3060C0)),
      child: child,
    ),
    thumbnail: (images, index) => Builder(
      builder: (context) => RawThumbnail(
        images: images,
        index: index,
        onPressed: () => Navigator.of(context).push(
          RawImageViewerRoute(
            images: images,
            initialIndex: index,
            paddingOf: (context, size) => const EdgeInsets.all(56),
            layoutBuilder: _viewer,
          ),
        ),
        builder: (context, states, picture) => picture,
      ),
    ),
    board: (columns, onMove, canMove, itemBuilder) => RawBoard<String>(
      columns: columns,
      labelOf: (item) => item,
      itemBuilder: (context, item, details) => ColoredBox(
        color: _ground(context),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: itemBuilder(context, item),
        ),
      ),
      columnBuilder: (context, details, cards) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(details.column.label)),
              Text(
                RawWidgetsLocalizations.of(context)
                    .formatDecimal(details.count),
              ),
              ?details.column.trailing,
            ],
          ),
          Expanded(child: cards),
        ],
      ),
      onMove: onMove,
      canMove: canMove,
    ),
    textField: (label, controller, suggestion) =>
        _field(controller, suggestion),
    textArea: (label, controller, suggestion) =>
        _field(controller, suggestion, maxLines: null),
    composer: (controller, suggestion) => Row(
      children: [Expanded(child: _field(controller, suggestion, maxLines: 4))],
    ),
    dataTable: (controller, detailBuilder) => RawDataTable<String>(
      controller: controller,
      selectable: false,
      headerRowBuilder: (context, cells) => Row(
        children: [
          const SizedBox(width: 40),
          for (final cell in cells) Expanded(child: cell),
        ],
      ),
      headerBuilder: (context, column, sort, states) =>
          Text(column.label, style: _small),
      cellBuilder: (context, row, column) =>
          Text(column.id == 'name' ? row : '40', style: _small),
      rowBuilder: (context, details, cells) => Row(
        children: [
          if (details.toggleExpanded case final toggle?)
            RawButton(
              onPressed: toggle,
              semanticLabel: details.row,
              builder: (context, states, _) => SizedBox.square(
                dimension: 40,
                child: Center(child: Text(details.isExpanded ? 'v' : '>')),
              ),
            )
          else
            const SizedBox(width: 40),
          for (final cell in cells) Expanded(child: cell),
        ],
      ),
      detailBuilder: detailBuilder,
    ),
    meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
        RawPartsMeter(
          parts: parts,
          total: total,
          freeLabel: freeLabel,
          formatValue: formatValue,
          onActivePartChanged: onActivePartChanged,
          semanticLabel: 'Storage',
          builder: (context, details) {
            final ink = _ink(context);
            final all = [...details.parts, ?details.free];
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RawPartsMeterBar(
                  child: SizedBox(
                    height: 24,
                    child: Row(
                      children: [
                        for (final (i, part) in all.indexed)
                          Expanded(
                            flex: (part.share * 1000).round(),
                            child: ColoredBox(
                              color: ink.withValues(alpha: 1 - i * .25),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                for (final (i, part) in all.indexed)
                  RawPartsMeterItem(
                    index: i,
                    child: Wrap(
                      spacing: 8,
                      children: [Text(part.label), Text(part.valueText)],
                    ),
                  ),
              ],
            );
          },
        ),
  ),
);
