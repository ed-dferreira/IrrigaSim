// Regressão dourada da irrigação por inundação com base nos valores de
// referência documentados em docs/Pacote_Inundacao/Resumo_irrigacao_por_inundacao.md
// e docs/documentação_sistema/formulas/formulas_inundacao.md (Aula 8 — UNIPAMPA).
import 'package:flutter_test/flutter_test.dart';
import 'package:irrigasim/features/irrigacao_inundacao/services/nucleo_referencia_inundacao.dart';
import 'package:irrigasim/features/irrigacao_inundacao/services/tabelas_referencia_inundacao.dart';
import 'package:irrigasim/features/irrigacao_inundacao/services/volumes_arroz.dart';

void main() {
  const tol = 1e-5;

  group('regras geométricas e relações empíricas (pp. 16, 17 e 20)', () {
    test('regra dos 2/3 da lâmina média (p. 20)', () {
      expect(desnivelAdmissivel(0.15), closeTo(0.10, 1e-12));
      expect(comprimentoMaximoPorDesnivel(0.15, 0.0025), closeTo(40, 1e-12));
      expect(comprimentoMaximoPorDesnivel(0.15, 0.0005), closeTo(200, 1e-12));
      expect(laminaMediaPlanalto(0.12, 0.18), closeTo(0.15, 1e-12));
    });

    test('relação empírica de Henderson preserva o fator 100 (p. 17)', () {
      expect(areaHenderson(36, 12), closeTo(300, 1e-12));
      expect(ReferenciaHenderson.area(36, 12), closeTo(300, 1e-12));
    });

    test('guia de área por vazão (p. 16)', () {
      expect(areaGuiaSolo('arenoso', 100), closeTo(0.1, 1e-12));
      expect(areaGuiaSolo('franco-arenoso', 100), closeTo(0.2, 1e-12));
      expect(areaGuiaSolo('franco-argiloso', 100), closeTo(0.3, 1e-12));
      expect(areaGuiaSolo('argiloso', 100), closeTo(0.4, 1e-12));
    });
  });

  group('inundação intermitente — exemplo Aula 8 (p. 63)', () {
    const p63 = TabelasReferencia.intermitenteAula8;

    test('primeira irrigação com Q0 = Q0max', () {
      final solo = Infiltracao(p63.k, p63.a, p63.vibMMin);
      final res = dimensionar(
        solo,
        l: p63.comprimentoM,
        n: p63.manningN,
        irn: p63.irnMm / 1000,
        vmax: p63.vmaxMMin,
      );

      expect(res.q0M3MinM, closeTo(0.872889, tol));
      expect(res.y0M, closeTo(0.109111, tol));
      expect(res.taMin, closeTo(22.029325, tol));
      expect(res.tiMin, closeTo(22.029325, tol));
      expect(res.eficienciaPercent, closeTo(58.244903, tol));
      expect(res.residualBalancoM3M, lessThan(1e-6));
      expect(res.s0, closeTo(res.y0M / p63.comprimentoM, 1e-12));
    });

    test('terceira irrigação com Q0 = Q0max', () {
      final solo = Infiltracao(
        p63.kTerceira,
        p63.aTerceira,
        p63.vibTerceiraMMin,
      );
      final res = dimensionar(
        solo,
        l: p63.comprimentoM,
        n: p63.manningN,
        irn: p63.irnMm / 1000,
        vmax: p63.vmaxMMin,
      );

      expect(res.q0M3MinM, closeTo(0.872889, tol));
      expect(res.y0M, closeTo(0.109111, tol));
      expect(res.taMin, closeTo(21.795724, tol));
      expect(res.tiMin, closeTo(21.795724, tol));
      expect(res.eficienciaPercent, closeTo(58.869158, tol));
      expect(res.residualBalancoM3M, lessThan(1e-6));
    });

    test('bisseção e Newton-Raphson convergem para o mesmo tempo de avanço', () {
      final solo = Infiltracao(p63.k, p63.a, p63.vibMMin);
      final q0 = vazaoNaoErosivaMaxima(
        p63.vmaxMMin,
        p63.manningN,
        p63.comprimentoM,
      );
      final res = dimensionar(
        solo,
        l: p63.comprimentoM,
        n: p63.manningN,
        irn: p63.irnMm / 1000,
        vmax: p63.vmaxMMin,
      );
      final tNewton = tempoAvancoNewtonRaphson(
        p63.comprimentoM,
        q0,
        p63.manningN,
        solo,
        res.r,
      );
      expect(tNewton, closeTo(res.taMin, 1e-6));
    });

    test('rejeita Q0 erosiva por padrão e permite quando exigirVazaoNaoErosiva=false', () {
      final solo = Infiltracao(p63.k, p63.a, p63.vibMMin);
      final qmax = vazaoNaoErosivaMaxima(
        p63.vmaxMMin,
        p63.manningN,
        p63.comprimentoM,
      );
      expect(
        () => dimensionar(
          solo,
          l: p63.comprimentoM,
          n: p63.manningN,
          irn: p63.irnMm / 1000,
          vmax: p63.vmaxMMin,
          vazao: qmax * 1.2,
        ),
        throwsArgumentError,
      );

      final res = dimensionar(
        solo,
        l: p63.comprimentoM,
        n: p63.manningN,
        irn: p63.irnMm / 1000,
        vmax: p63.vmaxMMin,
        vazao: qmax * 1.2,
        exigirVazaoNaoErosiva: false,
      );
      expect(res.q0M3MinM, closeTo(qmax * 1.2, 1e-12));
      expect(res.taMin.isFinite, isTrue);
    });

    test('planejamento em parcelas calcula área, tabuleiros e vazão total (pp. 61–62)', () {
      final p = parcelas(
        areaTotalM2: p63.comprimentoM * p63.larguraAreaM,
        comprimentoM: p63.comprimentoM,
        tabuleirosPorParcela: 2,
        q0M3MinM: 0.872889,
        tiMin: 22.029325,
        mudancaMin: 10,
        jornadaMinDia: 480,
        periodoDias: p63.intervaloDias,
      );
      expect(p.tppMin, closeTo(32.029325, 1e-6));
      expect(p.npdInteiro, 14);
      expect(p.ntt, 2 * 14 * p63.intervaloDias);
      expect(p.appM2, closeTo(80000 / (14 * p63.intervaloDias), 1e-6));
      expect(p.qTotalLS, closeTo(p.qTotalM3Min * 1000 / 60, 1e-9));
    });
  });

  group('inundação contínua — exemplo Aula 8 (p. 73)', () {
    const p73 = TabelasReferencia.continuaAula8;

    test('calcula TR, Qe e Qm com fator 0,116', () {
      final tr = turnoRega(p73.dtaMmCm, p73.f, p73.zCm, p73.etMmDia);
      expect(tr, closeTo(6.944444, tol));

      final res = continua(
        porosidade: p73.porosidade,
        zMm: p73.profundidadeCamadaMm,
        laminaMm: p73.laminaMm,
        etMmDia: p73.etMmDia,
        kMmDia: p73.k0MmDia,
        areaHa: p73.areaHa,
        turnoDias: tr,
      );
      expect(res.qeLS, closeTo(166.576, 1e-3));
      expect(res.qmLS, closeTo(32.944, 1e-3));
    });
  });

  group('volumes do arroz — exercício Aula 8 (p. 84)', () {
    const servico = ServicoVolumesArroz();

    test('solução parcial sem entradas opcionais mantém campos nulos', () {
      final res = servico.solucaoPagina84();
      expect(res.pt, closeTo(1 - 1.25 / 2.65, 1e-9));
      expect(res.us, closeTo((1 - 1.25 / 2.65) / 1.25, 1e-9));
      expect(res.v2M3Ha, closeTo(700, 1e-9));
      expect(res.v3M3Ha, closeTo(8000, 1e-9));
      expect(res.v4M3Ha, closeTo(0.0006 * (0.07 + 0.60) / 0.60 * 100 * 10000, 1e-6));
      expect(res.v1M3Ha, isNull);
      expect(res.v5M3Ha, isNull);
      expect(res.vtM3Ha, isNull);
      expect(res.q1M3S, isNull);
      expect(res.q2M3S, isNull);
      expect(res.dadosAusentes, isNotEmpty);
    });

    test('solução completa com Ua, massa do saco, área, Td e Tr fecha VT, Q1 e Q2', () {
      final res = servico.solucaoPagina84(
        uaGravimetrica: 0.12,
        massaSacoKg: 50,
        areaHa: 10,
        tdDias: 5,
        trDias: 95,
      );
      expect(res.dadosAusentes, isEmpty);
      expect(res.v1M3Ha, isNotNull);
      expect(res.v5M3Ha, isNotNull);
      expect(
        res.vtM3Ha,
        closeTo(
          res.v1M3Ha! + res.v2M3Ha + res.v3M3Ha + res.v4M3Ha + res.v5M3Ha!,
          1e-6,
        ),
      );
      expect(res.q1M3S, greaterThan(0));
      expect(res.q2M3S, greaterThan(0));
    });
  });
}
