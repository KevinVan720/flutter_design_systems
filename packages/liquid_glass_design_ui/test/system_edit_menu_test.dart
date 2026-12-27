import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// On an iPhone a field shows iOS's own menu, which Flutter fills: with Select at a caret, and there again after Select and Select All, as
// in iOS's own fields.
void main() {
  // What the menu shows each time it comes: a title, or the kind of an entry that names itself.
  late List<List<Map<Object?, Object?>>> shown;
  setUp(() => shown = []);
  List<Object?> last() => [for (final e in shown.last) e['title'] ?? e['type']];

  Future<void> send(WidgetTester t, String method, [Object? with_]) =>
      t.binding.defaultBinaryMessenger.handlePlatformMessage(
        'flutter/platform',
        const JSONMessageCodec().encodeMessage({
          'method': method,
          'args': ?with_,
        }),
        (_) {},
      );

  // Chooses [title] as iOS does: it tells of the choice, and that its menu has gone.
  Future<void> choose(WidgetTester t, String title) async {
    final id = shown.last.singleWhere((e) => e['title'] == title)['id'];
    await send(t, 'ContextMenu.onPerformCustomAction', [0, id]);
    await send(t, 'ContextMenu.onDismissSystemContextMenu');
    await t.pumpAndSettle();
  }

  testWidgets(
    'the menu at a caret offers Select, and what is selected has the menu again',
    (t) async {
      t.platformDispatcher.supportsShowingSystemContextMenu = true;
      addTearDown(t.platformDispatcher.resetSupportsShowingSystemContextMenu);
      final messenger = t.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'ContextMenu.showSystemContextMenu') {
          final items = (call.arguments as Map)['items'] as List;
          shown.add([for (final e in items) (e as Map).cast()]);
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      final text = TextEditingController(text: 'Meet at the station');
      addTearDown(text.dispose);
      await t.pumpWidget(
        wrapWithView: false,
        View(
          view: t.view,
          child: GlassApp(
            home: Align(child: GlassTextField(controller: text)),
          ),
        ),
      );
      final field = t.state<EditableTextState>(find.byType(EditableText));
      field.widget.focusNode.requestFocus();
      await t.pump();
      // A long press puts the caret where it lets go.
      await t.longPress(find.byType(EditableText));
      await t.pumpAndSettle();
      Future<void> caret(int at) async {
        field.hideToolbar();
        field.userUpdateTextEditingValue(
          text.value.copyWith(selection: TextSelection.collapsed(offset: at)),
          SelectionChangedCause.longPress,
        );
        await t.pump();
        field.showToolbar();
        await t.pumpAndSettle();
      }

      await caret(9);
      expect(last(), containsAllInOrder(['Select', 'Select All']));

      await choose(t, 'Select');
      expect(text.selection.textInside(text.text), 'the');
      expect(find.byType(SystemContextMenu), findsOneWidget);
      expect(last(), contains('copy'));
      expect(last(), isNot(contains('Select')));

      await caret(2);
      await choose(t, 'Select All');
      expect(text.selection.textInside(text.text), text.text);
      expect(find.byType(SystemContextMenu), findsOneWidget);
      expect(last(), contains('copy'));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
