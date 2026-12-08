import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:irrigasim/features/irrigacao_inundacao/content/resumo_inundacao_aula8.dart';
import 'package:irrigasim/features/irrigacao_inundacao/views/basin_reference_screen.dart';
import 'package:markdown/markdown.dart' show ExtensionSet;

void main() {
  test('o resumo da Aula 8 é embutido no código e não depende de assets', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(
      pubspec.contains(
        'docs/Pacote_Inundacao/Resumo_irrigacao_por_inundacao.md',
      ),
      isFalse,
      reason:
          'a tela de referência deve funcionar sem depender de assets '
          'declarados no pubspec',
    );
    expect(resumoInundacaoAula8, contains('Aula 8 — Irrigação por Inundação'));
    expect(resumoInundacaoAula8, contains('2/3 da lâmina média'));
  });

  testWidgets('tela de referência renderiza o resumo da Aula 8', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: BasinReferenceScreen()));

    expect(find.text('Referência — Aula 8'), findsOneWidget);

    final markdown = tester.widget<Markdown>(find.byType(Markdown));
    expect(markdown.data, contains('Irrigação por inundação — resumo'));
    expect(markdown.data, contains('Aula 8 — Irrigação por Inundação'));
    expect(markdown.data, contains('2/3 da lâmina média'));
    expect(
      markdown.extensionSet,
      ExtensionSet.gitHubFlavored,
      reason: 'tabelas da aula precisam ser renderizadas',
    );
    // `flutter_markdown` ainda renderiza `SelectableText` do Material do SDK,
    // então verificamos o `EditableText` (compartilhado) que ele constrói.
    expect(find.byType(EditableText), findsWidgets);
  });
}
