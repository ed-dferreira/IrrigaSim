import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:irrigasim/app/codecs.dart';
import 'package:irrigasim/app/router/app_routes.dart';
import 'package:irrigasim/features/cenarios/models/cenario_salvo.dart';
import 'package:irrigasim/features/cenarios/providers/scenario_providers.dart';
import 'package:irrigasim/features/cenarios/services/cenario_exportador.dart';
import 'package:irrigasim/features/cenarios/services/cenario_importador.dart';
import 'package:irrigasim/features/cenarios/services/cenarios_exemplo.dart';
import 'package:irrigasim/features/cenarios/services/project_store.dart';
import 'package:irrigasim/features/cenarios/services/scenario_service.dart';
import 'package:irrigasim/features/cenarios/views/cenarios_screen.dart';
import 'package:irrigasim/shared/irrigacao/models/irrigation_parameters.dart';
import 'package:irrigasim/shared/irrigacao/models/simulation_result.dart';

class _FakeScenarioService implements ScenarioService {
  _FakeScenarioService([List<CenarioSalvo> cenarios = const []])
    : _cenarios = [...cenarios];

  final List<CenarioSalvo> _cenarios;
  final List<CenarioSalvo> salvos = [];
  final List<String> excluidos = [];
  Object? erroAoExcluir;

  @override
  Future<List<CenarioSalvo>> listar() async => List.unmodifiable(_cenarios);

  @override
  Future<void> salvar(CenarioSalvo cenario) async {
    salvos.add(cenario);
    _cenarios
      ..removeWhere((existente) => existente.id == cenario.id)
      ..add(cenario);
  }

  @override
  Future<CenarioSalvo?> buscarPorId(String id) async {
    for (final cenario in _cenarios) {
      if (cenario.id == id) return cenario;
    }
    return null;
  }

  @override
  Future<void> excluir(String id) async {
    if (erroAoExcluir case final erro?) throw erro;
    excluidos.add(id);
    _cenarios.removeWhere((cenario) => cenario.id == id);
  }

  @override
  Future<void> excluirTodos() async {
    _cenarios.clear();
  }

  @override
  Stream<List<CenarioSalvo>> observar() =>
      Stream.value(List.unmodifiable(_cenarios));
}

class _FakeImportador extends CenarioImportador {
  _FakeImportador({this.cenario, this.erro});

  final CenarioSalvo? cenario;
  final Object? erro;
  int chamadas = 0;

  @override
  Future<CenarioSalvo?> importarDoArquivo() async {
    chamadas++;
    if (erro case final erro?) throw erro;
    return cenario;
  }
}

class _FakeExportador implements CenarioExportador {
  _FakeExportador({this.caminho = '/tmp/cenario-exportado', this.erro});

  final String? caminho;
  final Object? erro;
  final List<String> formatos = [];

  @override
  ProjectStore get projectStore => throw UnimplementedError();

  @override
  Future<String?> Function(String nomeArquivo, String extensao)
  get escolherDestino => throw UnimplementedError();

  @override
  SalvarArquivoNativo get salvarEmDispositivo => throw UnimplementedError();

  @override
  bool? get dispositivoMovel => null;

  @override
  Future<String?> exportarCsv(CenarioSalvo cenario) async {
    formatos.add('csv');
    if (erro case final erro?) throw erro;
    return caminho;
  }

  @override
  Future<String?> exportarPdf(CenarioSalvo cenario) async {
    formatos.add('pdf');
    if (erro case final erro?) throw erro;
    return caminho;
  }

  @override
  Future<List<int>> gerarPdf(CenarioSalvo cenario) async => const [];
}

