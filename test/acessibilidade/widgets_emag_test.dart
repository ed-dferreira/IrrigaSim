import 'dart:ui' show Tristate;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:irrigasim/app/theme/app_theme.dart';
import 'package:irrigasim/core/widgets/app_text_field.dart';
import 'package:irrigasim/core/widgets/custom_chip.dart';
import 'package:irrigasim/core/widgets/empty_state.dart';
import 'package:irrigasim/core/widgets/error_widget.dart';
import 'package:irrigasim/core/widgets/loading_widget.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  bool settle = true,
}) async {
  await tester.pumpWidget(
    MaterialApp(theme: AppTheme.light(), home: Scaffold(body: child)),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

void main() {
  testWidgets('CustomChip expõe rótulo, estado selecionado e alvo de 48 dp', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var selecionado = false;
    await _pump(
      tester,
      StatefulBuilder(
        builder: (context, setState) => CustomChip<String>(
          value: 'sulco',
          label: 'Sulco',
          selected: selecionado,
          onSelected: () => setState(() => selecionado = true),
        ),
      ),
    );

    final node = tester.getSemantics(find.text('Sulco'));
    expect(node.label, contains('Sulco'));
    expect(node.flagsCollection.isButton, isTrue);
    expect(node.flagsCollection.isSelected, isNot(Tristate.isTrue));

    await tester.tap(find.text('Sulco'));
    await tester.pumpAndSettle();

    expect(
      tester.getSize(find.byType(CustomChip<String>)).height,
      greaterThanOrEqualTo(48),
    );
    expect(
      tester.getSemantics(find.text('Sulco')).flagsCollection.isSelected,
      Tristate.isTrue,
    );
    handle.dispose();
  });

  testWidgets('AppTextField associa o rótulo visível ao campo', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      const AppTextField(label: 'Nome do projeto', hint: 'Ex.: Talhão 1'),
    );

    final node = tester.getSemantics(find.byType(TextFormField));
    expect(node.label, contains('Nome do projeto'));
    expect(node.flagsCollection.isTextField, isTrue);
    handle.dispose();
  });

  testWidgets('AppErrorWidget anuncia o erro e mantém ação de repetir', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var tentativas = 0;
    await _pump(
      tester,
      AppErrorWidget(
        message: 'Não foi possível carregar',
        details: 'Verifique a conexão.',
        onRetry: () => tentativas++,
      ),
    );

    final node = tester.getSemantics(find.text('Não foi possível carregar'));
    expect(node.flagsCollection.isLiveRegion, isTrue);
    expect(find.text('Tentar novamente'), findsOneWidget);

    await tester.tap(find.text('Tentar novamente'));
    expect(tentativas, 1);
    handle.dispose();
  });

  testWidgets('LoadingWidget anuncia o carregamento como região viva', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      const LoadingWidget(message: 'Calculando…'),
      settle: false,
    );

    final node = tester.getSemantics(find.byType(LoadingWidget));
    expect(node.label, contains('Calculando'));
    expect(node.flagsCollection.isLiveRegion, isTrue);
    handle.dispose();
  });

  testWidgets('EmptyState marca o título como cabeçalho e expõe a ação', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      EmptyState(
        icon: Icons.inbox,
        title: 'Nenhum cenário',
        subtitle: 'Crie sua primeira simulação.',
        actionLabel: 'Novo cenário',
        onAction: () {},
      ),
    );

    expect(
      tester
          .getSemantics(find.text('Nenhum cenário'))
          .flagsCollection.isHeader,
      isTrue,
    );
    expect(find.widgetWithText(ElevatedButton, 'Novo cenário'), findsOneWidget);
    handle.dispose();
  });
}
