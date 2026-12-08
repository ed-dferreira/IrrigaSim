import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:irrigasim/features/irrigacao_sulcos/views/project_screen.dart';

void main() {
  testWidgets('probe comprimento sync', (tester) async {
    tester.view.physicalSize = const Size(1100, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: ProjectScreen())),
    );
    await tester.pumpAndSettle();
    // fields order on area step: comprimentoMaximo, area, espacamento,
    // desnivel, distanciaHorizontal, then SulcoStep comprimento...
    final tfs = find.byType(TextFormField).evaluate().toList();
    for (var i = 0; i < tfs.length; i++) {
      final w = tfs[i].widget as TextFormField;
      // ignore: avoid_print
      print('TF $i key=${w.key} initial=${w.initialValue}');
    }
    // first is comprimentoMaximo
    await tester.enterText(find.byType(TextFormField).at(0), '300');
    await tester.pumpAndSettle();
    final avaliar = find.text('Avaliar candidatos pela eficiência');
    await tester.ensureVisible(avaliar);
    await tester.pumpAndSettle();
    await tester.tap(avaliar);
    await tester.pumpAndSettle();
    final tfs2 = find.byType(TextFormField).evaluate().toList();
    for (var i = 0; i < tfs2.length; i++) {
      final w = tfs2[i].widget as TextFormField;
      // ignore: avoid_print
      print('AFTER TF $i key=${w.key} initial=${w.initialValue}');
    }
    // find EditableTexts and their text
    final eds = find.byType(EditableText).evaluate().toList();
    for (var i = 0; i < eds.length; i++) {
      final e = eds[i].widget as EditableText;
      // ignore: avoid_print
      print('ED $i text=${e.controller.text}');
    }
  });
}
