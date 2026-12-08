// Regressão dourada de irrigação por faixas com cenários de referência
// baseados em docs/documentação_sistema/formulas/formulas_faixas.md e na
// suíte numérica de HidraulicaFaixa.
import 'package:flutter_test/flutter_test.dart';
import 'package:irrigasim/features/irrigacao_faixas/models/faixa_numerico.dart';
import 'package:irrigasim/features/irrigacao_faixas/models/faixa_projeto.dart';
import 'package:irrigasim/features/irrigacao_faixas/models/faixa_resultado.dart';
import 'package:irrigasim/features/irrigacao_faixas/services/faixa_hidraulica.dart';

ProjetoFaixa _cenarioReferencia({
  required double k,
  required double a,
  required double vibMMin,
  int? nSegmentos,
}) => ProjetoFaixa(
  comprimentoM: 400,
  larguraM: 10,
  desnivelLongitudinalM: 0.4,
  baseLongitudinalM: 400,
  desnivelTransversalM: 0,
  baseTransversalM: 10,
  rugosidadeN: 0.04,
  vazaoUnitariaLsM: 10 / 3,
  irnMm: 56,
  k: k,
  a: a,
  vibMMin: vibMMin,
  numerico: ConfiguracaoNumericaFaixa(
    nSegmentos: nSegmentos ?? ProjetoFaixa.nSegmentosPadrao,
  ),
);

void main() {
  const solver = HidraulicaFaixa();

  group('equações auxiliares de referência (formulas_faixas.md)', () {
    test('lei de infiltração acumulada, vazão mínima e Hart literal', () {
      expect(HidraulicaFaixa.infiltracao(0, 0.0035, 0.47, 0.00011), 0);
      expect(
        HidraulicaFaixa.infiltracao(60, 0.0035, 0.47, 0.00011),
        greaterThan(0),
      );
      expect(
        HidraulicaFaixa.vazaoMinimaM3MinM(400, 0.001, 0.04) / 0.06,
        closeTo(1.8815552078, 1e-5),
      );
      expect(HidraulicaFaixa.hartLiteral(0.001), closeTo(1.883197895, 1e-5));
      expect(
        HidraulicaFaixa.hartLiteral(0.001, coberturaTotal: true),
        closeTo(3.76639579, 1e-5),
      );
    });

    test('vazão máxima não erosiva F02 valida parâmetros e domínio de rho2', () {
      final qmax = HidraulicaFaixa.vazaoMaximaM3MinM(
        vmax: 12,
        rho1: 1,
        rho2: 3.33,
        n: 0.04,
        s0: 0.001,
      );
      expect(qmax.isFinite, isTrue);
      expect(qmax, greaterThan(0));

      expect(
        () => HidraulicaFaixa.vazaoMaximaM3MinM(
          vmax: 12,
          rho1: 1,
          rho2: 2,
          n: 0.04,
          s0: 0.001,
        ),
        throwsFormatException,
      );
    });
  });

  group('cenários dourados de dimensionamento (1ª e 3ª irrigações)', () {
    test('primeira irrigação mantém eficiência, tempos e balanço hídrico', () {
      final res = solver.dimensionar(
        _cenarioReferencia(k: 0.0035, a: 0.47, vibMMin: 0.00011),
      );

      expect(res.taFinalMin, closeTo(122.19072, 0.05));
      expect(res.taMetadeMin, lessThan(res.taFinalMin));
      expect(res.tiMin, greaterThanOrEqualTo(res.taFinalMin));
      expect(res.ea, closeTo(63.23364, 0.15));
      expect(res.ea + res.pp + res.pe, closeTo(100, 1e-5));
      expect(
        res.volumeEntradaTotalM3,
        closeTo(
          res.volumeUtilTotalM3 +
              res.volumePercoladoTotalM3 +
              res.volumeEscoadoTotalM3,
          1e-4,
        ),
      );
    });

    test('terceira irrigação mantém eficiência, tempos e balanço hídrico', () {
      final res = solver.dimensionar(
        _cenarioReferencia(k: 0.0034, a: 0.45, vibMMin: 0.00010),
      );

      expect(res.taFinalMin, closeTo(112.15363, 0.05));
      expect(res.taMetadeMin, lessThan(res.taFinalMin));
      expect(res.tiMin, greaterThanOrEqualTo(res.taFinalMin));
      expect(res.ea, closeTo(58.23181, 0.15));
      expect(res.ea + res.pp + res.pe, closeTo(100, 1e-5));
      expect(
        res.volumeEntradaTotalM3,
        closeTo(
          res.volumeUtilTotalM3 +
              res.volumePercoladoTotalM3 +
              res.volumeEscoadoTotalM3,
          1e-4,
        ),
      );
    });

    test('refinamento da malha (nSegmentos) converge para o mesmo balanço', () {
      final grosso = solver.dimensionar(
        _cenarioReferencia(
          k: 0.0035,
          a: 0.47,
          vibMMin: 0.00011,
          nSegmentos: 100,
        ),
      );
      final fino = solver.dimensionar(
        _cenarioReferencia(
          k: 0.0035,
          a: 0.47,
          vibMMin: 0.00011,
          nSegmentos: 400,
        ),
      );

      expect(grosso.ea, closeTo(fino.ea, 0.25));
      expect(grosso.taFinalMin, closeTo(fino.taFinalMin, 0.2));
      expect(fino.perfil.length, 401);
      expect(fino.status, isNot(StatusValidacao.foraDoDominio));
    });
  });
}
