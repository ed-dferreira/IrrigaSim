// Jornada completa dos outros métodos de superfície: percorrer todas as
// etapas, confirmar, calcular e abrir a tela de resultados real. Complementa
// o teste de ponta a ponta de sulcos.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:irrigasim/app/router/app_routes.dart';
import 'package:irrigasim/features/cenarios/controllers/salvar_cenario_controller.dart';
import 'package:irrigasim/features/cenarios/models/cenario_salvo.dart';
import 'package:irrigasim/features/cenarios/persistence/local_scenario_store.dart';
import 'package:irrigasim/features/cenarios/providers/scenario_providers.dart';
import 'package:irrigasim/features/cenarios/services/scenario_service.dart';
import 'package:irrigasim/features/irrigacao_faixas/views/projeto_faixa_screen.dart';
import 'package:irrigasim/features/irrigacao_faixas/views/resultados_faixa_screen.dart';
import 'package:irrigasim/features/irrigacao_inundacao/views/basin_project_screen.dart';
import 'package:irrigasim/features/irrigacao_inundacao/views/basin_results_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> montar(
    WidgetTester tester, {
    required String inicial,
    required List<GoRoute> rotas,
  }) async {
    tester.view.physicalSize = const Size(1100, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});

    final store = LocalScenarioStore();
    addTearDown(store.dispose);
    final router = GoRouter(initialLocation: inicial, routes: rotas);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          resultsProvider.overrideWith(
            (ref) => ResultsController(ScenarioService(store)),
          ),
          cenariosProvider.overrideWith(
            (ref) => Stream.value(<CenarioSalvo>[]),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Confirma a etapa atual e avança para a próxima, sempre rolando até os
  /// botões de navegação. Quando a etapa de cultura está aberta sem
  /// predefinição, aplica "Milho" para preencher os campos obrigatórios.
  Future<void> confirmarEProxima(WidgetTester tester) async {
    final preset = find.text('Personalizada / sem predefinição');
    if (preset.evaluate().isNotEmpty) {
      await tester.ensureVisible(preset);
      await tester.tap(preset);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Milho').last);
      await tester.pumpAndSettle();
    }

    final confirmar = find.text('Confirmar');
    await tester.ensureVisible(confirmar);
    await tester.pumpAndSettle();
    await tester.tap(confirmar);
    await tester.pumpAndSettle();
    expect(find.text('Confirmada'), findsOneWidget);

    final proximo = find.text('Próximo');
    await tester.ensureVisible(proximo);
    await tester.pumpAndSettle();
    await tester.tap(proximo);
    await tester.pumpAndSettle();
  }

  testWidgets('faixas: 8 etapas confirmadas calculam e abrem resultados', (
    tester,
  ) async {
    await montar(
      tester,
      inicial: AppRoutes.faixasProjeto,
      rotas: [
        GoRoute(
          path: AppRoutes.faixasProjeto,
          builder: (_, _) => const ProjetoFaixaScreen(),
        ),
        GoRoute(
          path: AppRoutes.faixasResultados,
          builder: (_, _) => const ResultadosFaixaScreen(),
        ),
      ],
    );

    expect(find.text('Projeto de faixas'), findsOneWidget);
    expect(find.text('1. Área e geometria'), findsOneWidget);

    for (var etapa = 0; etapa < 7; etapa++) {
      await confirmarEProxima(tester);
    }

    expect(find.text('8. Revisão'), findsOneWidget);
    final calcular = find.text('Calcular projeto');
    await tester.ensureVisible(calcular);
    await tester.pumpAndSettle();
    await tester.tap(calcular);
    await tester.pumpAndSettle();

    expect(find.text('Resultado de faixa'), findsOneWidget);
    expect(
      find.text('Nenhum cálculo de faixa disponível'),
      findsNothing,
    );
    expect(find.text('Salvar este projeto'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('inundação: 8 etapas confirmadas calculam e abrem resultados', (
    tester,
  ) async {
    await montar(
      tester,
      inicial: AppRoutes.inundacaoProjeto,
      rotas: [
        GoRoute(
          path: AppRoutes.inundacaoProjeto,
          builder: (_, _) => const BasinProjectScreen(),
        ),
        GoRoute(
          path: AppRoutes.inundacaoResultados,
          builder: (_, _) => const BasinResultsScreen(),
        ),
        GoRoute(
          path: AppRoutes.inundacaoReferencia,
          builder: (_, _) => const Scaffold(body: Text('Referência')),
        ),
      ],
    );

    expect(find.text('Projeto de inundação'), findsOneWidget);
    expect(find.text('1. Regime'), findsOneWidget);

    for (var etapa = 0; etapa < 7; etapa++) {
      await confirmarEProxima(tester);
    }

    expect(find.text('8. Revisão'), findsOneWidget);
    final calcular = find.text('Calcular projeto');
    await tester.ensureVisible(calcular);
    await tester.pumpAndSettle();
    await tester.tap(calcular);
    await tester.pumpAndSettle();

    expect(find.text('Resultado de inundação'), findsOneWidget);
    expect(
      find.text('Nenhum cálculo de inundação disponível'),
      findsNothing,
    );
    expect(find.text('Salvar este projeto'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
