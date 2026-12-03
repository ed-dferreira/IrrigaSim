import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:irrigasim/app/codecs.dart';
import 'package:irrigasim/features/cenarios/controllers/salvar_cenario_controller.dart';
import 'package:irrigasim/features/cenarios/models/cenario_salvo.dart';
import 'package:irrigasim/features/cenarios/persistence/local_scenario_store.dart';
import 'package:irrigasim/features/cenarios/providers/scenario_providers.dart';
import 'package:irrigasim/features/cenarios/services/cenarios_exemplo.dart';
import 'package:irrigasim/features/cenarios/services/scenario_service.dart';
import 'package:irrigasim/features/cenarios/views/cenario_resultados_view.dart';
import 'package:irrigasim/shared/irrigacao/models/irrigation_parameters.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(registrarCodecs);

  Future<void> pumpView(WidgetTester tester, CenarioSalvo cenario) async {
    tester.view.physicalSize = const Size(1100, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = LocalScenarioStore();
    addTearDown(store.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          resultsProvider.overrideWith(
            (ref) => ResultsController(ScenarioService(store)),
          ),
          scenarioServiceProvider.overrideWithValue(ScenarioService(store)),
        ],
        child: MaterialApp(home: CenarioResultadosView(cenario: cenario)),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets(
    'abre os resultados de um cenário de sulco sem alterar o provedor '
    'durante o build',
    (tester) async {
      tester.view.physicalSize = const Size(1100, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final cenario = const CenariosDeExemplo().gerar().firstWhere(
        (c) => c.metodo == MetodoIrrigacao.sulco,
      );
      final store = LocalScenarioStore();
      addTearDown(store.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            resultsProvider.overrideWith(
              (ref) => ResultsController(ScenarioService(store)),
            ),
          ],
          child: MaterialApp(home: CenarioResultadosView(cenario: cenario)),
        ),
      );
      // O estado de sulco é carregado no primeiro frame; os frames seguintes
      // exibem a tela de resultados (que tem animações contínuas, por isso
      // não usamos `pumpAndSettle`).
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);
      expect(find.text('Resultados do projeto'), findsOneWidget);
      expect(find.text('Execute o dimensionamento primeiro.'), findsNothing);
    },
  );

  testWidgets('abre os resultados completos de um cenário de faixa', (
    tester,
  ) async {
    final cenario = const CenariosDeExemplo().gerar().firstWhere(
      (c) => c.metodo == MetodoIrrigacao.faixa,
    );
    await pumpView(tester, cenario);

    expect(tester.takeException(), isNull);
    expect(find.text('Resultado de faixa'), findsOneWidget);
    expect(find.text('Indicadores principais'), findsOneWidget);
  });

  testWidgets('abre os resultados completos de um cenário de inundação', (
    tester,
  ) async {
    final cenario = const CenariosDeExemplo().gerar().firstWhere(
      (c) => c.metodo == MetodoIrrigacao.inundacao,
    );
    await pumpView(tester, cenario);

    expect(tester.takeException(), isNull);
    expect(find.text('Resultado de inundação'), findsOneWidget);
    expect(find.text('Cultura e sistema radicular'), findsOneWidget);
  });

  testWidgets('cenário de sulco sem entradas agronômicas não quebra a tela', (
    tester,
  ) async {
    final original = const CenariosDeExemplo().gerar().firstWhere(
      (c) => c.metodo == MetodoIrrigacao.sulco,
    );
    final cenario = original.copyWith(
      parametros: IrrigationParameters(
        comprimento: original.parametros.comprimento,
        declividade: original.parametros.declividade,
        larguraOuEspacamento: original.parametros.larguraOuEspacamento,
        k: original.parametros.k,
        a: original.parametros.a,
        vib: original.parametros.vib,
        vazao: original.parametros.vazao,
        tempoAplicacao: original.parametros.tempoAplicacao,
        laminaRequerida: original.parametros.laminaRequerida,
      ),
    );
    await pumpView(tester, cenario);

    expect(tester.takeException(), isNull);
    expect(find.text('Resultados do projeto'), findsOneWidget);
  });
}
