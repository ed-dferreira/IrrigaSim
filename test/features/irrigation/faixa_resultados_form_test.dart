// Formulários da tela de resultados de faixa: nome do cenário, botão de
// salvar e diálogo de configuração da grade de vazões.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:irrigasim/features/cenarios/controllers/salvar_cenario_controller.dart';
import 'package:irrigasim/features/cenarios/models/cenario_salvo.dart';
import 'package:irrigasim/features/cenarios/persistence/local_scenario_store.dart';
import 'package:irrigasim/features/cenarios/providers/scenario_providers.dart';
import 'package:irrigasim/features/cenarios/services/scenario_service.dart';
import 'package:irrigasim/features/irrigacao_faixas/models/faixa_projeto.dart';
import 'package:irrigasim/features/irrigacao_faixas/viewmodels/controlador_projeto_faixa.dart';
import 'package:irrigasim/features/irrigacao_faixas/views/resultados_faixa_screen.dart';
import 'package:irrigasim/shared/irrigacao/models/irrigation_parameters.dart';

class _SpyScenarioService extends ScenarioService {
  _SpyScenarioService(this.store) : super(store);

  final LocalScenarioStore store;
  final List<CenarioSalvo> salvos = [];

  @override
  Future<void> salvar(CenarioSalvo cenario) async => salvos.add(cenario);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(ProviderContainer, _SpyScenarioService)> montar(
    WidgetTester tester, {
    ProjetoFaixa projeto = ProjetoFaixa.ilustrativo,
  }) async {
    tester.view.physicalSize = const Size(1100, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = LocalScenarioStore();
    addTearDown(store.dispose);
    final service = _SpyScenarioService(store);
    final resultado = calcularProjetoFaixa(projeto);
    final container = ProviderContainer(
      overrides: [
        resultadoProjetoFaixaProvider.overrideWith((ref) => resultado),
        scenarioServiceProvider.overrideWithValue(service),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: ResultadosFaixaScreen()),
      ),
    );
    await tester.pumpAndSettle();
    return (container, service);
  }

  testWidgets('nome do cenário habilita o salvamento e persiste', (
    tester,
  ) async {
    final (container, service) = await montar(tester);

    final nome = find.widgetWithText(TextField, 'Nome do cenário');
    final salvar = find.widgetWithText(FilledButton, 'Salvar cenário');
    await tester.ensureVisible(salvar);
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(salvar).onPressed, isNull);

    await tester.ensureVisible(nome);
    await tester.enterText(nome, 'Faixa · teste de formulário');
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(salvar).onPressed, isNotNull);

    await tester.tap(salvar);
    await tester.pumpAndSettle();
    expect(container.read(resultsProvider).erro, isNull);
    expect(container.read(resultsProvider).salvando, isFalse);
    expect(service.salvos, hasLength(1));
    expect(service.salvos.single.nome, 'Faixa · teste de formulário');
    expect(service.salvos.single.metodo, MetodoIrrigacao.faixa);
    expect(find.text('Cenário salvo.'), findsOneWidget);
  });

  testWidgets('diálogo da grade valida limites antes de comparar', (
    tester,
  ) async {
    await montar(tester);

    final abrir = find.text('Configurar comparação de vazões');
    await tester.ensureVisible(abrir);
    await tester.pumpAndSettle();
    await tester.tap(abrir);
    // O botão de fundo entra em estado de carregamento com indicador
    // indeterminado; `pumpAndSettle` nunca estabilizaria enquanto o diálogo
    // está aberto.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Configurar comparação'), findsOneWidget);

    final minimo = find.widgetWithText(TextField, 'q0 mínimo (L/s/m)');
    final maximo = find.widgetWithText(TextField, 'q0 máximo (L/s/m)');
    final comparar = find.text('Comparar');

    // Máximo abaixo do mínimo: o diálogo não fecha nem dispara a busca.
    await tester.enterText(minimo, '4');
    await tester.enterText(maximo, '1');
    await tester.tap(comparar);
    await tester.pump();
    expect(find.text('Configurar comparação'), findsOneWidget);

    // Passo inválido (zero) também mantém o diálogo aberto.
    await tester.enterText(maximo, '6');
    final passo = find.widgetWithText(TextField, 'Passo da grade (L/s/m)');
    await tester.enterText(passo, '0');
    await tester.tap(comparar);
    await tester.pump();
    expect(find.text('Configurar comparação'), findsOneWidget);

    await tester.tap(find.text('Cancelar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Configurar comparação'), findsNothing);
    // Cancelar libera o botão de carregamento.
    expect(find.text('Configurar comparação de vazões'), findsOneWidget);
  });
}
