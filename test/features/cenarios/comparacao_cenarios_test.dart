import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:irrigasim/app/codecs.dart';
import 'package:irrigasim/features/cenarios/services/cenarios_exemplo.dart';
import 'package:irrigasim/features/cenarios/models/cenario_salvo.dart';
import 'package:irrigasim/features/cenarios/views/comparacao_cenarios.dart';
import 'package:irrigasim/shared/irrigacao/models/irrigation_parameters.dart';
import 'package:irrigasim/shared/irrigacao/models/simulation_result.dart';

CenarioSalvo _cenarioComparavel(
  String nome, {
  required double eficiencia,
  double cuc = 80,
  double du = 80,
  double eficienciaRequerimento = 80,
  double perdaPercolacao = 10,
  double perdaEscoamento = 10,
  double laminaMedia = 0.05,
  double tempoAvanco = 60,
  Map<String, double> metricas = const {},
  Map<String, String> unidadesMetricas = const {},
  String resumo = '',
}) {
  final base = const CenariosDeExemplo().gerar().firstWhere(
    (item) => item.metodo == MetodoIrrigacao.sulco,
  );
  return base.copyWith(
    id: nome,
    nome: nome,
    resultado: SimulationResult(
      eficiencia: eficiencia,
      eficienciaRequerimento: eficienciaRequerimento,
      cuc: cuc,
      du: du,
      laminaMedia: laminaMedia,
      laminaRequerida: 0.05,
      tempoAvanco: tempoAvanco,
      perdaPercolacao: perdaPercolacao,
      perdaEscoamento: perdaEscoamento,
      curvaAvanco: const [],
      perfilLongitudinal: const [],
      resumoTextual: resumo,
      metricas: metricas,
      unidadesMetricas: unidadesMetricas,
    ),
  );
}

