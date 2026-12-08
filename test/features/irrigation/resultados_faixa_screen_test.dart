import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:irrigasim/features/irrigacao_faixas/models/faixa_projeto.dart';
import 'package:irrigasim/features/irrigacao_faixas/models/faixa_resultado.dart';
import 'package:irrigasim/features/cenarios/services/scenario_service.dart';
import 'package:irrigasim/features/cenarios/persistence/local_scenario_store.dart';
import 'package:irrigasim/features/cenarios/providers/scenario_providers.dart';
import 'package:irrigasim/features/irrigacao_faixas/viewmodels/controlador_projeto_faixa.dart';
import 'package:irrigasim/features/irrigacao_faixas/views/resultados_faixa_screen.dart';
import 'package:irrigasim/features/cenarios/services/faixa_csv.dart';

void main() {
  test('os oito status canônicos têm texto e ícone próprios na tela', () {
    for (final status in StatusValidacao.values) {
      final texto = textoStatusBorder(status);
      expect(texto, isNotEmpty);
    }
    expect(
      textoStatusBorder(StatusValidacao.validoNoModelo),
      isNot(textoStatusBorder(StatusValidacao.avisoOrientativo)),
    );
    // Só os dois primeiros são aceitos sem ressalva bloqueante.
    expect(StatusValidacao.validoNoModelo.bloqueia, isFalse);
    expect(StatusValidacao.avisoOrientativo.bloqueia, isFalse);
    expect(
      StatusValidacao.values.where((s) => s.bloqueia).length,
      StatusValidacao.values.length - 2,
    );
    expect(
      textoStatusBorder(StatusValidacao.foraDoDominio),
      contains('fora do domínio'),
    );
    expect(
      textoStatusBorder(StatusValidacao.semConvergencia),
      contains('convergência'),
    );
    expect(
      textoStatusBorder(StatusValidacao.dadoFonteSuspeito),
      contains('suspeito'),
    );
    expect(
      textoStatusBorder(StatusValidacao.modeloNaoImplementado),
      contains('não implementa'),
    );
    expect(
      textoStatusBorder(StatusValidacao.balancoInconsistente),
      contains('Balanço'),
    );
    expect(
      textoStatusBorder(StatusValidacao.entradaInvalida),
      contains('pendente'),
    );
    // Ícone de bloqueio distinto de sucesso e de atenção.
    expect(
      iconeStatusBorder(StatusValidacao.validoNoModelo),
      isNot(iconeStatusBorder(StatusValidacao.avisoOrientativo)),
    );
    expect(
      iconeStatusBorder(StatusValidacao.foraDoDominio),
      isNot(iconeStatusBorder(StatusValidacao.avisoOrientativo)),
    );
    // Nomes legados continuam legíveis.
    expect(StatusValidacao.deNome('calculado'), StatusValidacao.validoNoModelo);
    expect(
      StatusValidacao.deNome('geometriaIncompativel'),
      StatusValidacao.foraDoDominio,
    );
    expect(
      StatusValidacao.deNome('geometriaPendente'),
      StatusValidacao.entradaInvalida,
    );
    expect(
      StatusValidacao.deNome('aviso_orientativo'),
      StatusValidacao.avisoOrientativo,
    );
    expect(StatusValidacao.deNome(null), StatusValidacao.validoNoModelo);
  });

  testWidgets(
    'resultado próprio de faixa apresenta hipóteses e gera CSV tipado',
    (tester) async {
      final result = calcularProjetoFaixa(ProjetoFaixa.ilustrativo);
      final store = LocalScenarioStore();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            resultadoProjetoFaixaProvider.overrideWith((ref) => result),
            scenarioServiceProvider.overrideWithValue(ScenarioService(store)),
          ],
          child: const MaterialApp(home: ResultadosFaixaScreen()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Indicadores principais'), findsOneWidget);
      expect(find.text('Eficiência Ea'), findsOneWidget);
      expect(find.text('Comprimento atendido Xa'), findsOneWidget);
      expect(find.text('Perfil amostrado'), findsOneWidget);
      expect(find.text('Distribuição das faixas na área'), findsOneWidget);
      final tabInflitracao = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label == 'Gráfico de Infiltração',
      );
      await tester.tap(tabInflitracao);
      await tester.pumpAndSettle();
      expect(
        tester.widget<Semantics>(tabInflitracao).properties.selected,
        isTrue,
      );
      expect(find.text('Infiltração e IRN'), findsOneWidget);
      final volumeTab = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label == 'Gráfico de Volumes',
      );
      await tester.ensureVisible(volumeTab);
      await tester.tap(volumeTab);
      await tester.pumpAndSettle();
      expect(find.text('Volumes calculados'), findsOneWidget);
      final convergenceDetails = find.widgetWithText(
        ExpansionTile,
        'Detalhes técnicos',
      );
      expect(convergenceDetails, findsOneWidget);
      final velocityTab = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics && widget.properties.label == 'Gráfico de VI',
      );
      await tester.ensureVisible(velocityTab);
      await tester.tap(velocityTab);
      await tester.pumpAndSettle();
      expect(find.text('Velocidade de infiltração VI'), findsOneWidget);
      expect(find.text('Dados e hipóteses'), findsOneWidget);
      expect(find.textContaining('(entrada_invalida)'), findsWidgets);
      expect(find.textContaining('faixas-F01-F32-p43-v2'), findsOneWidget);
      expect(find.textContaining('Núcleo numérico'), findsWidgets);
      expect(find.textContaining('Resíduo do balanço'), findsWidgets);
      expect(find.textContaining('L/s/m'), findsWidgets);
      expect(find.textContaining('Ea=Lf/Lm'), findsNothing);
      final r = result.resultadoFaixa!;
      final csv = csvFaixa(ProjetoFaixa.ilustrativo, r);
      expect(csv, contains('convergencia_r;'));
      expect(csv, contains('versao_equacoes'));
      expect(csv, contains('q0;3.33;L/s/m'));
      // Selo de escopo real (F01–F32) e status canônico.
      expect(csv, contains('faixas-F01-F32-p43-v2'));
      expect(csv, contains('status;${r.status.codigo};'));
      expect(csv, contains('etapa_ensaio;não_executada;'));
      expect(csv, contains('etapa_cronograma;pendente_ou_não_anexado;'));
      expect(csv, contains('proveniencia_entrada;alturaDiqueM;pendente;m'));
      // Grupo numérico declarado nas linhas do CSV.
      expect(csv, contains('num_tolerancia_passo;1e-10;'));
      expect(csv, contains('num_tolerancia_residuo;1e-12;'));
      expect(csv, contains('num_max_iteracoes;250;'));
      expect(csv, contains('num_n_segmentos;2000;pontos'));
      expect(csv, contains('num_versao_expoentes;p43;'));
      expect(csv, contains('num_metodo_integracao;trapezios_cruzamento_irn;'));
      // Proveniência somente das fórmulas realmente executadas pela hidráulica.
      expect(csv, contains('bloco;F01–F05'));
      expect(csv, contains('formula_F07;'));
      expect(csv, contains('status_F02;implementada;'));
      expect(csv, contains('formula_F02;'));
      expect(csv, contains('p. 53 · única · derivada'));
      expect(csv, contains('derivada'));
      expect(csv, contains('· assumida'));
      expect(csv, isNot(contains('formula_F08;')));
      expect(csv, isNot(contains('formula_F26;')));
      // Avisos saem com código e página.
      expect(csv, contains('[aviso_orientativo]'));
      expect(csv, contains('[entrada_invalida]'));
      store.dispose();
    },
  );

  testWidgets(
    'resultado de faixa permanece utilizável em tema escuro e texto ampliado',
    (tester) async {
      final result = calcularProjetoFaixa(ProjetoFaixa.ilustrativo);
      final store = LocalScenarioStore();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            scenarioServiceProvider.overrideWithValue(ScenarioService(store)),
          ],
          child: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.8)),
            child: MaterialApp(
              theme: ThemeData(colorScheme: const ColorScheme.dark()),
              home: ResultadosFaixaScreen(
                projectOverride: ProjetoFaixa.ilustrativo,
                resultOverride: result,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Indicadores principais'), findsOneWidget);
      expect(tester.takeException(), isNull);
      store.dispose();
    },
  );
}
