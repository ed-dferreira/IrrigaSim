// Testes de ponta a ponta do método por sulcos: a jornada real do usuário
// passa pela Home, escolha do tipo de sulco, sete etapas do assistente,
// bloqueio do cálculo até as confirmações obrigatórias e a tela de
// resultados com todas as abas de gráficos.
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
import 'package:irrigasim/features/home/views/home_screen.dart';
import 'package:irrigasim/core/widgets/app_asset_icon.dart';
import 'package:irrigasim/features/irrigacao_sulcos/models/entradas_projeto.dart';
import 'package:irrigasim/features/irrigacao_sulcos/models/indicadores_balanco.dart';
import 'package:irrigasim/features/irrigacao_sulcos/viewmodels/controlador_parametros_sulco.dart';
import 'package:irrigasim/features/irrigacao_sulcos/views/project_results_screen.dart';
import 'package:irrigasim/features/irrigacao_sulcos/views/project_screen.dart';
import 'package:irrigasim/features/irrigacao_sulcos/views/tipo_sulco_screen.dart';
import 'package:irrigasim/features/perfil/services/preferencias_app.dart';
import 'package:irrigasim/shared/irrigacao/models/irrigation_parameters.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// Monta o app mínimo com as rotas reais de sulcos, mantendo o controller
  /// acessível para as asserções de estado.
  Future<void> montarApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1100, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    await PreferenciasApp.init();

    final parameters = ControladorParametrosSulco();
    final store = LocalScenarioStore();
    addTearDown(store.dispose);

    final router = GoRouter(
      initialLocation: AppRoutes.home,
      routes: [
        GoRoute(path: AppRoutes.home, builder: (_, _) => const HomeScreen()),
        GoRoute(
          path: AppRoutes.sulcosTipo,
          builder: (_, _) => const TipoSulcoScreen(),
        ),
        GoRoute(
          path: AppRoutes.sulcosProjeto,
          builder: (_, _) => const ProjectScreen(),
        ),
        GoRoute(
          path: AppRoutes.sulcosResultados,
          builder: (_, _) => const ProjectResultsScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          provedorParametrosSulco.overrideWith((ref) => parameters),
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

  Future<void> confirmarEtapaAtual(WidgetTester tester) async {
    final confirmar = find.text('Confirmar');
    await tester.ensureVisible(confirmar);
    await tester.pumpAndSettle();
    await tester.tap(confirmar);
    await tester.pumpAndSettle();
    expect(find.text('Confirmada'), findsOneWidget);
  }

  Future<void> avancar(WidgetTester tester) async {
    final proximo = find.text('Próximo');
    await tester.ensureVisible(proximo);
    await tester.pumpAndSettle();
    await tester.tap(proximo);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'jornada completa: Home → Sulcos Comuns → 7 etapas → resultados',
    (tester) async {
      await montarApp(tester);

      // Home: o cartão do método abre a escolha do tipo de sulco.
      expect(find.text('Novo projeto'), findsOneWidget);
      final sulcos = find.widgetWithText(InkWell, 'Sulcos').first;
      await tester.ensureVisible(sulcos);
      await tester.tap(sulcos);
      await tester.pumpAndSettle();
      expect(find.text('Selecione o Tipo de Sulco'), findsOneWidget);
      // Cada tipo de sulco usa o ícone ilustrado correspondente.
      expect(find.byType(AppAssetIcon), findsNWidgets(6));

      // Tipo de sulco: o preset de sulcos comuns carrega os dados ilustrativos.
      await tester.tap(find.text('Sulcos Comuns'));
      await tester.pumpAndSettle();
      expect(find.text('Novo projeto'), findsOneWidget);
      expect(find.text('1. Área, geometria e sulco'), findsOneWidget);

      // As seis etapas precisam ser confirmadas antes da revisão.
      for (var etapa = 0; etapa < 6; etapa++) {
        await confirmarEtapaAtual(tester);
        await avancar(tester);
      }

      expect(find.text('7. Revisão'), findsOneWidget);
      expect(find.text('Revisão antes de calcular'), findsOneWidget);
      expect(find.text('Etapas pendentes de confirmação'), findsNothing);

      final calcular = find.text('Calcular projeto');
      await tester.ensureVisible(calcular);
      await tester.pumpAndSettle();
      await tester.tap(calcular);
      await tester.pumpAndSettle();

      // Resultados reais foram calculados e a tela abriu pelo router.
      expect(find.text('Resultados do projeto'), findsOneWidget);
      expect(find.text('Aplicação e desempenho'), findsOneWidget);
      expect(find.text('Avanço e infiltração'), findsOneWidget);
      expect(find.text('Dados de entrada'), findsOneWidget);
      expect(find.text('Medidas de segurança'), findsOneWidget);
      expect(find.text('Execute o dimensionamento primeiro.'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'cálculo fica bloqueado e a revisão lista as etapas pendentes',
    (tester) async {
      await montarApp(tester);

      final sulcos = find.widgetWithText(InkWell, 'Sulcos').first;
      await tester.ensureVisible(sulcos);
      await tester.tap(sulcos);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sulcos Comuns'));
      await tester.pumpAndSettle();

      // Vai direto à revisão sem confirmar nenhuma etapa.
      await tester.tap(find.text('Pular para revisão'));
      await tester.pumpAndSettle();
      expect(find.text('Etapas pendentes de confirmação'), findsOneWidget);
      expect(
        find.textContaining('Área, geometria e sulco'),
        findsWidgets,
      );

      // O indicador de etapas fica no topo: confirmar a etapa 1 antes de
      // rolar até o botão de cálculo.
      final etapa1 = find.text('1. Área, geometria e sulco');
      await tester.ensureVisible(etapa1);
      await tester.tap(etapa1);
      await tester.pumpAndSettle();
      await confirmarEtapaAtual(tester);

      // Voltar à revisão: ainda faltam as demais etapas, então o cálculo
      // continua bloqueado e o botão não navega nem produz resultado.
      await tester.tap(find.text('Pular para revisão'));
      await tester.pumpAndSettle();
      expect(find.text('Etapas pendentes de confirmação'), findsOneWidget);
      final calcular = find.text('Calcular projeto');
      await tester.ensureVisible(calcular);
      await tester.pumpAndSettle();
      await tester.tap(calcular);
      await tester.pumpAndSettle();
      expect(find.text('Resultados do projeto'), findsNothing);
      expect(find.text('Revisão antes de calcular'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'resultado de sulcos alterna as sete abas de gráficos sem erro',
    (tester) async {
      await montarApp(tester);

      final sulcos = find.widgetWithText(InkWell, 'Sulcos').first;
      await tester.ensureVisible(sulcos);
      await tester.tap(sulcos);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sulcos Comuns'));
      await tester.pumpAndSettle();
      for (var etapa = 0; etapa < 6; etapa++) {
        await confirmarEtapaAtual(tester);
        await avancar(tester);
      }
      await tester.ensureVisible(find.text('Calcular projeto'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Calcular projeto'));
      await tester.pumpAndSettle();

      const abas = [
        'Balanço',
        'Avanço',
        'Infiltração',
        'Oportunidade',
        'Desempenho',
        'Lâmina',
        'Comparação',
      ];
      for (final aba in abas) {
        final alvo = find.text(aba).first;
        await tester.ensureVisible(alvo);
        await tester.pumpAndSettle();
        await tester.tap(alvo);
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'a aba "$aba" não deve lançar exceção',
        );
      }

      // A aba de comparação sem cenários salvos explica o vazio em vez de
      // quebrar o carregamento de cenários.
      expect(
        find.text('Salve outro cenário para compará-lo com este resultado.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'salvar o cenário a partir dos resultados grava no armazenamento local',
    (tester) async {
      tester.view.physicalSize = const Size(1100, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      sqfliteFfiInit();
      SharedPreferences.setMockInitialValues({});

      final parameters = ControladorParametrosSulco();
      await parameters.executarSimulacao();
      expect(parameters.state.resultado, isNotNull);

      final store = LocalScenarioStore(
        abrirBanco: () async => databaseFactoryFfiNoIsolate.openDatabase(
          inMemoryDatabasePath,
        ),
      );
      addTearDown(store.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            provedorParametrosSulco.overrideWith((ref) => parameters),
            resultsProvider.overrideWith(
              (ref) => ResultsController(ScenarioService(store)),
            ),
            cenariosProvider.overrideWith(
              (ref) => Stream.value(<CenarioSalvo>[]),
            ),
          ],
          child: const MaterialApp(home: ProjectResultsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      final nome = find.byType(TextFormField);
      await tester.ensureVisible(nome);
      await tester.pumpAndSettle();
      await tester.enterText(nome, 'Sulco — jornada E2E');
      await tester.pumpAndSettle();

      final salvar = find.text('Salvar na minha conta');
      await tester.ensureVisible(salvar);
      await tester.pumpAndSettle();
      await tester.tap(salvar);
      await tester.pumpAndSettle();

      final salvos = await store.listar();
      expect(salvos, hasLength(1));
      expect(salvos.single.nome, 'Sulco — jornada E2E');
      expect(salvos.single.metodo, MetodoIrrigacao.sulco);
      expect(salvos.single.resultado.balancoSulco, isNotNull);
      expect(salvos.single.parametros.entradasProjeto, isNotNull);
      expect(
        find.text('Cenário salvo com sucesso!'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'tipo de sulco fechado usa os dados de simulação e abre resultados',
    (tester) async {
      await montarApp(tester);

      final sulcos = find.widgetWithText(InkWell, 'Sulcos').first;
      await tester.ensureVisible(sulcos);
      await tester.tap(sulcos);
      await tester.pumpAndSettle();

      final fechados = find.text('Sulcos em Nível (Fechados)');
      await tester.ensureVisible(fechados);
      await tester.pumpAndSettle();
      await tester.tap(fechados);
      await tester.pumpAndSettle();

      // O aviso de modelo indisponível foi substituído pelos dados válidos.
      expect(find.text('Dados de simulação'), findsOneWidget);
      expect(
        find.textContaining('Sulcos fechados não têm escoamento'),
        findsNothing,
      );

      for (var etapa = 0; etapa < 6; etapa++) {
        await confirmarEtapaAtual(tester);
        await avancar(tester);
      }
      final calcular = find.text('Calcular projeto');
      await tester.ensureVisible(calcular);
      await tester.pumpAndSettle();
      await tester.tap(calcular);
      await tester.pumpAndSettle();

      // A simulação com os dados pré-carregados abre a tela de resultados.
      expect(find.text('Resultados do projeto'), findsOneWidget);
      expect(find.text('Aplicação e desempenho'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'tipo de sulco em zigue-zague usa os dados de simulação e abre resultados',
    (tester) async {
      await montarApp(tester);

      final sulcos = find.widgetWithText(InkWell, 'Sulcos').first;
      await tester.ensureVisible(sulcos);
      await tester.tap(sulcos);
      await tester.pumpAndSettle();

      final zigueZague = find.text('Sulcos em Zigue-zague');
      await tester.ensureVisible(zigueZague);
      await tester.pumpAndSettle();
      await tester.tap(zigueZague);
      await tester.pumpAndSettle();

      expect(find.text('Dados de simulação'), findsOneWidget);

      for (var etapa = 0; etapa < 6; etapa++) {
        await confirmarEtapaAtual(tester);
        await avancar(tester);
      }
      final calcular = find.text('Calcular projeto');
      await tester.ensureVisible(calcular);
      await tester.pumpAndSettle();
      await tester.tap(calcular);
      await tester.pumpAndSettle();

      expect(find.text('Resultados do projeto'), findsOneWidget);
      expect(find.text('Aplicação e desempenho'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