void main() {
  setUpAll(registrarCodecs);

  testWidgets('a comparação oferece as abas de gráficos comparativos', (
    tester,
  ) async {
    final sulcos = const CenariosDeExemplo()
        .gerar()
        .where((cenario) => cenario.metodo.name == 'sulco')
        .toList();

    await tester.pumpWidget(
      MaterialApp(home: ComparacaoCenariosView(cenarios: sulcos)),
    );
    await tester.pump(const Duration(milliseconds: 400));

    // Abas de barras sempre presentes.
    expect(find.text('Desempenho'), findsOneWidget);
    expect(find.text('Balanço de água'), findsOneWidget);
    // Séries hidráulicas presentes quando os exemplos têm dados.
    expect(find.text('Avanço'), findsOneWidget);
    expect(find.text('Perfil de lâminas'), findsOneWidget);

    // A aba inicial (Desempenho) exibe um cenário na legenda e o eixo %.
    expect(find.text('%'), findsWidgets);
    expect(find.text('Exemplo Sulco · básico 1 L/s'), findsWidgets);
  });

  testWidgets('mostra contagem, método e tabelas de métricas e parâmetros', (
    tester,
  ) async {
    final sulcos = const CenariosDeExemplo()
        .gerar()
        .where((cenario) => cenario.metodo == MetodoIrrigacao.sulco)
        .toList();

    await tester.pumpWidget(
      MaterialApp(home: ComparacaoCenariosView(cenarios: sulcos)),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Sulco'), findsOneWidget);
    expect(find.text('2 cenários'), findsOneWidget);
    expect(find.text('Eficiência de aplicação (EA)'), findsOneWidget);
    expect(find.text('Uniformidade (CUC)'), findsOneWidget);
    expect(find.text('Distribuição (DU)'), findsOneWidget);
    expect(find.text('Eficiência de requerimento (ER)'), findsOneWidget);
    expect(find.text('Perda por percolação'), findsOneWidget);
    expect(find.text('Perda por escoamento'), findsOneWidget);
    expect(find.text('Lâmina média aplicada'), findsOneWidget);
    expect(find.text('Tempo de avanço'), findsOneWidget);
    expect(find.text('Parâmetros principais'), findsOneWidget);
    expect(find.text('Comprimento'), findsOneWidget);
    expect(find.text('Declividade'), findsOneWidget);
    expect(find.text('Espaçamento entre sulcos'), findsOneWidget);
    expect(find.text('Vazão'), findsOneWidget);
    expect(find.text('Tempo de aplicação'), findsOneWidget);
    expect(find.text('Lâmina requerida'), findsOneWidget);
    expect(find.text('Textura do solo'), findsOneWidget);
    expect(find.text('Métricas do simulador'), findsOneWidget);
  });

  testWidgets('adapta parâmetros ao método de faixa', (tester) async {
    final faixas = const CenariosDeExemplo()
        .gerar()
        .where((cenario) => cenario.metodo == MetodoIrrigacao.faixa)
        .toList();

    await tester.pumpWidget(
      MaterialApp(home: ComparacaoCenariosView(cenarios: faixas)),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Faixa'), findsOneWidget);
    expect(find.text('Largura da faixa'), findsOneWidget);
    expect(find.text('Vazão unitária q0'), findsOneWidget);
    expect(find.text('Tipo de inundação'), findsNothing);
  });

  testWidgets('adapta parâmetros ao método de inundação', (tester) async {
    final inundacoes = const CenariosDeExemplo()
        .gerar()
        .where((cenario) => cenario.metodo == MetodoIrrigacao.inundacao)
        .toList();

    await tester.pumpWidget(
      MaterialApp(home: ComparacaoCenariosView(cenarios: inundacoes)),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Inundação'), findsOneWidget);
    expect(find.text('Largura / espaçamento'), findsOneWidget);
    expect(find.text('Tipo de inundação'), findsOneWidget);
    expect(find.text('Área'), findsOneWidget);
  });

  testWidgets('destaca o melhor valor em cada métrica', (tester) async {
    final a = _cenarioComparavel('Cenário A', eficiencia: 60);
    final b = _cenarioComparavel('Cenário B', eficiencia: 90);

    await tester.pumpWidget(
      MaterialApp(home: ComparacaoCenariosView(cenarios: [a, b])),
    );
    await tester.pump(const Duration(milliseconds: 400));

    // EA, CUC, DU e ER têm 90 no cenário B, que supera os 60/80 de A.
    expect(find.text('melhor'), findsWidgets);
    expect(find.text('90.0%'), findsWidgets);
  });

  testWidgets('usa a unidade da métrica mesmo quando só outro cenário a traz', (
    tester,
  ) async {
    final a = _cenarioComparavel(
      'Sem unidade',
      eficiencia: 60,
      metricas: const {'Profundidade': 1.2},
    );
    final b = _cenarioComparavel(
      'Com unidade',
      eficiencia: 90,
      metricas: const {'Profundidade': 2.4},
      unidadesMetricas: const {'Profundidade': 'mm'},
    );

    await tester.pumpWidget(
      MaterialApp(home: ComparacaoCenariosView(cenarios: [a, b])),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('1.2 mm'), findsOneWidget);
    expect(find.text('2.4 mm'), findsOneWidget);
  });

  testWidgets('métricas não finitas aparecem como travessão', (tester) async {
    final a = _cenarioComparavel(
      'Instável',
      eficiencia: 60,
      metricas: const {'Métrica instável': double.nan},
    );
    final b = _cenarioComparavel(
      'Estável',
      eficiencia: 90,
      metricas: const {'Métrica instável': 1.5},
      unidadesMetricas: const {'Métrica instável': 'mm'},
    );

    await tester.pumpWidget(
      MaterialApp(home: ComparacaoCenariosView(cenarios: [a, b])),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('—'), findsOneWidget);
    expect(find.text('1.5 mm'), findsOneWidget);
  });

  testWidgets('resumo de cada cenário fica em painel expansível', (
    tester,
  ) async {
    final a = _cenarioComparavel(
      'Cenário A',
      eficiencia: 60,
      resumo: 'Resumo textual do cenário A.',
    );
    final b = _cenarioComparavel(
      'Cenário B',
      eficiencia: 90,
      resumo: 'Resumo textual do cenário B.',
    );

    await tester.pumpWidget(
      MaterialApp(home: ComparacaoCenariosView(cenarios: [a, b])),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Resumo textual do cenário A.'), findsNothing);

    final resumoA = find.descendant(
      of: find.byType(ExpansionTile).first,
      matching: find.text('Cenário A'),
    );
    await tester.ensureVisible(resumoA);
    await tester.tap(resumoA);
    await tester.pumpAndSettle();

    expect(find.text('Resumo textual do cenário A.'), findsOneWidget);
  });

  testWidgets('um único cenário usa singular e não destaca melhor', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ComparacaoCenariosView(
          cenarios: [_cenarioComparavel('Único', eficiencia: 75)],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('1 cenário'), findsOneWidget);
    expect(find.text('melhor'), findsNothing);
  });

  testWidgets(
    'sem curvas hidráulicas, só as abas sempre disponíveis aparecem',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ComparacaoCenariosView(
            cenarios: [
              _cenarioComparavel('A', eficiencia: 60),
              _cenarioComparavel('B', eficiencia: 90),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Desempenho'), findsOneWidget);
      expect(find.text('Balanço de água'), findsOneWidget);
      expect(find.text('Avanço'), findsNothing);
      expect(find.text('Perfil de lâminas'), findsNothing);
      expect(find.text('Oportunidade'), findsNothing);
    },
  );

  testWidgets('não estoura em tela estreita com muitos cenários', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: ComparacaoCenariosView(
          cenarios: [
            for (var i = 0; i < 6; i++)
              _cenarioComparavel(
                'Cenário com nome comprido $i',
                eficiencia: 50 + i * 5,
                metricas: {'Métrica longa': i.toDouble()},
                unidadesMetricas: const {'Métrica longa': 'mm'},
              ),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    expect(find.text('6 cenários'), findsOneWidget);
  });

  testWidgets('não estoura com fonte ampliada em tela estreita', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sulcos = const CenariosDeExemplo()
        .gerar()
        .where((cenario) => cenario.metodo == MetodoIrrigacao.sulco)
        .toList();

    await tester.pumpWidget(
      MediaQuery.withClampedTextScaling(
        minScaleFactor: 1.4,
        maxScaleFactor: 1.4,
        child: MaterialApp(home: ComparacaoCenariosView(cenarios: sulcos)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('2 cenários'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