GoRouter _router({String initial = AppRoutes.cenarios}) => GoRouter(
  initialLocation: initial,
  routes: [
    GoRoute(
      path: AppRoutes.cenarios,
      builder: (_, _) => const CenariosScreen(),
    ),
    GoRoute(
      path: AppRoutes.home,
      builder: (_, _) => const Scaffold(body: Text('TELA HOME')),
    ),
    GoRoute(
      path: AppRoutes.sulcosProjeto,
      builder: (_, _) => const Scaffold(body: Text('PROJETO SULCO')),
    ),
    GoRoute(
      path: AppRoutes.faixasProjeto,
      builder: (_, _) => const Scaffold(body: Text('PROJETO FAIXA')),
    ),
    GoRoute(
      path: AppRoutes.inundacaoProjeto,
      builder: (_, _) => const Scaffold(body: Text('PROJETO INUNDAÇÃO')),
    ),
  ],
);

Future<void> _pumpCenarios(
  WidgetTester tester, {
  List<CenarioSalvo>? cenarios,
  Stream<List<CenarioSalvo>>? stream,
  Stream<List<CenarioSalvo>> Function()? streamFactory,
  ScenarioService? service,
  CenarioImportador? importador,
  CenarioExportador? exportador,
  Size size = const Size(1200, 900),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final lista = cenarios ?? const <CenarioSalvo>[];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        cenariosProvider.overrideWith(
          (ref) =>
              streamFactory?.call() ??
              stream ??
              Stream<List<CenarioSalvo>>.value(lista),
        ),
        scenarioServiceProvider.overrideWithValue(
          service ?? _FakeScenarioService(lista),
        ),
        if (importador != null)
          cenarioImportadorProvider.overrideWithValue(importador),
        if (exportador != null)
          cenarioExportadorProvider.overrideWithValue(exportador),
      ],
      child: MediaQuery.withClampedTextScaling(
        minScaleFactor: textScale,
        maxScaleFactor: textScale,
        child: MaterialApp.router(routerConfig: _router()),
      ),
    ),
  );
  // O stream é resolvido em um microtask; dois frames bastam para sair do
  // estado de carregamento sem depender de animações contínuas.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

CenarioSalvo _cenario(
  String nome, {
  MetodoIrrigacao metodo = MetodoIrrigacao.sulco,
  String? id,
}) {
  final cenario = const CenariosDeExemplo().gerar().firstWhere(
    (item) => item.metodo == metodo,
  );
  // Ids únicos por nome: ids repetidos colapsariam a seleção de comparação.
  final identificador = id ?? 'cenario-${cenario.id}-$nome';
  return cenario.copyWith(id: identificador, nome: nome);
}

