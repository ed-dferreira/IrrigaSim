// Cobertura de formulário da tela de projeto de faixas: cada campo das oito
// etapas, validação, condicionais, seleção programática e persistência no
// controlador. Complementa os testes numéricos de faixa_hidraulica_test.dart.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:irrigasim/features/irrigacao_faixas/models/faixa_projeto.dart';
import 'package:irrigasim/features/irrigacao_faixas/viewmodels/controlador_projeto_faixa.dart';
import 'package:irrigasim/features/irrigacao_faixas/views/projeto_faixa_screen.dart';
import 'package:irrigasim/shared/cultura/models/crop_presets.dart';
import 'package:irrigasim/shared/irrigacao/models/irrigation_parameters.dart';
import 'package:irrigasim/shared/irrigacao/models/validacao_superficie.dart';
import 'package:irrigasim/shared/irrigacao/widgets/irrigation_forms.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> montar(
    WidgetTester tester, {
    ProjetoFaixa? projeto,
  }) async {
    tester.view.physicalSize = const Size(1100, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    if (projeto != null) {
      container.read(projetoFaixaProvider.notifier).carregar(projeto);
    }
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: ProjetoFaixaScreen()),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> irPara(WidgetTester tester, int etapa) async {
    const titulos = [
      '1. Área e geometria',
      '2. Dimensões da faixa',
      '3. Solo',
      '4. Cultura e sistema radicular',
      '5. Clima e demanda',
      '6. Avanço e manejo',
      '7. Operação',
      '8. Revisão',
    ];
    final alvo = find.text(titulos[etapa]);
    await tester.ensureVisible(alvo);
    await tester.pumpAndSettle();
    await tester.tap(alvo);
    await tester.pumpAndSettle();
  }

  Future<void> digitar(WidgetTester tester, Key chave, String texto) async {
    final campo = find.byKey(chave);
    await tester.ensureVisible(campo);
    await tester.pumpAndSettle();
    await tester.enterText(campo, texto);
    await tester.pumpAndSettle();
  }

  String textoDe(WidgetTester tester, Key chave) => tester
      .widget<EditableText>(
        find.descendant(
          of: find.byKey(chave),
          matching: find.byType(EditableText),
        ),
      )
      .controller
      .text;

  Future<void> tocarConfirmar(WidgetTester tester) async {
    final botao = find.text('Confirmar');
    await tester.ensureVisible(botao);
    await tester.pumpAndSettle();
    await tester.tap(botao);
    await tester.pumpAndSettle();
  }

  Finder campoComRotulo(String rotulo) => find.ancestor(
    of: find.text(rotulo),
    matching: find.byType(IrrigationLabeledField),
  );

  Future<void> escolherNoDropdown<T>(
    WidgetTester tester,
    String rotulo,
    String opcao,
  ) async {
    final campo = find.descendant(
      of: campoComRotulo(rotulo),
      matching: find.byType(DropdownButtonFormField<T>),
    );
    await tester.ensureVisible(campo);
    await tester.pumpAndSettle();
    await tester.tap(campo);
    await tester.pumpAndSettle();
    await tester.tap(find.text(opcao).last);
    await tester.pumpAndSettle();
  }

  group('mapeamento de todos os campos numéricos', () {
    testWidgets('cada número entra no estado, aceita vírgula e é limpo', (
      tester,
    ) async {
      final container = await montar(
        tester,
        projeto: ProjetoFaixa.ilustrativo.copyWith(
          cenarioInfiltracao: CenarioInfiltracaoFaixa.terceira,
        ),
      );

      // Chave dos campos de infiltração inclui o cenário (terceira = 1).
      const campos = <(int, String, String)>[
        (0, 'comprimentoAreaM', '450'),
        (0, 'larguraAreaM', '120'),
        (0, 'areaUtilM2', '50000'),
        (0, 'desnivelLongitudinalM', '0,9'),
        (0, 'baseLongitudinalM', '450'),
        (0, 'desnivelTransversalM', '0,1'),
        (0, 'baseTransversalM', '12'),
        (1, 'comprimentoM', '360'),
        (1, 'larguraM', '12'),
        (1, 'alturaDiqueM', '0,15'),
        (1, 'laminaSuperficialM', '0,12'),
        (2, 'k-1', '0,004'),
        (2, 'a-1', '0,5'),
        (2, 'vibMMin-1', '0,0002'),
        (2, 'uccPercentual', '32'),
        (2, 'upmpPercentual', '18'),
        (2, 'densidadeGcm3', '1,4'),
        (2, 'rugosidadeN', '0,05'),
        (3, 'kc-0', '1,2'),
        (3, 'espacamentoFileirasM-0', '0,9'),
        (3, 'espacamentoPlantasM-0', '0,25'),
        (3, 'profundidadeRaizesCm-0', '45'),
        (3, 'fracaoDisponivel-0', '0,6'),
        (4, 'evapotranspiracaoMmDia', '7,5'),
        (4, 'precipitacaoEfetivaMmDia', '1,5'),
        (4, 'irnMm', '60'),
        (5, 'vazaoUnitariaLsM', '4,2'),
        (5, 'rho1F02', '1,5'),
        (5, 'rho2F02', '3,2'),
        (5, 'vmaxF02', '9'),
        (5, 'rInicial', '0,68'),
        (5, 'corteEnsaioMin', '250'),
        (6, 'vazaoDisponivelLs', '450'),
        (6, 'periodoDias', '7'),
        (6, 'jornadaHoras', '12'),
        (6, 'mudancaMin', '15'),
        (6, 'faixasSimultaneas', '10'),
        (6, 'janelaFornecimentoHorasDia', '11'),
        (6, 'inicioFornecimentoH', '6'),
      ];

      var etapaAtual = -1;
      for (final (etapa, chave, valor) in campos) {
        if (etapa != etapaAtual) {
          await irPara(tester, etapa);
          etapaAtual = etapa;
        }
        await digitar(tester, ValueKey(chave), valor);
      }

      final p = container.read(projetoFaixaProvider);
      expect(p.comprimentoAreaM, 450);
      expect(p.larguraAreaM, 120);
      expect(p.areaUtilM2, 50000);
      expect(p.desnivelLongitudinalM, closeTo(.9, 1e-12));
      expect(p.baseLongitudinalM, 450);
      expect(p.desnivelTransversalM, closeTo(.1, 1e-12));
      expect(p.baseTransversalM, 12);
      expect(p.comprimentoM, 360);
      expect(p.larguraM, 12);
      expect(p.alturaDiqueM, closeTo(.15, 1e-12));
      expect(p.laminaSuperficialM, closeTo(.12, 1e-12));
      expect(p.k, closeTo(.004, 1e-12));
      expect(p.a, closeTo(.5, 1e-12));
      expect(p.vibMMin, closeTo(.0002, 1e-12));
      expect(p.agronomia?.uccPercentual, 32);
      expect(p.agronomia?.upmpPercentual, 18);
      expect(p.agronomia?.densidadeGcm3, closeTo(1.4, 1e-12));
      expect(p.rugosidadeN, closeTo(.05, 1e-12));
      expect(p.agronomia?.kc, closeTo(1.2, 1e-12));
      expect(p.agronomia?.espacamentoFileirasM, closeTo(.9, 1e-12));
      expect(p.agronomia?.espacamentoPlantasM, closeTo(.25, 1e-12));
      expect(p.agronomia?.profundidadeRaizesCm, 45);
      expect(p.agronomia?.fracaoAguaDisponivel, closeTo(.6, 1e-12));
      expect(p.agronomia?.evapotranspiracaoMmDia, closeTo(7.5, 1e-12));
      expect(p.agronomia?.precipitacaoEfetivaMmDia, closeTo(1.5, 1e-12));
      expect(p.irnMm, 60);
      expect(p.vazaoUnitariaLsM, closeTo(4.2, 1e-12));
      expect(p.rho1F02, closeTo(1.5, 1e-12));
      expect(p.rho2F02, closeTo(3.2, 1e-12));
      expect(p.vmaxF02, 9);
      expect(p.rInicial, closeTo(.68, 1e-12));
      expect(p.corteEnsaioMin, 250);
      expect(p.vazaoDisponivelLs, 450);
      expect(p.periodoDias, 7);
      expect(p.jornadaHoras, 12);
      expect(p.mudancaMin, 15);
      expect(p.faixasSimultaneas, 10);
      expect(p.janelaFornecimentoHorasDia, 11);
      expect(p.inicioFornecimentoH, 6);

      // Limpar os opcionais volta o estado para null, sem reaproveitar valor.
      for (final chave in [
        'areaUtilM2',
        'alturaDiqueM',
        'laminaSuperficialM',
        'uccPercentual',
        'upmpPercentual',
        'densidadeGcm3',
        'rho1F02',
        'rho2F02',
        'vmaxF02',
        'rInicial',
        'corteEnsaioMin',
        'vazaoDisponivelLs',
        'periodoDias',
        'jornadaHoras',
        'mudancaMin',
        'faixasSimultaneas',
        'janelaFornecimentoHorasDia',
        'inicioFornecimentoH',
      ]) {
        _setNumero(container, chave, '');
      }
      final limpo = container.read(projetoFaixaProvider);
      expect(limpo.areaUtilM2, isNull);
      expect(limpo.alturaDiqueM, isNull);
      expect(limpo.laminaSuperficialM, isNull);
      expect(limpo.agronomia?.uccPercentual, isNull);
      expect(limpo.agronomia?.upmpPercentual, isNull);
      expect(limpo.agronomia?.densidadeGcm3, isNull);
      expect(limpo.rho1F02, isNull);
      expect(limpo.rho2F02, isNull);
      expect(limpo.vmaxF02, isNull);
      expect(limpo.rInicial, isNull);
      expect(limpo.corteEnsaioMin, isNull);
      expect(limpo.vazaoDisponivelLs, isNull);
      expect(limpo.periodoDias, isNull);
      expect(limpo.jornadaHoras, isNull);
      expect(limpo.mudancaMin, isNull);
      expect(limpo.faixasSimultaneas, isNull);
      expect(limpo.janelaFornecimentoHorasDia, isNull);
      expect(limpo.inicioFornecimentoH, isNull);
    });
  });

  group('validadores dos campos da tela', () {
    testWidgets('área: obrigatório, zero permitido só onde declarado', (
      tester,
    ) async {
      await montar(tester);
      await irPara(tester, 0);

      await digitar(tester, const ValueKey('comprimentoAreaM'), '0');
      await tocarConfirmar(tester);
      expect(find.text('Use valor positivo'), findsOneWidget);

      await digitar(tester, const ValueKey('comprimentoAreaM'), '400');
      await digitar(tester, const ValueKey('areaUtilM2'), '999999');
      await tocarConfirmar(tester);
      expect(
        find.text('Área útil não pode exceder a área bruta'),
        findsOneWidget,
      );

      await digitar(tester, const ValueKey('areaUtilM2'), '');
      await digitar(tester, const ValueKey('baseTransversalM'), '');
      await tocarConfirmar(tester);
      expect(find.text('Informe um número válido'), findsOneWidget);

      await digitar(tester, const ValueKey('baseTransversalM'), '10');
      await digitar(tester, const ValueKey('desnivelLongitudinalM'), '-1');
      await tocarConfirmar(tester);
      expect(find.text('Use zero ou valor positivo'), findsOneWidget);

      await digitar(tester, const ValueKey('desnivelLongitudinalM'), '0,8');
      await tocarConfirmar(tester);
      expect(find.text('Confirmada'), findsOneWidget);
    });

    testWidgets('solo: a < 1, k > 0 e VIB não negativo', (tester) async {
      await montar(tester);
      await irPara(tester, 2);

      await digitar(tester, const ValueKey('a-1'), '1');
      await tocarConfirmar(tester);
      expect(find.text('O expoente deve ser menor que 1'), findsOneWidget);

      await digitar(tester, const ValueKey('a-1'), '0,45');
      await digitar(tester, const ValueKey('k-1'), '0');
      await tocarConfirmar(tester);
      expect(find.text('Use valor positivo'), findsOneWidget);

      await digitar(tester, const ValueKey('k-1'), '0,0034');
      await digitar(tester, const ValueKey('vibMMin-1'), '-0,1');
      await tocarConfirmar(tester);
      expect(find.text('Use zero ou valor positivo'), findsOneWidget);

      await digitar(tester, const ValueKey('vibMMin-1'), '0');
      await tocarConfirmar(tester);
      expect(find.text('Confirmada'), findsOneWidget);
    });

    testWidgets('cultura: fração até 1 e Kc positivo', (tester) async {
      await montar(tester);
      await irPara(tester, 3);

      await digitar(tester, const ValueKey('fracaoDisponivel-0'), '1,5');
      await tocarConfirmar(tester);
      expect(find.text('Use fração até 1'), findsOneWidget);

      await digitar(tester, const ValueKey('fracaoDisponivel-0'), '0,5');
      await digitar(tester, const ValueKey('kc-0'), '0');
      await tocarConfirmar(tester);
      expect(find.text('Use valor positivo'), findsOneWidget);
    });

    testWidgets('IRN informada é obrigatória e some no modo calculado', (
      tester,
    ) async {
      await montar(tester);
      await irPara(tester, 4);
      expect(find.byKey(const ValueKey('irnMm')), findsOneWidget);

      await digitar(tester, const ValueKey('irnMm'), '');
      await tocarConfirmar(tester);
      expect(find.text('Informe um número válido'), findsOneWidget);

      await digitar(tester, const ValueKey('irnMm'), '56');
      await escolherNoDropdown<OrigemIrnFaixa>(
        tester,
        'Origem da IRN',
        'Calculada a partir de solo, raízes e demanda climática',
      );
      expect(find.byKey(const ValueKey('irnMm')), findsNothing);
      expect(find.textContaining('IRN calculada:'), findsOneWidget);
    });

    testWidgets('avanço: ρ2 = 2 é bloqueado na própria etapa', (tester) async {
      await montar(tester);
      await irPara(tester, 5);
      await digitar(tester, const ValueKey('rho2F02'), '2');
      await tocarConfirmar(tester);
      expect(
        find.text('ρ2 não pode ser 2 na forma transcrita'),
        findsOneWidget,
      );
    });

    testWidgets('operação: inteiros, dias distintos e dentro do PI', (
      tester,
    ) async {
      final container = await montar(tester);
      await irPara(tester, 6);

      await digitar(tester, const ValueKey('periodoDias'), '2,5');
      await tocarConfirmar(tester);
      expect(find.text('Informe um número inteiro'), findsOneWidget);

      await digitar(tester, const ValueKey('periodoDias'), '7');
      await digitar(tester, const ValueKey('faixasSimultaneas'), '2,5');
      await tocarConfirmar(tester);
      expect(find.text('Informe um número inteiro'), findsOneWidget);

      await digitar(tester, const ValueKey('faixasSimultaneas'), '2');

      await digitar(tester, const ValueKey('inicioFornecimentoH'), '24');
      await tocarConfirmar(tester);
      expect(find.text('Use um horário entre 0 e 24 h'), findsOneWidget);

      await digitar(tester, const ValueKey('inicioFornecimentoH'), '20');
      await digitar(tester, const ValueKey('janelaFornecimentoHorasDia'), '8');
      await tocarConfirmar(tester);
      expect(
        find.text('A janela não pode ultrapassar o dia civil'),
        findsWidgets,
      );

      await digitar(tester, const ValueKey('janelaFornecimentoHorasDia'), '2');
      await digitar(tester, const ValueKey('diasFornecimento'), '1, 1');
      await tocarConfirmar(tester);
      expect(find.text('Informe dias distintos dentro do PI'), findsOneWidget);

      await digitar(tester, const ValueKey('diasFornecimento'), '1, 3, 8');
      await tocarConfirmar(tester);
      expect(find.text('Informe dias distintos dentro do PI'), findsOneWidget);

      await digitar(tester, const ValueKey('diasFornecimento'), '1, 3, 5');
      await tocarConfirmar(tester);
      expect(find.text('Confirmada'), findsOneWidget);
      expect(container.read(projetoFaixaProvider).diasFornecimento, [1, 3, 5]);
    });
  });

  group('campos de texto, seleção e condicionais', () {
    testWidgets('textos livres persistem no estado', (tester) async {
      final container = await montar(tester);

      await irPara(tester, 0);
      await tester.enterText(
        find.descendant(
          of: campoComRotulo('Orientação da área (opcional)'),
          matching: find.byType(TextFormField),
        ),
        'Norte–Sul',
      );
      await tester.pumpAndSettle();
      expect(container.read(projetoFaixaProvider).orientacaoArea, 'Norte–Sul');

      await irPara(tester, 1);
      await tester.enterText(
        find.descendant(
          of: campoComRotulo('Tipo de dique (registro construtivo opcional)'),
          matching: find.byType(TextFormField),
        ),
        'terra compactada',
      );
      await tester.pumpAndSettle();
      expect(
        container.read(projetoFaixaProvider).tipoDique,
        'terra compactada',
      );

      await irPara(tester, 5);
      for (final (rotulo, campo) in [
        ('Unidade de Vmax', 'unidadeVmaxF02'),
        (
          'Referência do relógio do ensaio (opcional)',
          'referenciaRelogioEnsaio',
        ),
        ('Observações de campo (opcional)', 'observacoesEnsaio'),
      ]) {
        await tester.enterText(
          find.descendant(
            of: campoComRotulo(rotulo),
            matching: find.byType(TextFormField),
          ),
          'texto de $campo',
        );
        await tester.pumpAndSettle();
      }
      final p = container.read(projetoFaixaProvider);
      expect(p.unidadeVmaxF02, 'texto de unidadeVmaxF02');
      expect(p.referenciaRelogioEnsaio, 'texto de referenciaRelogioEnsaio');
      expect(p.observacoesEnsaio, 'texto de observacoesEnsaio');
    });

    testWidgets('perfil longitudinal aceita linhas válidas e acusa erro', (
      tester,
    ) async {
      final container = await montar(tester);
      await irPara(tester, 0);

      await digitar(
        tester,
        const ValueKey('perfilLongitudinal'),
        '0;0,8\n200;0,4\n400;0',
      );
      expect(container.read(projetoFaixaProvider).perfilLongitudinal.length, 3);
      expect(container.read(projetoFaixaProvider).impedimento, isNull);
      await tocarConfirmar(tester);
      expect(find.text('Confirmada'), findsOneWidget);

      await digitar(tester, const ValueKey('perfilLongitudinal'), '0;0,8\n200');
      expect(find.text('Use distância;cota, ambas em metros.'), findsOneWidget);
      // Mesmo com erro, a última lista válida permanece no estado, mas a etapa
      // não pode continuar confirmada (regressão do fluxo de confirmação).
      expect(container.read(projetoFaixaProvider).perfilLongitudinal.length, 3);
      expect(find.text('Confirmada'), findsNothing);
      expect(find.text('Confirmar'), findsOneWidget);
    });

    testWidgets('estacas aceita 2 ou 3 colunas e acusa formato inválido', (
      tester,
    ) async {
      final container = await montar(tester);
      await irPara(tester, 5);

      await digitar(
        tester,
        const ValueKey('estacas'),
        '0;0;0\n100;30;150\n200;70;190\n300;120;240\n400;180;300',
      );
      final estacas = container.read(projetoFaixaProvider).estacas;
      expect(estacas.length, 5);
      expect(estacas.last.recessaoMin, 300);
      await tocarConfirmar(tester);
      expect(find.text('Confirmada'), findsOneWidget);

      await digitar(tester, const ValueKey('estacas'), '0;0;0;extra');
      expect(
        find.text('Revise as estacas: use x; avanço; recessão (opcional).'),
        findsOneWidget,
      );
      // O estado guardado continua com a última medição válida, mas a etapa
      // confirmada é reaberta porque o texto atual está inválido.
      expect(container.read(projetoFaixaProvider).estacas.length, 5);
      expect(find.text('Confirmada'), findsNothing);
    });

    testWidgets('data ISO valida e invalida o campo', (tester) async {
      final container = await montar(tester);
      await irPara(tester, 5);
      final campo = find.descendant(
        of: campoComRotulo('Data do ensaio (opcional)'),
        matching: find.byType(TextFormField),
      );

      await tester.enterText(campo, '2025-02-30');
      await tester.pumpAndSettle();
      await tocarConfirmar(tester);
      expect(find.text('Use uma data ISO válida'), findsOneWidget);
      expect(container.read(projetoFaixaProvider).dataEnsaioIso, '2025-02-30');
      await tester.pumpAndSettle();

      await tester.enterText(campo, '2025-09-29');
      await tester.pumpAndSettle();
      expect(container.read(projetoFaixaProvider).dataEnsaioIso, '2025-09-29');
    });

    testWidgets('cenário de infiltração relê k, a e VIB na tela', (
      tester,
    ) async {
      final container = await montar(
        tester,
        projeto: ProjetoFaixa.ilustrativo.copyWith(
          cenarioInfiltracao: CenarioInfiltracaoFaixa.terceira,
        ),
      );
      await irPara(tester, 2);
      expect(textoDe(tester, const ValueKey('k-1')), '0.0034');

      // Trocar para "primeira" guarda a terceira e limpa os coeficientes.
      await escolherNoDropdown<CenarioInfiltracaoFaixa>(
        tester,
        'Cenário de infiltração',
        'Primeira irrigação',
      );
      expect(container.read(projetoFaixaProvider).k, isNull);
      expect(textoDe(tester, const ValueKey('k-0')), '');

      await digitar(tester, const ValueKey('k-0'), '0,005');
      await digitar(tester, const ValueKey('a-0'), '0,55');
      await digitar(tester, const ValueKey('vibMMin-0'), '0,0003');

      // Voltar para a terceira restaura os dados que estavam ativos antes.
      await escolherNoDropdown<CenarioInfiltracaoFaixa>(
        tester,
        'Cenário de infiltração',
        'Terceira irrigação',
      );
      expect(container.read(projetoFaixaProvider).k, closeTo(.0034, 1e-12));
      expect(textoDe(tester, const ValueKey('k-1')), '0.0034');
      expect(textoDe(tester, const ValueKey('a-1')), '0.45');
      expect(container.read(projetoFaixaProvider).dadosPrimeira?.k, .005);
    });

    testWidgets('cobertura, textura, Marr, origem e jusante atualizam estado', (
      tester,
    ) async {
      final container = await montar(tester);
      await irPara(tester, 1);
      await escolherNoDropdown<CondicaoJusanteFaixa>(
        tester,
        'Condição de jusante',
        'Fechada — não simulável',
      );
      expect(
        container.read(projetoFaixaProvider).jusante,
        CondicaoJusanteFaixa.fechada,
      );

      await irPara(tester, 2);
      await escolherNoDropdown<CoberturaFaixa>(
        tester,
        'Cobertura',
        'Cobertura total informada',
      );
      expect(
        container.read(projetoFaixaProvider).cobertura,
        CoberturaFaixa.coberturaTotal,
      );

      await escolherNoDropdown<TexturaSolo>(
        tester,
        'Textura para consulta Marr (opcional)',
        'Muito fina',
      );
      expect(
        container.read(projetoFaixaProvider).textura,
        TexturaSolo.muitoFina,
      );
      // S0 = 0,8/400 = 0,2% → linha Marr 0,15–0,6%.
      expect(find.textContaining('Marr ·'), findsOneWidget);
    });

    testWidgets('predefinição de cultura preenche os campos e o estado', (
      tester,
    ) async {
      final container = await montar(tester);
      await irPara(tester, 3);

      await escolherNoDropdown<CropPreset?>(
        tester,
        'Predefinição de cultura',
        'Milho',
      );
      final p = container.read(projetoFaixaProvider);
      expect(p.cultura, 'Milho');
      expect(p.agronomia?.kc, 1.2);
      expect(p.agronomia?.espacamentoFileirasM, .8);
      expect(p.agronomia?.espacamentoPlantasM, .2);
      expect(p.agronomia?.profundidadeRaizesCm, 100);
      expect(p.agronomia?.fracaoAguaDisponivel, .55);
      expect(textoDe(tester, const ValueKey('kc-1')), '1.2');
    });

    testWidgets('corte antecipado bloqueia o cálculo e mostra aviso', (
      tester,
    ) async {
      final container = await montar(tester);
      await irPara(tester, 5);

      await escolherNoDropdown<double?>(
        tester,
        'Referência de corte antecipado (condicional)',
        '3/4 de L',
      );
      expect(container.read(projetoFaixaProvider).fracaoCortePlanejada, .75);
      expect(
        find.textContaining('antecipa o corte em relação ao avanço completo'),
        findsOneWidget,
      );
      expect(
        container.read(projetoFaixaProvider).impedimento?.status,
        StatusValidacao.modeloNaoImplementado,
      );
    });
  });

  group('validação de data do ensaio', () {
    test('aceita datas civis reais e rejeita normalizações do DateTime', () {
      expect(dataIsoFaixaValida('2024-02-29'), isTrue);
      expect(dataIsoFaixaValida('2025-12-31'), isTrue);
      expect(dataIsoFaixaValida('2025-02-29'), isFalse);
      expect(dataIsoFaixaValida('2025-02-30'), isFalse);
      expect(dataIsoFaixaValida('2025-04-31'), isFalse);
      expect(dataIsoFaixaValida('2025-13-01'), isFalse);
      expect(dataIsoFaixaValida('2025-00-10'), isFalse);
      expect(dataIsoFaixaValida('2025-1-1'), isFalse);
      expect(dataIsoFaixaValida(''), isFalse);
      expect(dataIsoFaixaValida(null), isFalse);
    });

    test('data inexistente impede o modelo mesmo sendo parseável', () {
      expect(
        ProjetoFaixa.ilustrativo
            .copyWith(dataEnsaioIso: '2025-02-30')
            .impedimento
            ?.status,
        StatusValidacao.entradaInvalida,
      );
      expect(
        ProjetoFaixa.ilustrativo
            .copyWith(dataEnsaioIso: '2025-02-28')
            .impedimento,
        isNull,
      );
    });
  });
}

/// Limpa/atualiza um campo numérico direto no controlador (usado para exercitar
/// a limpeza sem depender de rolagem até cada etapa).
void _setNumero(ProviderContainer container, String campo, String texto) {
  container.read(projetoFaixaProvider.notifier).setNumero(campo, texto);
}
