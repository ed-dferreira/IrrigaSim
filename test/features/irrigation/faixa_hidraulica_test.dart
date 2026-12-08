import 'package:flutter_test/flutter_test.dart';
import 'package:irrigasim/features/irrigacao_faixas/models/faixa_numerico.dart';
import 'package:irrigasim/features/irrigacao_faixas/models/faixa_projeto.dart';
import 'package:irrigasim/features/irrigacao_faixas/models/faixa_resultado.dart';
import 'package:irrigasim/features/irrigacao_faixas/services/faixa_hidraulica.dart';

void main() {
  const solver = HidraulicaFaixa();
  test('oportunidade e vazão mínima do exemplo reconstruído', () {
    expect(
      solver.oportunidade(.056, .0035, .47, .00011),
      closeTo(161.71965439, .001),
    );
    expect(
      solver.oportunidade(.056, .0034, .45, .00010),
      closeTo(195.13612259, .001),
    );
    expect(
      HidraulicaFaixa.vazaoMinimaM3MinM(400, .001, .04) / .06,
      closeTo(1.8815552078, .00001),
    );
    expect(HidraulicaFaixa.hartLiteral(.001), closeTo(1.883197895, .00001));
    expect(
      HidraulicaFaixa.hartLiteral(.001, coberturaTotal: true),
      closeTo(3.76639579, .00001),
    );
  });

  test('primeira e terceira irrigação mantêm balanço e domínios separados', () {
    const base = ProjetoFaixa(
      comprimentoM: 400,
      larguraM: 10,
      desnivelLongitudinalM: .4,
      baseLongitudinalM: 400,
      desnivelTransversalM: 0,
      baseTransversalM: 10,
      rugosidadeN: .04,
      vazaoUnitariaLsM: 10 / 3,
      irnMm: 56,
      k: .0035,
      a: .47,
      vibMMin: .00011,
    );
    final first = solver.dimensionar(base);
    final third = solver.dimensionar(
      base.copyWith(k: .0034, a: .45, vibMMin: .00010),
    );
    expect(first.taFinalMin, closeTo(122.19072, .05));
    expect(third.taFinalMin, closeTo(112.15363, .05));
    expect(first.ea, closeTo(63.23364, .15));
    expect(third.ea, closeTo(58.23181, .15));
    for (final r in [first, third]) {
      expect(r.taMetadeMin, lessThan(r.taFinalMin));
      expect(r.tiMin, greaterThanOrEqualTo(r.taFinalMin));
      expect(r.ea + r.pp + r.pe, closeTo(100, .00001));
      expect(
        r.volumeEntradaTotalM3,
        closeTo(
          r.volumeUtilTotalM3 +
              r.volumePercoladoTotalM3 +
              r.volumeEscoadoTotalM3,
          .00001,
        ),
      );
      expect(r.residualAvancoM3M, lessThan(.00001));
      expect(r.convergencia.oportunidadeMin, isNotEmpty);
      expect(r.convergencia.expoenteAvanco, isNotEmpty);
      expect(r.convergencia.recessaoFinalMin, isNotEmpty);
      final restored = ResultadoFaixa.fromMap(r.toMap());
      expect(
        restored.convergencia.expoenteAvanco,
        r.convergencia.expoenteAvanco,
      );
    }
  });

  test(
    'F02: qmax alternativa transcrita, comparação com q0 e ausência parcial',
    () {
      // F02: qmax = (Vmax^ρ2·n²/(3600·S0·ρ1))^(1/(ρ2−2)).
      // vmax=10, ρ1=2, ρ2=3, n=.04, S0=.001 → (10³·.0016/(3600·.001·2))^1 = 1.6/7.2.
      const base = ProjetoFaixa(
        comprimentoM: 400,
        larguraM: 10,
        desnivelLongitudinalM: .4,
        baseLongitudinalM: 400,
        desnivelTransversalM: 0,
        baseTransversalM: 10,
        rugosidadeN: .04,
        vazaoUnitariaLsM: 10 / 3,
        irnMm: 56,
        k: .0035,
        a: .47,
        vibMMin: .00011,
      );
      final comF02 = solver.dimensionar(
        base.copyWith(rho1F02: 2, rho2F02: 3, vmaxF02: 10),
      );
      expect(comF02.qmaxF02M3MinM, closeTo(1.6 / 7.2, .00001));
      expect(
        comF02.avisos.map((notice) => notice.mensagem),
        isNot(contains(contains('F02'))),
      );
      // q0 acima da qmax F02 gera aviso orientativo.
      final q0Acima = solver.dimensionar(
        base.copyWith(rho1F02: 400, rho2F02: 3, vmaxF02: 10),
      );
      expect(
        q0Acima.avisos.where(
          (notice) => notice.mensagem.contains('máxima não erosiva F02'),
        ),
        isNotEmpty,
      );
      // Entradas parciais não computam F02.
      final semF02 = solver.dimensionar(base);
      expect(semF02.qmaxF02M3MinM, isNull);
      final parcial = solver.dimensionar(base.copyWith(rho1F02: 2, rho2F02: 3));
      expect(parcial.qmaxF02M3MinM, isNull);
      expect(parcial.avisos, semF02.avisos);
      // ρ2 = 2 fora do domínio (divide a forma transcrita por zero).
      expect(
        () => HidraulicaFaixa.vazaoMaximaM3MinM(
          vmax: 10,
          rho1: 2,
          rho2: 2,
          n: .04,
          s0: .001,
        ),
        throwsFormatException,
      );
    },
  );

  test('faixa em nível, fechada e dados inválidos não executam', () {
    expect(
      () => solver.dimensionar(
        ProjetoFaixa.ilustrativo.copyWith(desnivelLongitudinalM: 0),
      ),
      throwsFormatException,
    );
    expect(
      () => solver.dimensionar(
        ProjetoFaixa.ilustrativo.copyWith(
          jusante: CondicaoJusanteFaixa.fechada,
        ),
      ),
      throwsFormatException,
    );
    expect(
      () =>
          solver.dimensionar(ProjetoFaixa.ilustrativo.copyWith(a: double.nan)),
      throwsFormatException,
    );
  });

  test('exemplo ilustrativo inicial oferece candidato executável', () {
    final result = solver.dimensionar(ProjetoFaixa.ilustrativo);
    expect(result.ea, isPositive);
    // Sem altura do dique e sem hn a verificação geométrica fica pendente.
    expect(result.status, StatusValidacao.entradaInvalida);
    expect(
      result.avisos.map((notice) => notice.status),
      contains(StatusValidacao.entradaInvalida),
    );
    final approved = solver.dimensionar(
      ProjetoFaixa.ilustrativo.copyWith(
        alturaDiqueM: .1,
        laminaSuperficialM: .1,
      ),
    );
    expect(approved.status, StatusValidacao.avisoOrientativo);
    expect(
      approved.avisos.every(
        (notice) => notice.status == StatusValidacao.avisoOrientativo,
      ),
      isTrue,
    );
  });

  test(
    'falhas de domínio e convergência carregam código canônico e página',
    () {
      Object? capturar(void Function() acao) {
        try {
          acao();
          return null;
        } on FormatException catch (e) {
          return e;
        }
      }

      final nivel = capturar(
        () => solver.dimensionar(
          ProjetoFaixa.ilustrativo.copyWith(desnivelLongitudinalM: 0),
        ),
      );
      expect(nivel, isA<ExcecaoModeloFaixa>());
      expect(
        (nivel! as ExcecaoModeloFaixa).status,
        StatusValidacao.foraDoDominio,
      );
      expect((nivel as ExcecaoModeloFaixa).codigo, 'fora_do_dominio');

      final fechada = capturar(
        () => solver.dimensionar(
          ProjetoFaixa.ilustrativo.copyWith(
            jusante: CondicaoJusanteFaixa.fechada,
          ),
        ),
      );
      expect(
        (fechada! as ExcecaoModeloFaixa).status,
        StatusValidacao.foraDoDominio,
      );

      final reuso = capturar(
        () => solver.dimensionar(
          ProjetoFaixa.ilustrativo.copyWith(manejo: ManejoFaixa.reuso),
        ),
      );
      expect(
        (reuso! as ExcecaoModeloFaixa).status,
        StatusValidacao.modeloNaoImplementado,
      );
      final vazaoReduzida = capturar(
        () => solver.dimensionar(
          ProjetoFaixa.ilustrativo.copyWith(manejo: ManejoFaixa.vazaoReduzida),
        ),
      );
      expect(
        (vazaoReduzida! as ExcecaoModeloFaixa).status,
        StatusValidacao.modeloNaoImplementado,
      );

      final naoFinito = capturar(
        () => solver.dimensionar(
          ProjetoFaixa.ilustrativo.copyWith(a: double.nan),
        ),
      );
      expect(
        (naoFinito! as ExcecaoModeloFaixa).status,
        StatusValidacao.entradaInvalida,
      );

      // Versão de expoentes fora da implementada: modelo não implementado.
      final expoentes = capturar(
        () => solver.dimensionar(
          ProjetoFaixa.ilustrativo.copyWith(
            numerico: const ConfiguracaoNumericaFaixa(
              versaoExpoentesRecessao: 'p63',
            ),
          ),
        ),
      );
      expect(
        (expoentes! as ExcecaoModeloFaixa).status,
        StatusValidacao.modeloNaoImplementado,
      );
      // Método de integração desconhecido: entrada inválida.
      final metodo = capturar(
        () => solver.dimensionar(
          ProjetoFaixa.ilustrativo.copyWith(
            numerico: const ConfiguracaoNumericaFaixa(metodoIntegracao: 'rk4'),
          ),
        ),
      );
      expect(
        (metodo! as ExcecaoModeloFaixa).status,
        StatusValidacao.entradaInvalida,
      );
      expect(ProjetoFaixa.ilustrativo.impedimento, isNull);
      expect(
        ProjetoFaixa.ilustrativo
            .copyWith(jusante: CondicaoJusanteFaixa.fechada)
            .impedimento!
            .codigo,
        'fora_do_dominio',
      );
    },
  );

  test(
    'método de integração declarado troca a quadratura sem quebrar balanço',
    () {
      final base = ProjetoFaixa.ilustrativo.copyWith(
        alturaDiqueM: .1,
        laminaSuperficialM: .1,
      );
      final cruzamento = solver.dimensionar(base);
      final simples = solver.dimensionar(
        base.copyWith(
          numerico: const ConfiguracaoNumericaFaixa(
            metodoIntegracao: 'trapezios',
          ),
        ),
      );
      expect(simples.numerico.metodoIntegracao, 'trapezios');
      expect(simples.perfil.length, cruzamento.perfil.length);
      expect(simples.ea + simples.pp + simples.pe, closeTo(100, 1e-6));
      expect(
        simples.volumeUtilM3M + simples.volumeDeficitM3M,
        closeTo(0.056 * 400, 1e-7),
      );
    },
  );

  test('comprimento adequado usa a fração correta do cruzamento da IRN', () {
    // Ascendente: 0,03→0,07; IRN 0,05 → 50% do trecho de 20 m.
    final subindo = HidraulicaFaixa.integrarPerfil(const [
      PontoPerfilFaixa(0, 0, 0, 0, .03),
      PontoPerfilFaixa(20, 0, 0, 0, .07),
    ], .05);
    expect(subindo.comprimentoAdequadoM, closeTo(10, 1e-12));

    // Descendente: 0,07→0,03 → também 50% dos 20 m.
    final descendo = HidraulicaFaixa.integrarPerfil(const [
      PontoPerfilFaixa(0, 0, 0, 0, .07),
      PontoPerfilFaixa(20, 0, 0, 0, .03),
    ], .05);
    expect(descendo.comprimentoAdequadoM, closeTo(10, 1e-12));

    // Mistura: 12,5 + 15 + 16,667 + 14,286 m nos quatro cruzamentos.
    final perfil = const [
      PontoPerfilFaixa(0, 0, 0, 0, .02),
      PontoPerfilFaixa(25, 0, 0, 0, .08),
      PontoPerfilFaixa(50, 0, 0, 0, .03),
      PontoPerfilFaixa(75, 0, 0, 0, .09),
      PontoPerfilFaixa(100, 0, 0, 0, .02),
    ];
    final volumes = HidraulicaFaixa.integrarPerfil(perfil, .05);
    expect(
      volumes.comprimentoAdequadoM,
      closeTo(12.5 + 15 + 100 / 6 + 100 / 7, 1e-9),
    );
    expect(volumes.comprimentoAdequadoM, lessThan(100));
  });

  test('integra volumes Va/Vd em todas as regiões e cruzamentos da IRN', () {
    const profile = [
      PontoPerfilFaixa(0, 0, 0, 0, .02),
      PontoPerfilFaixa(25, 0, 0, 0, .08),
      PontoPerfilFaixa(50, 0, 0, 0, .03),
      PontoPerfilFaixa(75, 0, 0, 0, .09),
      PontoPerfilFaixa(100, 0, 0, 0, .02),
    ];
    final volumes = HidraulicaFaixa.integrarPerfil(profile, .05);
    final totalInfiltrado = 12.5 * (.02 + 2 * .08 + 2 * .03 + 2 * .09 + .02);
    expect(
      volumes.infiltradoAdequadoM3M + volumes.infiltradoDeficitarioM3M,
      closeTo(totalInfiltrado, 1e-12),
    );
    expect(
      volumes.utilM3M + volumes.percoladoM3M,
      closeTo(totalInfiltrado, 1e-12),
    );
    expect(volumes.utilM3M + volumes.deficitM3M, closeTo(.05 * 100, 1e-12));
    expect(volumes.comprimentoAdequadoM, greaterThan(0));
    expect(volumes.comprimentoAdequadoM, lessThan(100));
  });
}