void main() {
  setUpAll(registrarCodecs);

  group('estado vazio', () {
    testWidgets('mostra convite e ações para criar ou importar', (
      tester,
    ) async {
      await _pumpCenarios(tester);

      expect(find.text('Meus cenários'), findsOneWidget);
      expect(
        find.text('Salve simulações para comparar resultados.'),
        findsOneWidget,
      );
      expect(find.text('Seu histórico começa aqui'), findsOneWidget);
      expect(find.text('Criar simulação'), findsOneWidget);
      expect(find.text('Importar CSV'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.byTooltip('Comparar cenários'), findsNothing);
    });

    testWidgets('criar simulação navega para a home', (tester) async {
      await _pumpCenarios(tester);

      await tester.tap(find.text('Criar simulação'));
      await tester.pumpAndSettle();

      expect(find.text('TELA HOME'), findsOneWidget);
    });

    testWidgets('importar CSV abre a revisão antes de salvar', (tester) async {
      final importado = _cenario(
        'Importado',
        metodo: MetodoIrrigacao.faixa,
        id: '',
      );
      final importador = _FakeImportador(cenario: importado);
      await _pumpCenarios(tester, importador: importador);

      await tester.tap(find.text('Importar CSV'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(importador.chamadas, 1);
      expect(find.text('Revisar cenário importado'), findsOneWidget);
      expect(find.text('Importado'), findsOneWidget);
      expect(find.text('Salvar cenário'), findsOneWidget);
    });
  });

  group('lista de cenários', () {
    testWidgets('mostra contagem, dados e ações de cada cenário', (
      tester,
    ) async {
      final sulco = _cenario('Sulco do norte');
      final faixa = _cenario('Faixa do sul', metodo: MetodoIrrigacao.faixa);
      await _pumpCenarios(tester, cenarios: [sulco, faixa]);

      expect(find.text('2 simulações salvas'), findsOneWidget);
      expect(find.text('Sulco do norte'), findsOneWidget);
      expect(find.text('Faixa do sul'), findsOneWidget);
      expect(find.text('Sulco'), findsOneWidget);
      expect(find.text('Faixa'), findsOneWidget);
      expect(find.text('Eficiência'), findsNWidgets(2));
      expect(find.text('Uniformidade'), findsNWidgets(2));
      expect(find.text('Lâmina média'), findsNWidgets(2));
      expect(find.text('Ver detalhes'), findsNWidgets(2));
      expect(find.byTooltip('Excluir cenário'), findsNWidgets(2));
      expect(find.byType(TextField), findsOneWidget);
      expect(find.byTooltip('Comparar cenários'), findsOneWidget);
    });

    testWidgets('usa singular na contagem de um cenário', (tester) async {
      await _pumpCenarios(tester, cenarios: [_cenario('Único')]);

      expect(find.text('1 simulação salva'), findsOneWidget);
      expect(find.byTooltip('Comparar cenários'), findsNothing);
    });

    testWidgets('nova simulação no cabeçalho navega para a home', (
      tester,
    ) async {
      await _pumpCenarios(tester, cenarios: [_cenario('Existente')]);

      await tester.tap(find.byTooltip('Nova simulação'));
      await tester.pumpAndSettle();

      expect(find.text('TELA HOME'), findsOneWidget);
    });

    testWidgets('busca por nome e por método, com estado sem resultados', (
      tester,
    ) async {
      await _pumpCenarios(
        tester,
        cenarios: [
          _cenario('Sulco do norte'),
          _cenario('Faixa do sul', metodo: MetodoIrrigacao.faixa),
        ],
      );

      final busca = find.byType(TextField);
      await tester.enterText(busca, 'norte');
      await tester.pump();
      expect(find.text('Sulco do norte'), findsOneWidget);
      expect(find.text('Faixa do sul'), findsNothing);

      await tester.enterText(busca, 'faixa');
      await tester.pump();
      expect(find.text('Sulco do norte'), findsNothing);
      expect(find.text('Faixa do sul'), findsOneWidget);

      await tester.enterText(busca, 'inexistente');
      await tester.pump();
      expect(find.text('Nenhum resultado para “inexistente”'), findsOneWidget);

      await tester.tap(find.byTooltip('Limpar busca'));
      await tester.pump();
      expect(find.text('Sulco do norte'), findsOneWidget);
      expect(find.text('Faixa do sul'), findsOneWidget);
    });

    testWidgets('dados não finitos não derrubam os cartões', (tester) async {
      final base = _cenario('Dados corrompidos');
      final r = base.resultado;
      final corrompido = base.copyWith(
        resultado: SimulationResult(
          eficiencia: double.nan,
          eficienciaRequerimento: r.eficienciaRequerimento,
          cuc: double.infinity,
          du: r.du,
          laminaMedia: r.laminaMedia,
          laminaRequerida: r.laminaRequerida,
          tempoAvanco: r.tempoAvanco,
          perdaPercolacao: r.perdaPercolacao,
          perdaEscoamento: r.perdaEscoamento,
          curvaAvanco: r.curvaAvanco,
          curvaOportunidade: r.curvaOportunidade,
          perfilLongitudinal: r.perfilLongitudinal,
          resumoTextual: r.resumoTextual,
          metricas: r.metricas,
          unidadesMetricas: r.unidadesMetricas,
        ),
      );

      await _pumpCenarios(tester, cenarios: [corrompido]);

      expect(tester.takeException(), isNull);
      expect(find.text('Dados corrompidos'), findsOneWidget);
      expect(find.text('—'), findsNWidgets(2));
    });

    testWidgets('não estoura em tela estreita com fonte ampliada', (
      tester,
    ) async {
      await _pumpCenarios(
        tester,
        cenarios: [
          _cenario('Sulco com nome bastante comprido para quebrar linhas'),
          _cenario(
            'Faixa com nome bastante comprido para quebrar linhas',
            metodo: MetodoIrrigacao.faixa,
          ),
        ],
        size: const Size(320, 640),
        textScale: 1.4,
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(TextField), findsOneWidget);
    });
  });

  group('exclusão', () {
    testWidgets('cancelar o diálogo não exclui o cenário', (tester) async {
      final servico = _FakeScenarioService([_cenario('Manter')]);
      await _pumpCenarios(
        tester,
        cenarios: [servico._cenarios.single],
        service: servico,
      );

      await tester.tap(find.byTooltip('Excluir cenário'));
      await tester.pumpAndSettle();
      expect(find.text('Excluir cenário?'), findsOneWidget);

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(servico.excluidos, isEmpty);
    });

    testWidgets('confirmar exclui e informa o nome', (tester) async {
      final cenario = _cenario('Excluir este');
      final servico = _FakeScenarioService([cenario]);
      await _pumpCenarios(tester, cenarios: [cenario], service: servico);

      await tester.tap(find.byTooltip('Excluir cenário'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Excluir'));
      await tester.pumpAndSettle();

      expect(servico.excluidos, [cenario.id]);
      expect(find.text('“Excluir este” foi excluído.'), findsOneWidget);
    });

    testWidgets('falha ao excluir mostra mensagem e não confirma sucesso', (
      tester,
    ) async {
      final cenario = _cenario('Falha ao excluir');
      final servico = _FakeScenarioService([cenario])
        ..erroAoExcluir = StateError('banco indisponível');
      await _pumpCenarios(tester, cenarios: [cenario], service: servico);

      await tester.tap(find.byTooltip('Excluir cenário'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Excluir'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Não foi possível excluir'), findsOneWidget);
      expect(find.textContaining('foi excluído'), findsNothing);
    });
  });

  group('detalhes', () {
    testWidgets('abre a folha com indicadores, gráficos e parâmetros', (
      tester,
    ) async {
      final cenario = _cenario('Detalhes do sulco');
      await _pumpCenarios(tester, cenarios: [cenario]);

      await tester.tap(find.text('Detalhes do sulco'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Resultados'), findsWidgets);
      expect(find.text('Eficiência (Ea)'), findsOneWidget);
      expect(find.text('Uniformidade (CUC)'), findsOneWidget);
      expect(find.text('Distribuição (DU)'), findsOneWidget);
      expect(find.text('Resumo do cálculo'), findsOneWidget);
      expect(find.text('Gráficos'), findsOneWidget);
      expect(find.text('Balanço'), findsOneWidget);
      expect(find.text('Parâmetros principais'), findsOneWidget);
      expect(find.text('Vazão'), findsOneWidget);
      expect(find.text('Tempo de aplicação'), findsOneWidget);
      expect(find.text('Editar'), findsOneWidget);
    });

    testWidgets('editar navega para a rota do método com o id do cenário', (
      tester,
    ) async {
      final cenario = _cenario('Editar faixa', metodo: MetodoIrrigacao.faixa);
      await _pumpCenarios(tester, cenarios: [cenario]);

      await tester.tap(find.text('Editar faixa'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.ensureVisible(find.text('Editar'));
      await tester.pump();
      await tester.tap(find.text('Editar'));
      await tester.pumpAndSettle();

      expect(find.text('PROJETO FAIXA'), findsOneWidget);
    });

    testWidgets('exportar CSV e PDF informa o arquivo salvo', (tester) async {
      final exportador = _FakeExportador(caminho: '/tmp/saida.csv');
      await _pumpCenarios(
        tester,
        cenarios: [_cenario('Exportar')],
        exportador: exportador,
      );

      await tester.tap(find.text('Exportar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.ensureVisible(find.text('Exportar CSV'));
      await tester.tap(find.text('Exportar CSV'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(exportador.formatos, ['csv']);
      expect(find.text('Arquivo salvo: /tmp/saida.csv'), findsOneWidget);
    });

    testWidgets('erro ao exportar mostra mensagem amigável', (tester) async {
      final exportador = _FakeExportador(erro: StateError('disco cheio'));
      await _pumpCenarios(
        tester,
        cenarios: [_cenario('Exportar erro')],
        exportador: exportador,
      );

      await tester.tap(find.text('Exportar erro'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.ensureVisible(find.text('Exportar PDF'));
      await tester.tap(find.text('Exportar PDF'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(exportador.formatos, ['pdf']);
      expect(find.textContaining('Não foi possível exportar'), findsOneWidget);
    });

    testWidgets('cenário legado de sulco avisa sobre entradas ausentes', (
      tester,
    ) async {
      final legado = _cenario('Sulco legado').copyWith(
        parametros: const IrrigationParameters(
          comprimento: 100,
          declividade: 0.004,
          larguraOuEspacamento: 0.9,
          k: 2.5,
          a: 0.5,
          vib: 0.0001,
          vazao: 1,
          tempoAplicacao: 100,
          laminaRequerida: 40,
        ),
      );
      await _pumpCenarios(tester, cenarios: [legado]);

      await tester.tap(find.text('Sulco legado'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.textContaining('Cenário legado: entradas agronômicas'),
        findsOneWidget,
      );
    });

    testWidgets('detalhes não estouram em tela estreita com fonte ampliada', (
      tester,
    ) async {
      await _pumpCenarios(
        tester,
        cenarios: [_cenario('Detalhes estreitos')],
        size: const Size(320, 640),
        textScale: 1.4,
      );

      await tester.tap(find.text('Detalhes estreitos'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.ensureVisible(find.text('Exportar PDF'));
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });

  group('comparação', () {
    testWidgets('seleciona dois cenários e abre a comparação', (tester) async {
      final primeiro = _cenario('Sulco A');
      final segundo = _cenario('Sulco B');
      await _pumpCenarios(tester, cenarios: [primeiro, segundo]);

      await tester.tap(find.byTooltip('Comparar cenários'));
      await tester.pump();
      expect(find.text('0 cenários selecionados'), findsOneWidget);
      expect(find.text('Escolha ao menos 2 cenários.'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Comparar'))
            .onPressed,
        isNull,
      );

      await tester.tap(find.text('Sulco A'));
      await tester.pump();
      expect(find.text('Selecionado para comparação'), findsOneWidget);
      expect(
        find.text('Escolha ao menos 2 cenários de Sulco.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Sulco B'));
      await tester.pump();

      expect(find.text('2 cenários selecionados'), findsOneWidget);
      expect(find.text('Método Sulco: toque em “Comparar”.'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Comparar'))
            .onPressed,
        isNotNull,
      );

      await tester.tap(find.text('Comparar'));
      await tester.pumpAndSettle();

      expect(find.text('Comparar cenários'), findsOneWidget);
      expect(find.text('Resultados'), findsOneWidget);
    });

    testWidgets('bloqueia mistura de métodos e explica o motivo', (
      tester,
    ) async {
      await _pumpCenarios(
        tester,
        cenarios: [
          _cenario('Sulco A'),
          _cenario('Faixa B', metodo: MetodoIrrigacao.faixa),
        ],
      );

      await tester.tap(find.byTooltip('Comparar cenários'));
      await tester.pump();
      await tester.tap(find.text('Sulco A'));
      await tester.pump();
      await tester.tap(find.text('Faixa B'));
      await tester.pump();

      expect(find.textContaining('é do método Faixa'), findsOneWidget);
      expect(find.text('1 cenário selecionado'), findsOneWidget);
    });

    testWidgets('cancelar a comparação limpa a seleção', (tester) async {
      await _pumpCenarios(
        tester,
        cenarios: [_cenario('Sulco A'), _cenario('Sulco B')],
      );

      await tester.tap(find.byTooltip('Comparar cenários'));
      await tester.pump();
      await tester.tap(find.text('Sulco A'));
      await tester.pump();
      expect(find.text('1 cenário selecionado'), findsOneWidget);

      await tester.tap(find.text('Cancelar'));
      await tester.pump();
      expect(find.text('1 cenário selecionado'), findsNothing);

      await tester.tap(find.byTooltip('Comparar cenários'));
      await tester.pump();
      expect(find.text('0 cenários selecionados'), findsOneWidget);
    });
  });

  group('importação', () {
    testWidgets('cancelar a seleção de arquivo não altera a tela', (
      tester,
    ) async {
      final importador = _FakeImportador();
      await _pumpCenarios(tester, importador: importador);

      await tester.tap(find.byTooltip('Importar cenário (CSV)'));
      await tester.pumpAndSettle();

      expect(importador.chamadas, 1);
      expect(find.text('Revisar cenário importado'), findsNothing);
    });

    testWidgets('a revisão mostra todos os campos reconstruídos do CSV', (
      tester,
    ) async {
      final importado = _cenario(
        'Revisão completa',
        metodo: MetodoIrrigacao.faixa,
        id: '',
      );
      await _pumpCenarios(
        tester,
        importador: _FakeImportador(cenario: importado),
      );

      await tester.tap(find.byTooltip('Importar cenário (CSV)'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Revisar cenário importado'), findsOneWidget);
      expect(find.text('Comprimento'), findsOneWidget);
      expect(find.text('Declividade'), findsOneWidget);
      expect(find.text('Espaçamento/largura'), findsOneWidget);
      expect(find.text('Vazão unitária q0'), findsOneWidget);
      expect(find.textContaining('L/s/m'), findsOneWidget);
      expect(find.text('Tempo de aplicação'), findsOneWidget);
      expect(find.text('Lâmina requerida'), findsOneWidget);
      expect(find.text('Textura do solo'), findsOneWidget);
      // Manejo de sulco não se aplica a faixa.
      expect(find.text('Manejo'), findsNothing);
      expect(
        find.textContaining('O CSV resumido não contém gráficos'),
        findsOneWidget,
      );
      expect(find.text('Eficiência (Ea)'), findsOneWidget);
      expect(find.text('Uniformidade (CUC)'), findsOneWidget);
      expect(find.text('Distribuição (DU)'), findsOneWidget);
    });

    testWidgets('revisão de sulco mantém o manejo; inundação mostra área', (
      tester,
    ) async {
      final sulco = _cenario('Revisão sulco', id: '');
      await _pumpCenarios(tester, importador: _FakeImportador(cenario: sulco));

      await tester.tap(find.byTooltip('Importar cenário (CSV)'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Manejo'), findsOneWidget);
      expect(find.text('Vazão'), findsOneWidget);
      expect(find.text('Tipo de inundação'), findsNothing);
    });

    testWidgets('revisão de inundação mostra a área e não mostra manejo', (
      tester,
    ) async {
      final inundacao = _cenario(
        'Revisão inundação',
        metodo: MetodoIrrigacao.inundacao,
        id: '',
      );
      await _pumpCenarios(
        tester,
        importador: _FakeImportador(cenario: inundacao),
      );

      await tester.tap(find.byTooltip('Importar cenário (CSV)'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Área'), findsOneWidget);
      expect(find.text('Manejo'), findsNothing);
    });

    testWidgets('revisão não estoura em tela estreita com fonte ampliada', (
      tester,
    ) async {
      await _pumpCenarios(
        tester,
        importador: _FakeImportador(
          cenario: _cenario(
            'Revisão estreita',
            metodo: MetodoIrrigacao.faixa,
            id: '',
          ),
        ),
        size: const Size(320, 640),
        textScale: 1.4,
      );

      await tester.tap(find.byTooltip('Importar cenário (CSV)'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Revisar cenário importado'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('descartar a revisão não salva o cenário', (tester) async {
      final importado = _cenario(
        'Cenário descartável',
        metodo: MetodoIrrigacao.faixa,
        id: '',
      );
      final servico = _FakeScenarioService();
      await _pumpCenarios(
        tester,
        importador: _FakeImportador(cenario: importado),
        service: servico,
      );

      await tester.tap(find.byTooltip('Importar cenário (CSV)'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Descartar'));
      await tester.pumpAndSettle();

      expect(servico.salvos, isEmpty);
    });

    testWidgets('salvar a revisão gera id e datas próprios', (tester) async {
      final importado = _cenario(
        'Salvar importado',
        metodo: MetodoIrrigacao.faixa,
        id: '',
      );
      final servico = _FakeScenarioService();
      await _pumpCenarios(
        tester,
        importador: _FakeImportador(cenario: importado),
        service: servico,
      );

      await tester.tap(find.byTooltip('Importar cenário (CSV)'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Salvar cenário'));
      await tester.pumpAndSettle();

      expect(servico.salvos, hasLength(1));
      final salvo = servico.salvos.single;
      expect(salvo.id, isNotEmpty);
      expect(salvo.id, isNot(importado.id));
      expect(salvo.nome, 'Salvar importado');
      expect(find.text('“Salvar importado” foi importado.'), findsOneWidget);
    });

    testWidgets('arquivo inválido mostra a mensagem do FormatException', (
      tester,
    ) async {
      final importador = _FakeImportador(
        erro: const FormatException('CSV inválido de teste'),
      );
      await _pumpCenarios(tester, importador: importador);

      await tester.tap(find.byTooltip('Importar cenário (CSV)'));
      await tester.pumpAndSettle();

      expect(find.text('CSV inválido de teste'), findsOneWidget);
    });

    testWidgets('falha genérica de importação vira mensagem amigável', (
      tester,
    ) async {
      final importador = _FakeImportador(erro: StateError('sem permissão'));
      await _pumpCenarios(tester, importador: importador);

      await tester.tap(find.byTooltip('Importar cenário (CSV)'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Não foi possível importar'), findsOneWidget);
    });

    testWidgets('o botão de importação fica desabilitado durante a operação', (
      tester,
    ) async {
      final importador = _FakeImportadorCompleter();
      await _pumpCenarios(tester, importador: importador);

      await tester.tap(find.byTooltip('Importar cenário (CSV)'));
      await tester.pump();

      final botao = tester.widget<IconButton>(
        find.ancestor(
          of: find.byTooltip('Importar cenário (CSV)'),
          matching: find.byType(IconButton),
        ),
      );
      expect(botao.onPressed, isNull);

      importador.completar();
      await tester.pumpAndSettle();
    });
  });

  group('erro de carregamento', () {
    testWidgets('mostra estado de erro e permite tentar novamente', (
      tester,
    ) async {
      var tentativas = 0;
      await _pumpCenarios(
        tester,
        streamFactory: () {
          tentativas++;
          return tentativas == 1
              ? Stream<List<CenarioSalvo>>.error(StateError('base offline'))
              : Stream<List<CenarioSalvo>>.value([_cenario('Depois do retry')]);
        },
      );

      expect(
        find.text('Não foi possível carregar os cenários.'),
        findsOneWidget,
      );
      expect(find.textContaining('base offline'), findsOneWidget);
      expect(find.text('Tentar novamente'), findsOneWidget);

      await tester.tap(find.text('Tentar novamente'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(tentativas, greaterThanOrEqualTo(2));
      expect(find.text('Depois do retry'), findsOneWidget);
    });

    testWidgets('mostra indicador de carregamento enquanto aguarda a base', (
      tester,
    ) async {
      final controlador = StreamController<List<CenarioSalvo>>();
      addTearDown(controlador.close);

      await _pumpCenarios(tester, stream: controlador.stream);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });
}

class _FakeImportadorCompleter extends CenarioImportador {
  final _completer = Completer<CenarioSalvo?>();

  void completar() => _completer.complete(null);

  @override
  Future<CenarioSalvo?> importarDoArquivo() => _completer.future;
}
