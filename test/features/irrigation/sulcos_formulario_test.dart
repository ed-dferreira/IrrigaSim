// Testes de formulário da tela de irrigação por sulcos: cada campo editável,
// cada subtipo, validação, sincronização com o estado, foco e cálculo.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:irrigasim/app/router/app_routes.dart';
import 'package:irrigasim/features/irrigacao_sulcos/models/tabela_corrugados.dart';
import 'package:irrigasim/features/irrigacao_sulcos/models/tipo_sulco_info.dart';
import 'package:irrigasim/features/irrigacao_sulcos/viewmodels/controlador_parametros_sulco.dart';
import 'package:irrigasim/features/irrigacao_sulcos/views/project_screen.dart';
import 'package:irrigasim/features/irrigacao_sulcos/views/tipo_sulco_screen.dart';
import 'package:irrigasim/shared/clima/models/clima_demanda.dart';
import 'package:irrigasim/shared/cultura/models/crop_presets.dart';
import 'package:irrigasim/shared/irrigacao/models/irrigation_parameters.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ControladorParametrosSulco> montarProjeto(
    WidgetTester tester, {
    ControladorParametrosSulco? controller,
  }) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final c = controller ?? ControladorParametrosSulco();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [provedorParametrosSulco.overrideWith((ref) => c)],
        child: const MaterialApp(home: ProjectScreen()),
      ),
    );
    await tester.pumpAndSettle();
    return c;
  }

  Future<void> avancarAte(WidgetTester tester, String marcador) async {
    for (var tentativa = 0; tentativa < 8; tentativa++) {
      if (find.text(marcador).evaluate().isNotEmpty) return;
      final proximo = find.text('Próximo');
      expect(proximo, findsWidgets);
      await tester.ensureVisible(proximo.first);
      await tester.pumpAndSettle();
      await tester.tap(proximo.first);
      await tester.pumpAndSettle();
    }
    fail('Etapa com marcador "$marcador" não foi alcançada.');
  }

  Future<void> confirmar(WidgetTester tester) async {
    final confirmar = find.text('Confirmar');
    await tester.ensureVisible(confirmar.first);
    await tester.pumpAndSettle();
    await tester.tap(confirmar.first);
    await tester.pumpAndSettle();
  }

  Future<void> tocar(WidgetTester tester, String texto) async {
    final alvo = find.text(texto).last;
    await tester.ensureVisible(alvo);
    await tester.pumpAndSettle();
    await tester.tap(alvo);
    await tester.pumpAndSettle();
  }

  String textoDoCampo(WidgetTester tester, Key key) {
    final campo = tester.widget<TextFormField>(find.byKey(key));
    return campo.controller?.text ?? campo.initialValue ?? '';
  }

  group('subtítulos e presets dos seis tipos', () {
    for (final tipo in TipoSulco.values) {
      testWidgets('${tipo.displayName} abre o projeto com o preset', (
        tester,
      ) async {
        final controller = ControladorParametrosSulco();
        final router = GoRouter(
          initialLocation: AppRoutes.sulcosTipo,
          routes: [
            GoRoute(
              path: AppRoutes.sulcosTipo,
              builder: (_, _) => const TipoSulcoScreen(),
            ),
            GoRoute(
              path: AppRoutes.sulcosProjeto,
              builder: (_, _) => const ProjectScreen(),
            ),
          ],
        );
        addTearDown(router.dispose);

        tester.view.physicalSize = const Size(1200, 2400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              provedorParametrosSulco.overrideWith((ref) => controller),
            ],
            child: MaterialApp.router(routerConfig: router),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Selecione o Tipo de Sulco'), findsOneWidget);
        final cartao = find.text(tipo.displayName);
        await tester.ensureVisible(cartao);
        await tester.pumpAndSettle();
        await tester.tap(cartao);
        await tester.pumpAndSettle();

        expect(controller.state.tipoSulco, tipo);
        expect(find.text('Dimensões e operação do sulco'), findsOneWidget);
        expect(find.text(tipo.displayName), findsWidgets);
        expect(controller.state.comprimento, greaterThan(0));
        expect(controller.state.tempoAvancoFinalMin, greaterThan(0));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('contorno expõe o declive da encosta', (tester) async {
      final controller = ControladorParametrosSulco()
        ..definirTipoSulco(TipoSulco.sulcos_contorno);
      await montarProjeto(tester, controller: controller);

      expect(find.text('Declives distintos em contorno'), findsOneWidget);
      final campo = find.byKey(const ValueKey('decliveEncostaPercent'));
      expect(campo, findsOneWidget);
      await tester.enterText(campo, '1.0');
      await tester.pumpAndSettle();
      expect(controller.state.decliveEncostaPercent, closeTo(1.0, 1e-9));
    });

    for (final tipo in [
      TipoSulco.sulcos_nivel_tabuleiros,
      TipoSulco.sulcos_nivel_fechados,
      TipoSulco.sulcos_em_zigue_zague,
    ]) {
      testWidgets('${tipo.displayName} mostra o card de dados de simulação', (
        tester,
      ) async {
        final controller = ControladorParametrosSulco()..definirTipoSulco(tipo);
        await montarProjeto(tester, controller: controller);
        expect(find.text('Dados de simulação'), findsOneWidget);
        expect(find.text('Comprimento:'), findsWidgets);
        expect(find.text('Avanço até o final'), findsWidgets);
      });
    }
  });

  group('tabela de corrugados (p.9)', () {
    testWidgets('consulta literal e célula ausente', (tester) async {
      final controller = ControladorParametrosSulco()
        ..definirTipoSulco(TipoSulco.sulcos_corrugados);
      tester.view.physicalSize = const Size(1100, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            provedorParametrosSulco.overrideWith((ref) => controller),
          ],
          child: const MaterialApp(home: TipoSulcoScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tocar(tester, 'Consultar tabela de corrugados (p.9)');
      expect(find.text('Corrugados · tabela p.9'), findsOneWidget);
      expect(
        find.text('Comprimento: 180 m · Espaçamento: 0.75 m'),
        findsOneWidget,
      );

      final dropdowns = find.byType(DropdownButtonFormField<int>);
      await tester.tap(dropdowns.first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('10%').last);
      await tester.pumpAndSettle();

      final textura = find.byType(DropdownButtonFormField<TexturaCorrugado>);
      await tester.tap(textura);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Grossa').last);
      await tester.pumpAndSettle();

      expect(find.text('Célula não informada na aula.'), findsOneWidget);
      await tester.tap(find.text('Fechar'));
      await tester.pumpAndSettle();
      expect(find.text('Corrugados · tabela p.9'), findsNothing);
    });
  });

  group('validação da etapa Área/Geometria', () {
    testWidgets('comprimento zero bloqueia a confirmação', (tester) async {
      await montarProjeto(tester);
      final campo = find.byKey(const ValueKey('comprimento'));
      await tester.enterText(campo, '0');
      await tester.pumpAndSettle();
      await confirmar(tester);
      expect(find.text('Use um valor maior que zero'), findsOneWidget);
      expect(find.text('Confirmada'), findsNothing);
    });

    testWidgets('editar um campo confirmado invalida a confirmação', (
      tester,
    ) async {
      final controller = await montarProjeto(tester);
      await confirmar(tester);
      expect(find.text('Confirmada'), findsOneWidget);

      await tester.enterText(find.byKey(const ValueKey('comprimento')), '250');
      await tester.pumpAndSettle();
      expect(find.text('Confirmada'), findsNothing);
      expect(find.text('Confirmar'), findsWidgets);
      expect(controller.state.comprimento, closeTo(250, 1e-9));
    });

    testWidgets('campos opcionais em branco não bloqueiam', (tester) async {
      await montarProjeto(tester);
      expect(textoDoCampo(tester, const ValueKey('larguraSulcoM')), isEmpty);
      expect(
        textoDoCampo(tester, const ValueKey('profundidadeSulcoM')),
        isEmpty,
      );
      await confirmar(tester);
      expect(find.text('Confirmada'), findsOneWidget);
    });

    testWidgets('desnível zero é aceito para sulco em nível', (tester) async {
      await montarProjeto(tester);
      await tester.enterText(find.byKey(const ValueKey('desnivelM')), '0');
      await tester.pumpAndSettle();
      await confirmar(tester);
      expect(find.text('Confirmada'), findsOneWidget);
    });

    testWidgets('recomendação atualiza o comprimento exibido', (tester) async {
      final controller = await montarProjeto(tester);
      await tester.enterText(
        find.byKey(const ValueKey('comprimentoMaximoTerrenoM')),
        '300',
      );
      await tester.pumpAndSettle();

      await tocar(tester, 'Avaliar candidatos pela eficiência');
      expect(controller.state.comprimento, closeTo(300, 1e-9));
      expect(
        textoDoCampo(tester, const ValueKey('comprimento')),
        '300',
        reason: 'o campo deve refletir o valor programático',
      );
    });
  });

  group('validação da etapa Solo', () {
    testWidgets('expoente acumulado precisa ser menor que 1', (tester) async {
      await montarProjeto(tester);
      await avancarAte(tester, 'Textura do solo');
      await tester.enterText(find.byKey(const ValueKey('a')), '1.2');
      await tester.pumpAndSettle();
      await confirmar(tester);
      expect(find.text('O expoente deve ser menor que 1'), findsOneWidget);
    });

    testWidgets('coeficiente de infiltração positivo é obrigatório', (
      tester,
    ) async {
      await montarProjeto(tester);
      await avancarAte(tester, 'Textura do solo');
      await tester.enterText(find.byKey(const ValueKey('k')), '-1');
      await tester.pumpAndSettle();
      await confirmar(tester);
      expect(find.text('Use um valor maior que zero'), findsOneWidget);
    });
  });

  group('formulário de cultura', () {
    testWidgets('predefinição preenche todos os campos e remonta a grade', (
      tester,
    ) async {
      final controller = await montarProjeto(tester);
      await avancarAte(tester, 'Cultura e sistema radicular');

      final seletor = find.byType(DropdownButtonFormField<CropPreset?>);
      await tester.tap(seletor);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Milho').last);
      await tester.pumpAndSettle();

      expect(controller.state.revisaoCultura, greaterThan(0));
      expect(controller.state.nomeCultura, 'Milho');
      expect(controller.state.kc, closeTo(1.2, 1e-9));
      expect(controller.state.espacamentoFileirasM, closeTo(0.8, 1e-9));
      expect(controller.state.espacamentoPlantasM, closeTo(0.2, 1e-9));
      expect(controller.state.profundidadeRaizesCm, closeTo(100, 1e-9));
      expect(controller.state.fracaoAguaDisponivel, closeTo(0.55, 1e-9));

      // A grade foi remontada com os valores da predefinição.
      expect(textoDoCampo(tester, const ValueKey('kc-1')), '1.2');
      expect(
        textoDoCampo(tester, const ValueKey('profundidadeRaizesCm-1')),
        '100',
      );
    });

    testWidgets('digitar Kc preserva o foco do campo', (tester) async {
      await montarProjeto(tester);
      await avancarAte(tester, 'Cultura e sistema radicular');
      final campo = find.byKey(const ValueKey('kc-0'));
      await tester.tap(campo);
      await tester.pumpAndSettle();
      await tester.enterText(campo, '1.5');
      await tester.pumpAndSettle();

      final editable = tester.widget<EditableText>(
        find.descendant(of: campo, matching: find.byType(EditableText)),
      );
      expect(editable.focusNode.hasFocus, isTrue);
      expect(editable.controller.text, '1.5');
    });

    testWidgets('Kc acima de 1,4 e fração acima de 1 bloqueiam', (
      tester,
    ) async {
      await montarProjeto(tester);
      await avancarAte(tester, 'Cultura e sistema radicular');

      await tester.enterText(find.byKey(const ValueKey('kc-0')), '2');
      await tester.pumpAndSettle();
      await confirmar(tester);
      expect(find.text('O valor máximo é 1,4'), findsOneWidget);

      await tester.enterText(find.byKey(const ValueKey('kc-0')), '1');
      await tester.enterText(
        find.byKey(const ValueKey('fracaoDisponivel-0')),
        '1.5',
      );
      await tester.pumpAndSettle();
      await confirmar(tester);
      expect(find.text('Use fração até 1'), findsOneWidget);
    });
  });

  group('formulário de clima', () {
    testWidgets('alterna Blaney–Criddle e dados manuais', (tester) async {
      await montarProjeto(tester);
      await avancarAte(tester, 'Clima e demanda hídrica');

      await tocar(tester, 'Blaney–Criddle');
      expect(find.byKey(const ValueKey('temperaturaMediaC')), findsOneWidget);
      expect(find.byKey(const ValueKey('latitudeGraus')), findsOneWidget);
      expect(find.text('Mês de referência'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('temperaturaMediaC')),
        '25',
      );
      await tester.enterText(
        find.byKey(const ValueKey('latitudeGraus')),
        '-23.5',
      );
      await tester.pumpAndSettle();
      final mes = find.byType(DropdownButtonFormField<int>);
      await tester.tap(mes);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Janeiro').last);
      await tester.pumpAndSettle();
      expect(find.textContaining('ETo estimada:'), findsOneWidget);

      await tocar(tester, 'Informar dados');
      expect(
        find.byKey(const ValueKey('evapotranspiracaoMmDia')),
        findsOneWidget,
      );

      await tester.tap(find.byType(DropdownButtonFormField<MetodoEtc>));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Informar ETo').last);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('etoMmDia')), findsOneWidget);
    });

    testWidgets('chuva provável não é tratada como efetiva', (tester) async {
      await montarProjeto(tester);
      await avancarAte(tester, 'Clima e demanda hídrica');
      await tester.tap(find.byType(DropdownButtonFormField<OrigemChuva>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Provável (não convertida em efetiva)').last);
      await tester.pumpAndSettle();

      expect(
        find.textContaining('não pode ser subtraída da ETc'),
        findsOneWidget,
      );
      expect(find.text('Precipitação provável (não é Pef)'), findsOneWidget);
    });
  });

  group('formulário de origem do avanço', () {
    testWidgets('estimativa mostra k, b e X; ensaio mostra editores', (
      tester,
    ) async {
      final controller = await montarProjeto(tester);
      await avancarAte(tester, 'Origem do avanço');

      expect(find.byKey(const ValueKey('coeficienteAvancoK')), findsOneWidget);
      expect(find.byKey(const ValueKey('expoenteAvancoB')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('distanciaReferenciaAvancoM')),
        findsOneWidget,
      );

      await tocar(tester, 'Ensaio de campo');
      expect(find.text('Número de estacas medidas'), findsOneWidget);
      expect(find.text('Distância entre estacas'), findsOneWidget);

      await tester.enterText(find.byKey(const ValueKey('estacasCount')), '3');
      await tester.enterText(
        find.byKey(const ValueKey('estacasSpacing')),
        '50',
      );
      await tester.enterText(
        find.byKey(const ValueKey('estacasTimes')),
        '20\n40\n60',
      );
      await tester.pumpAndSettle();

      expect(controller.state.pontosEnsaioAvanco, hasLength(4));
      expect(
        controller.state.pontosEnsaioAvanco.last.distanciaM,
        closeTo(150, 1e-9),
      );
      expect(
        controller.state.pontosEnsaioAvanco.last.tempoMin,
        closeTo(60, 1e-9),
      );

      await tocar(tester, 'Mínimos quadrados');
      expect(find.textContaining('regressão log-log'), findsOneWidget);
    });

    testWidgets('ensaio de erosão registra vazão, condições e observação', (
      tester,
    ) async {
      final controller = await montarProjeto(tester);
      await avancarAte(tester, 'Origem do avanço');

      await tocar(tester, 'Registrar ensaio de erosão');
      expect(find.text('Vazão ensaiada (L/s)'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('erosaoVazao')), '1.2');
      await tester.enterText(
        find.byKey(const ValueKey('erosaoCondicoes')),
        'Solo médio, seção V',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Erosão observada em campo'));
      await tester.pumpAndSettle();

      expect(controller.state.ensaioErosao, isNotNull);
      expect(controller.state.ensaioErosao!.vazaoLs, closeTo(1.2, 1e-9));
      expect(controller.state.ensaioErosao!.condicoes, contains('seção V'));
      expect(controller.state.ensaioErosao!.erosaoObservada, isTrue);

      await tocar(tester, 'Remover ensaio de erosão');
      expect(controller.state.ensaioErosao, isNull);
    });

    testWidgets('recessão medida é interpretada por estaca', (tester) async {
      final controller = await montarProjeto(tester);
      await avancarAte(tester, 'Origem do avanço');
      await tocar(tester, 'Recessão medida');
      await tester.enterText(
        find.byKey(const ValueKey('recessaoText')),
        '0; 210\n50; 225\n100; 240',
      );
      await tester.pumpAndSettle();

      expect(controller.state.medicoesRecessao, hasLength(3));
      expect(controller.state.medicoesRecessao.last.distanciaM, 100);
      expect(controller.state.medicoesRecessao.last.instanteRecessaoMin, 240);
    });
  });

  group('formulário de operação', () {
    testWidgets('vazão constante mostra os campos operacionais base', (
      tester,
    ) async {
      await montarProjeto(tester);
      await avancarAte(tester, 'Manejo da aplicação');
      expect(find.byKey(const ValueKey('tempoAplicacao')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('periodoIrrigacaoDias')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('tempoMudancaParcelaMin')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('jornadaDiariaH')), findsOneWidget);
      expect(find.byKey(const ValueKey('perdasConducaoLs')), findsOneWidget);
      expect(find.byKey(const ValueKey('vazaoDisponivelLps')), findsOneWidget);
    });

    testWidgets('vazão reduzida troca a origem e exibe os campos certos', (
      tester,
    ) async {
      final controller = await montarProjeto(tester);
      await avancarAte(tester, 'Manejo da aplicação');
      await tocar(tester, 'Vazão reduzida após avanço');

      expect(find.text('Origem da vazão reduzida'), findsOneWidget);
      expect(find.byKey(const ValueKey('tempoMudancaMin')), findsOneWidget);

      await tester.tap(
        find.byType(DropdownButtonFormField<OrigemVazaoReduzida>),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vazão informada').last);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('vazaoReduzidaLs')), findsOneWidget);

      await tester.tap(
        find.byType(DropdownButtonFormField<OrigemVazaoReduzida>),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('VIB · F23').last);
      await tester.pumpAndSettle();
      expect(controller.state.origemVazaoReduzida, OrigemVazaoReduzida.vib);
      expect(find.byKey(const ValueKey('vib')), findsOneWidget);
      expect(find.text('Aplicar fator 1,1 à estimativa F23'), findsOneWidget);

      await tester.tap(
        find.byType(DropdownButtonFormField<OrigemVazaoReduzida>),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Estacas medidas · F24 (p.96)').last);
      await tester.pumpAndSettle();
      expect(find.textContaining('F24 integra VI(x)'), findsOneWidget);
    });

    testWidgets('surge flow mostra ciclo e pausa', (tester) async {
      await montarProjeto(tester);
      await avancarAte(tester, 'Manejo da aplicação');
      await tocar(tester, 'Surtirção (surge flow)');
      expect(find.byKey(const ValueKey('cicloSurtirMin')), findsOneWidget);
      expect(find.text('Duração do ciclo (aplicação)'), findsOneWidget);
      expect(find.text('Duração da pausa'), findsOneWidget);
    });

    testWidgets('período de irrigação exige número inteiro', (tester) async {
      await montarProjeto(tester);
      await avancarAte(tester, 'Manejo da aplicação');
      await tester.enterText(
        find.byKey(const ValueKey('periodoIrrigacaoDias')),
        '2.5',
      );
      await tester.pumpAndSettle();
      await confirmar(tester);
      expect(
        find.text('Informe o período como número inteiro de dias'),
        findsOneWidget,
      );
    });
  });

  group('dimensionamento por Criddle e revisão', () {
    testWidgets('Criddle calcula comprimento e mostra To/Ta na tela', (
      tester,
    ) async {
      final controller = await montarProjeto(tester);
      await tocar(tester, 'Dimensionar por Criddle');
      expect(controller.state.dimensionarComprimentoCriddle, isTrue);

      expect(find.text('Dimensionamento por Criddle'), findsOneWidget);
      expect(find.text('Comprimento dimensionado por Criddle'), findsOneWidget);
      expect(
        controller.state.tempoAvancoFinalMin,
        closeTo(controller.state.tempoAplicacao / 4, 1e-6),
      );

      await avancarAte(tester, 'Manejo da aplicação');
      expect(find.text('Tempo de oportunidade (To)'), findsOneWidget);
    });

    testWidgets(
      'revisão lista os dados preenchidos e bloqueia sem confirmação',
      (tester) async {
        await montarProjeto(tester);
        await tocar(tester, 'Pular para revisão');
        expect(find.text('Revisão antes de calcular'), findsOneWidget);
        expect(find.text('Etapas pendentes de confirmação'), findsOneWidget);

        final calcular = find.text('Calcular projeto');
        await tester.ensureVisible(calcular);
        await tester.pumpAndSettle();
        await tester.tap(calcular);
        await tester.pumpAndSettle();
        expect(find.text('Resultados do projeto'), findsNothing);
      },
    );
  });

  group('fluxo completo dos seis subtipos', () {
    for (final tipo in TipoSulco.values) {
      testWidgets('${tipo.displayName} percorre as 7 etapas até calcular', (
        tester,
      ) async {
        final controller = ControladorParametrosSulco()..definirTipoSulco(tipo);
        final router = GoRouter(
          initialLocation: AppRoutes.sulcosProjeto,
          routes: [
            GoRoute(
              path: AppRoutes.sulcosProjeto,
              builder: (_, _) => const ProjectScreen(),
            ),
            GoRoute(
              path: AppRoutes.sulcosResultados,
              builder: (_, _) => const Scaffold(body: Text('Resultados')),
            ),
          ],
        );
        addTearDown(router.dispose);

        tester.view.physicalSize = const Size(1200, 2600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              provedorParametrosSulco.overrideWith((ref) => controller),
            ],
            child: MaterialApp.router(routerConfig: router),
          ),
        );
        await tester.pumpAndSettle();

        for (var etapa = 0; etapa < 6; etapa++) {
          await confirmar(tester);
          expect(find.text('Confirmada'), findsOneWidget);
          final proximo = find.text('Próximo');
          await tester.ensureVisible(proximo.first);
          await tester.pumpAndSettle();
          await tester.tap(proximo.first);
          await tester.pumpAndSettle();
        }

        expect(find.text('Revisão antes de calcular'), findsOneWidget);
        expect(find.text('Etapas pendentes de confirmação'), findsNothing);
        final calcular = find.text('Calcular projeto');
        expect(calcular, findsWidgets);

        await tester.ensureVisible(calcular.first);
        await tester.pumpAndSettle();
        await tester.tap(calcular.first);
        await tester.pumpAndSettle();

        expect(controller.state.resultado, isNotNull, reason: '$tipo');
        expect(controller.state.erro, isNull, reason: '$tipo');
        expect(find.text('Resultados'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
