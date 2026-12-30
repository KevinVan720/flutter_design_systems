import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawWrap;

import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A picture, a title and a text for an empty page, such as a search without
/// results or something that couldn't be loaded.
///
/// ```dart
/// SpectrumIllustratedMessage(
///   illustration: const SpectrumIllustration(SpectrumIllustrations.document),
///   title: const Text('No invoices yet'),
///   message: const Text('They come here once the first hours are sent.'),
///   actions: [
///     SpectrumButton(onPressed: create, child: const Text('New invoice')),
///   ],
/// )
/// ```
///
/// {@category Feedback}
class SpectrumIllustratedMessage extends StatelessWidget {
  /// A message with [title].
  const SpectrumIllustratedMessage({
    super.key,
    required this.title,
    this.message,
    this.illustration,
    this.actions = const [],
    this.size = SpectrumSize.m,
    this.direction = Axis.vertical,
    this.style,
  });

  /// The title.
  final Widget title;

  /// A short text under the title.
  final Widget? message;

  /// The picture, usually a [SpectrumIllustration], which gets its size from
  /// the message.
  final Widget? illustration;

  /// Buttons under the text.
  final List<Widget> actions;

  /// The size.
  final SpectrumSize size;

  /// Whether the picture is above the texts or before them.
  final Axis direction;

  /// Its style, over [SpectrumThemeData.illustratedMessageStyle].
  /// `foregroundColor` and `textStyle` change only the title.
  ///
  /// Uses only these, `iconColor` and `iconSize` for the picture, and
  /// `padding`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(
      context,
      [style, SpectrumTheme.of(context).illustratedMessageStyle],
      const {},
      size: size,
    );
    final c = part.colors;
    final small = size.index <= SpectrumSize.s.index;
    final large = size.index >= SpectrumSize.l.index;
    final down = direction == Axis.vertical;
    final align = down ? TextAlign.center : TextAlign.start;
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: down
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: DefaultTextStyle(
            style: part.text(
              small
                  ? part.type.title.m
                  : large
                  ? part.type.title.xxl
                  : part.type.title.xl,
              part.ink(c.heading),
            ),
            textAlign: align,
            child: title,
          ),
        ),
        if (message case final more?) ...[
          SizedBox(height: part.px(4)),
          DefaultTextStyle(
            style: (small ? part.type.body.xs : part.type.body.s).copyWith(
              color: c.body,
            ),
            textAlign: align,
            child: more,
          ),
        ],
        if (actions.isNotEmpty) ...[
          const SizedBox(height: 16),
          RawWrap(
            alignment: down ? WrapAlignment.center : WrapAlignment.start,
            spacing: 12,
            runSpacing: 12,
            children: actions,
          ),
        ],
      ],
    );
    final picture = switch (illustration) {
      final own? => IconTheme.merge(
        data: IconThemeData(
          size:
              part.look.iconSize ??
              part.px(
                small
                    ? 48
                    : large
                    ? 160
                    : 96,
              ),
          color: part.iconInk(c.body),
        ),
        child: own,
      ),
      null => null,
    };
    // A node of its own: heard with what is round it, its words would change
    // the group that holds them, and on the web a search field in that group
    // would lose the keyboard as they come.
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: part.px(down ? 380 : 528)),
          child: Padding(
            padding: part.padding(EdgeInsets.zero),
            child: down
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (picture != null) ...[
                        picture,
                        SizedBox(height: part.px(large ? 8 : 12)),
                      ],
                      words,
                    ],
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (picture != null) ...[
                        picture,
                        SizedBox(width: part.px(12)),
                      ],
                      Flexible(child: words),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('actions', actions.length))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
