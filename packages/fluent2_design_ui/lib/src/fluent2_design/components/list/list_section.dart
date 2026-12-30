import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../theme.dart';
import 'list.dart';
import '../../styled.dart';
import '../../parts/words.dart';

/// A section of a page with a heading and rows, and optional tabs between them.
///
/// ```dart
/// Fluent2ListSection(title: Text('Recent files'), aside: Text('12'), action: Fluent2SectionHeader.link('See all', onPressed: openFiles), rows: [Fluent2ListItem(icon: Fluent2Icon(Fluent2Icons.document), title: Text('Q3 plan.docx'), onTap: open)])
/// ```
class Fluent2ListSection extends StatelessWidget {
  /// A section with [title] and [rows].
  const Fluent2ListSection({
    required this.title,
    required this.rows,
    this.aside,
    this.action,
    this.selector,
    this.footer,
    this.asCard = true,
    this.dividers = true,
    this.style,
    super.key,
  });

  /// The heading.
  final Widget title;

  /// The rows, in order.
  final List<Widget> rows;

  /// A count or a short note after the title.
  final Widget? aside;

  /// A button or a link at the end of the title, such as
  /// [Fluent2SectionHeader.link].
  final Widget? action;

  /// Shown between the heading and the rows, such as tabs.
  final Widget? selector;

  /// A small text below the rows.
  final Widget? footer;

  /// Whether the rows are on a card.
  final bool asCard;

  /// Whether there are lines between the rows.
  final bool dividers;

  /// Its style, over [Fluent2ComponentThemes.listGroup], around the whole component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.listGroup],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final selector = this.selector;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      // The head, the selector and the card share the section's keylines
      // (the keyline check; the card's rows hold their own).
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Fluent2SectionHeader(title, aside: aside, action: action),
          if (selector != null) ...[
            Align(alignment: AlignmentDirectional.centerStart, child: selector),
            const SizedBox(height: Fluent2Spacing.s),
          ],
          Fluent2ListGroup(
            footer: footer,
            asCard: asCard,
            dividers: dividers,
            children: rows,
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(fluent2WidgetProperty('title', title))
      ..add(fluent2WidgetProperty('aside', aside, defaultValue: null))
      ..add(fluent2WidgetProperty('footer', footer, defaultValue: null))
      ..add(FlagProperty('asCard', value: asCard, ifFalse: 'asCard: false'))
      ..add(
        FlagProperty('dividers', value: dividers, ifFalse: 'dividers: false'),
      );
  }
}
