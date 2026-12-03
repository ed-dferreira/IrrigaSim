import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:irrigasim/features/irrigacao_sulcos/views/project_screen.dart';

void main() {
  testWidgets('probe cultura focus', (tester) async {
    tester.view.physicalSize = const Size(1100, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: ProjectScreen())),
    );
    await tester.pumpAndSettle();
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text('Próximo'));
      await tester.pumpAndSettle();
    }
    final tfs = find.byType(TextFormField).evaluate().toList();
    for (final e in tfs) {
      final w = e.widget as TextFormField;
      // ignore: avoid_print
      print('BEFORE key=${w.key} initial=${w.initialValue}');
    }
    final kcField = find.byType(TextFormField).at(1);
    await tester.tap(kcField);
    await tester.pumpAndSettle();
    await tester.enterText(kcField, '1.5');
    await tester.pumpAndSettle();
    final tfs2 = find.byType(TextFormField).evaluate().toList();
    for (final e in tfs2) {
      final w = e.widget as TextFormField;
      // ignore: avoid_print
      print('AFTER key=${w.key} initial=${w.initialValue}');
    }
    final ed = tester.widget<EditableText>(find.byType(EditableText).at(1));
    // ignore: avoid_print
    print('AFTER focus=${ed.focusNode.hasFocus} text=${ed.controller.text}');
  });
}
