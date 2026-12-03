// Testes exaustivos das fórmulas da irrigação por inundação.
//
// Cada grupo amarra uma fórmula de docs/documentação_sistema/formulas/
// formulas_inundacao.md à implementação, ao simulador e ao que a tela
// apresenta. Os valores de referência vêm da Aula 8 (UNIPAMPA) e do núcleo
// docs/Pacote_Inundacao, quando disponível; onde o pacote histórico foi
// removido do repositório, a própria fórmula documentada é a referência.
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:irrigasim/features/irrigacao_inundacao/models/anexos_inundacao.dart';
import 'package:irrigasim/features/irrigacao_inundacao/models/projeto_inundacao.dart';
import 'package:irrigasim/features/irrigacao_inundacao/services/nucleo_referencia_inundacao.dart';
import 'package:irrigasim/features/irrigacao_inundacao/services/planejamento_inundacao.dart';
import 'package:irrigasim/features/irrigacao_inundacao/services/simulador_inundacao.dart';
import 'package:irrigasim/features/irrigacao_inundacao/services/tabelas_referencia_inundacao.dart';
import 'package:irrigasim/features/irrigacao_inundacao/services/volumes_arroz.dart';
import 'package:irrigasim/features/irrigacao_inundacao/viewmodels/basin_project_controller.dart';
import 'package:irrigasim/features/irrigacao_inundacao/viewmodels/basin_simulation_coordinator.dart';
import 'package:irrigasim/features/irrigacao_inundacao/views/basin_project/basin_project_fields.dart';
import 'package:irrigasim/features/irrigacao_inundacao/views/basin_reference_panel.dart';
import 'package:irrigasim/features/irrigacao_inundacao/views/basin_results/basin_results_kpis.dart';
import 'package:irrigasim/shared/irrigacao/models/irrigation_parameters.dart';
import 'package:irrigasim/shared/irrigacao/models/validacao_superficie.dart';
import 'package:irrigasim/shared/clima/models/clima_demanda.dart';
import 'package:material_ui/material_ui.dart';

const _tol = 1e-9;
final _soloPrimeira = Infiltracao(0.0035, 0.47, 0.00011);
final _soloTerceira = Infiltracao(0.0034, 0.45, 0.00010);

void _perto(String motivo, double atual, double esperado, [double tol = _tol]) {
  expect(atual.isFinite, isTrue, reason: '$motivo não é finito');
  expect(atual, closeTo(esperado, tol), reason: motivo);
}

void main() {
  group('fórmulas documentadas · pp. 16, 17, 20, 34 e 35', () {
    test('Henderson (p. 17): A = 100 · Q / VIB, fator 100 preservado', () {
      _perto(
        'Q 1440 m³/h e VIB 6,6 mm/h',
        areaHenderson(1440, 6.6),
        100 * 1440 / 6.6,
      );
      _perto('Q 1 e VIB 1', areaHenderson(1, 1), 100);
      expect(ReferenciaHenderson.formula, 'A = 100 · Q / VIB');
      expect(ReferenciaHenderson.area(1, 1), 100);
    });

    test('guia de área por vazão (p. 16) é linear na vazão', () {
      for (final linha in TabelasReferencia.guiaSolo) {
        _perto(linha.rotulo, linha.areaParaVazao(10), linha.areaHaBase);
        _perto(
          '${linha.rotulo} em 20 L/s',
          linha.areaParaVazao(20),
          linha.areaHaBase * 2,
        );
      }
      _perto(
        'área sugerida franco-arenoso',
        const TabelasReferencia().areaSugerida('franco-arenoso', 20)!,
        0.04,
      );
      expect(const TabelasReferencia().areaSugerida('vulcânico', 20), isNull);
    });

    test('regra 2/3 e comprimento máximo (p. 20)', () {
      _perto('Δz admissível para 15 cm', desnivelAdmissivel(0.15), 0.10);
      _perto('Lm = (Li + Lf)/2', laminaMediaPlanalto(0.10, 0.20), 0.15);
      _perto('0,25% → 40 m', comprimentoMaximoPorDesnivel(0.15, 0.0025), 40);
      _perto('0,05% → 200 m', comprimentoMaximoPorDesnivel(0.15, 0.0005), 200);
    });

    test('declividade líquida (p. 45): S0 = y0/X', () {
      _perto('y0 0,1 m e X 100 m', declividadeLiquida(0.1, 100), 0.001);
      _perto('S0 = y0/L no dimensionamento', 0.05 / 200, 0.00025);
    });

    test('σz (eq. 7) fecha com a expressão documentada', () {
      const a = 0.47;
      for (final r in [0.5, 0.7, 0.782063632, 1.2]) {
        final esperado = (a + r * (1 - a) + 1) / ((1 + a) * (1 + r));
        _perto('σz(a=$a, r=$r)', sigmaZ(a, r), esperado, 1e-15);
      }
    });

    test('tabela de Booher (p. 38) mantém os valores do slide', () {
      expect(TabelasReferencia.diametrosCm, hasLength(7));
      expect(TabelasReferencia.cargasCm, hasLength(7));
      expect(TabelasReferencia.valoresLs, hasLength(7));
      expect(TabelasReferencia.valoresLs.every((l) => l.length == 7), isTrue);

      const tabela = TabelasReferencia();
      _perto('Ø 10 × 5 cm', tabela.booher(10, 5)!.impressoLs, 4.7);
      _perto('Ø 12,5 × 10 cm', tabela.booher(12.5, 10)!.impressoLs, 10.3);
      _perto('Ø 25 × 15 cm', tabela.booher(25, 15)!.impressoLs, 50.5);
      _perto('Ø 35 × 15 cm', tabela.booher(35, 15)!.impressoLs, 99.1);
      _perto('Ø 30 × 7,5 cm', tabela.booher(30, 7.5)!.impressoLs, 31.5);
      _perto('Ø 30 × 10 cm', tabela.booher(30, 10)!.impressoLs, 39.4);
      expect(tabela.booher(30, 7.5)!.status, StatusValidacao.dadoFonteSuspeito);
      expect(tabela.sugestao(30, 7.5), isNull);
      expect(tabela.sugestao(30, 10), isNull);
      expect(tabela.sugestao(15, 10), isNotNull);
      expect(tabela.booher(16, 10), isNull);
    });

    test('selecionarMelhorVazao devolve o candidato de maior Ea viável', () {
      final melhor = selecionarMelhorVazao(
        _soloPrimeira,
        [0.3, 0.45, 0.6],
        l: 200,
        n: 0.04,
        irn: 0.056,
        vmax: 8,
        alturaDiqueM: 0.7,
        margemLivreM: 0.1,
      );
      final esperado = dimensionar(
        _soloPrimeira,
        l: 200,
        n: 0.04,
        irn: 0.056,
        vazao: 0.3,
      );
      _perto('Q0 escolhido', melhor.q0M3MinM, 0.3);
      _perto(
        'Ea escolhida',
        melhor.eficienciaPercent,
        esperado.eficienciaPercent,
      );
    });
  });

  group('fórmulas documentadas · dimensionamento intermitente', () {
    test('vazão máxima não erosiva (eq. 5)', () {
      _perto(
        'Q0max(8; 0,04; 200)',
        vazaoNaoErosivaMaxima(8, 0.04, 200),
        0.8728887470978953,
        1e-12,
      );
      final esperado = math
          .pow(math.pow(8, 13 / 3) * 0.04 * 0.04 * 200 / 3600, 3 / 7)
          .toDouble();
      _perto(
        'forma literal da eq. 5',
        vazaoNaoErosivaMaxima(8, 0.04, 200),
        esperado,
      );
    });

    test(
      'profundidade/área molhada (eqs. 2 e 12) usa o expoente exato 3/13',
      () {
        final esperado = math
            .pow(0.5 * 0.5 * 0.04 * 0.04 * 200 / 3600, 3 / 13)
            .toDouble();
        _perto(
          'y0 = A0 (por unidade de largura)',
          profundidadeEntrada(0.5, 0.04, 200),
          esperado,
        );
        final aproximado023 = math
            .pow(0.5 * 0.5 * 0.04 * 0.04 * 200 / 3600, 0.23)
            .toDouble();
        expect(
          (profundidadeEntrada(0.5, 0.04, 200) - aproximado023).abs(),
          greaterThan(1e-9),
          reason: '0,23 é arredondamento; 3/13 é o expoente adotado',
        );
      },
    );

    test('infiltração acumulada e I0 (eq. 3)', () {
      _perto(
        'I(t) = k t^a + VIB t',
        _soloPrimeira.acumulada(20),
        (0.0035 * math.pow(20, 0.47) + 0.00011 * 20).toDouble(),
      );
      final i0 = infiltracaoInicio(_soloPrimeira, 20, 30, 0.1, 0.5, 200);
      _perto(
        'I0 = k ta^a + VIB ta + 0,80 y0 + Q0(ti−ta)/L',
        i0,
        _soloPrimeira.acumulada(20) + 0.08 + 0.5 * 10 / 200,
      );
    });

    test('dimensionamento dourado da Aula 8 e Ea da eq. 14', () {
      final d = dimensionar(
        _soloPrimeira,
        l: 200,
        n: 0.04,
        irn: 0.056,
        vmax: 8,
      );
      _perto('Q0max', d.q0M3MinM, 0.8728887470978953, 1e-12);
      _perto('r', d.r, 0.782063632, 1e-6);
      _perto('ta', d.taMin, 22.029325408391216, 1e-6);
      _perto('ti = max[ta, (IRN−0,8y0)L/Q0+ta]', d.tiMin, d.taMin);
      _perto(
        'Ea = 100 IRN L/(Q0 ti)',
        d.eficienciaPercent,
        0.056 * 200 / (d.q0M3MinM * d.tiMin) * 100,
      );
      _perto('Ea dourada', d.eficienciaPercent, 58.24490344811151, 1e-6);
      _perto('S0 = y0/L', d.s0, d.y0M / 200);
      expect(d.residualBalancoM3M, lessThan(1e-7));
    });

    test('terceira irrigação e partida alternativa de r', () {
      final t = dimensionar(
        _soloTerceira,
        l: 200,
        n: 0.04,
        irn: 0.056,
        vmax: 8,
      );
      _perto('Ea terceira', t.eficienciaPercent, 58.869157882385934, 1e-6);
      final partida = dimensionar(
        _soloPrimeira,
        l: 200,
        n: 0.04,
        irn: 0.056,
        vmax: 8,
        rInicial: 0.3,
      );
      _perto('r independe da partida', partida.r, 0.782063632, 1e-6);
    });

    test('Newton-Raphson coincide com a bisseção', () {
      final d = dimensionar(
        _soloPrimeira,
        l: 200,
        n: 0.04,
        irn: 0.056,
        vmax: 8,
      );
      for (final x in [50.0, 100.0, 200.0]) {
        final bissecao = tempoAvancoNaDistancia(
          x,
          d.q0M3MinM,
          0.04,
          _soloPrimeira,
          d.r,
        );
        final newton = tempoAvancoNewtonRaphson(
          x,
          d.q0M3MinM,
          0.04,
          _soloPrimeira,
          d.r,
        );
        _perto('Newton em x=$x', newton, bissecao, 1e-5);
      }
    });

    test('dique e lâmina média do planalto', () {
      expect(diqueComporta(0.7, 0.3, 0.1), isTrue);
      expect(diqueComporta(0.35, 0.3, 0.1), isFalse);
      _perto('Lm = (0,10+0,20)/2', laminaMediaPlanalto(0.10, 0.20), 0.15);
    });
  });

  group('fórmulas documentadas · regime contínuo (pp. 64–72)', () {
    test('turno de rega TR = DTA·f·Z/ETc', () {
      _perto(
        'TR(2 mm/cm; 0,5; 50 cm; 7,2 mm/dia)',
        turnoRega(2, 0.5, 50, 7.2),
        2 * 0.5 * 50 / 7.2,
      );
      _perto(
        'TR numérico',
        turnoRega(2, 0.5, 50, 7.2),
        6.944444444444445,
        1e-12,
      );
    });

    test('Qe (eq. 1) e Qm (eq. 2) com o fator 0,116', () {
      final c = continua(
        porosidade: 0.5,
        zMm: 500,
        laminaMm: 150,
        etMmDia: 7.2,
        kMmDia: 7,
        areaHa: 20,
        turnoDias: 2 * 0.5 * 50 / 7.2,
      );
      _perto(
        'Qe literal',
        c.qeLS,
        0.116 *
            (0.5 * 500 + 150 + (7.2 + 7) * (2 * 0.5 * 50 / 7.2)) *
            20 /
            (2 * 0.5 * 50 / 7.2),
      );
      _perto('Qm literal', c.qmLS, 0.116 * (7.2 + 7) * 20);
      _perto('Qe dourado', c.qeLS, 166.576, 1e-9);
      _perto('Qm dourado', c.qmLS, 32.944, 1e-9);
    });

    test('Las = 3600 Qm ti/A e Ea = 100 Les/Las', () {
      _perto('Las com 1 L/s, 1 h e 1000 m²', laminaAplicada(1, 1, 1000), 3.6);
      _perto(
        'Las semanal',
        laminaAplicada(32.944, 168, 200000),
        3600 * 32.944 * 168 / 200000,
      );
      _perto('Ea = 100 útil/aplicado', eficienciaRazao(80, 100), 80);
    });

    test('simulador permanente usa Qe, Qm, Ec e Ea semanais', () {
      final projeto = ProjetoInundacao.exemploAula8Permanente();
      final r = const BasinSimulationCoordinator().executarProjeto(projeto);
      final qm = r.metricas['Vazão de manutenção']!;
      final qd = r.metricas['Vazão disponível']!;
      final las = r.metricas['Lâmina aplicada por semana Las']!;
      final les = r.metricas['Lâmina evapotranspirada por semana Les']!;
      final ea = r.metricas['Eficiência de aplicação Ea']!;

      _perto('TR', r.metricas['Turno de rega']!, 6.944444444444445, 1e-12);
      _perto('Qe', r.metricas['Vazão de enchimento']!, 166.576, 1e-9);
      _perto('Qm', qm, 32.944, 1e-9);
      _perto(
        'Ec = 100 Qm/Qd',
        r.metricas['Eficiência de condução']!,
        100 * qm / qd,
      );
      _perto('Las = 3600 Qm 168/A', las, 3600 * qm * 168 / (20 * 10000));
      _perto('Les = ETc × 7', les, 7.2 * 7);
      _perto('Ea = 100 Les/Las', ea, 100 * les / las);
      _perto('resultado.eficiencia é Ea (não Ec)', r.eficiencia, ea);
      _perto(
        'volume de enchimento = solo + superfície + ET + percolação',
        r.metricas['Volume de enchimento']!,
        50000 + 30000 + 10000 + 9722.222222222223,
        1e-6,
      );
    });

    test('turno de rega fracionário é usado no Qe sem virar 1 dia', () {
      final projeto = ProjetoInundacao.exemploAula8Permanente().copyWith(
        dtaMmCm: 0.2,
        profundidadeCamadaMm: 100,
        fatorDisponibilidade: 0.5,
      );
      final tr = turnoRega(0.2, 0.5, 10, 7.2);
      expect(tr, lessThan(1));
      final r = const BasinSimulationCoordinator().executarProjeto(projeto);
      _perto('TR fracionário no resultado', r.metricas['Turno de rega']!, tr);

      final previa = fluxoPermanente(projeto)!;
      final esperado = continua(
        porosidade: 0.5,
        zMm: 100,
        laminaMm: 150,
        etMmDia: 7.2,
        kMmDia: 7,
        areaHa: 20,
        turnoDias: tr,
      );
      _perto('Qe da prévia usa o TR fracionário', previa.qeLS, esperado.qeLS);
      _perto(
        'Qe do resultado usa o TR fracionário',
        r.metricas['Vazão de enchimento']!,
        esperado.qeLS,
      );
    });
  });

  group('fórmulas documentadas · planejamento e volumes (pp. 61–84)', () {
    test('parcelas: TPP, NPD, APP, W0, NTT e Q', () {
      final p = parcelas(
        areaTotalM2: 80000,
        comprimentoM: 200,
        tabuleirosPorParcela: 2,
        q0M3MinM: 0.5,
        tiMin: 30,
        mudancaMin: 10,
        jornadaMinDia: 480,
        periodoDias: 1,
      );
      _perto('TPP = ti + tm', p.tppMin, 40);
      expect(p.npdInteiro, 12);
      _perto('NPD teórico', p.npdTeorico, 12);
      _perto('APP = área/(NPD PI)', p.appM2, 80000 / 12);
      _perto('W0 = APP/(NTP L)', p.larguraTabuleiroM, (80000 / 12) / (2 * 200));
      expect(p.ntt, 24);
      _perto('Q = W0 NTP Q0', p.qTotalM3Min, p.larguraTabuleiroM * 2 * 0.5);
      _perto('Q em L/s', p.qTotalLS, p.qTotalM3Min * 1000 / 60);
    });

    test('volumes do arroz: V1–V5, VT e vazões', () {
      final v = volumesArroz(
        ds: 1,
        dp: 2,
        ua: 0.5,
        pci: 0.5,
        h: 0.1,
        evaporacaoDia: 0.01,
        ksatDia: 0.001,
        periodoDias: 10,
        materiaSecaKgHa: 1000,
      );
      _perto('PT = 1 − Ds/Dp', v.pt, 0.5);
      _perto('Us = PT/Ds', v.us, 0.5);
      _perto('V1 = (Us−Ua) PCI 10000 Ds', v.v1M3Ha, 0);
      _perto('V2 = h 10000', v.v2M3Ha, 1000);
      _perto('V3 = h2 PI 10000', v.v3M3Ha, 1000);
      _perto('V4 = Ksat (h+PCI)/PCI PI 10000', v.v4M3Ha, 120);
      _perto('V5 = 0,4 MS', v.v5M3Ha, 400);
      _perto('VT = V1+…+V5', v.vtM3Ha, 2520);
      _perto('Q = volume área/(dias 86400)', vazaoVolume(86400, 1, 1), 1);
      _perto(
        'MS = sacos kg (1−umidade)/índice',
        materiaSecaTotal(10, 50, 0.2, 0.4),
        1000,
      );
    });

    test('solução parcial da p. 84 preserva lacunas e completa Q1/Q2', () {
      const service = ServicoVolumesArroz();
      final parcial = service.solucaoPagina84();
      _perto('PT', parcial.pt, 0.5283018867924528);
      _perto('Us', parcial.us, 0.4226415094339623);
      _perto('V2', parcial.v2M3Ha, 700);
      _perto('V3', parcial.v3M3Ha, 8000);
      _perto('V4', parcial.v4M3Ha, 670);
      expect(parcial.v1M3Ha, isNull);
      expect(parcial.v5M3Ha, isNull);
      expect(parcial.vtM3Ha, isNull);
      expect(parcial.q1M3S, isNull);
      expect(parcial.q2M3S, isNull);
      expect(parcial.dadosAusentes.join(' '), contains('Ua'));

      final completo = service.solucaoPagina84(
        uaGravimetrica: 0.1,
        massaSacoKg: 60,
        areaHa: 10,
        tdDias: 5,
        trDias: 95,
      );
      _perto(
        'Q1 = (V1+V2) A/(Td 86400)',
        completo.q1M3S!,
        (completo.v1M3Ha! + 700) * 10 / (5 * 86400),
      );
      _perto(
        'Q2 = (V3+V4+V5) A/(Tr 86400)',
        completo.q2M3S!,
        (8000 + 670 + completo.v5M3Ha!) * 10 / (95 * 86400),
      );
    });
  });

  group('simulador intermitente · integração das fórmulas', () {
    test('conversão L/s → m³/(min·m) e volume aplicado', () {
      const params = IrrigationParameters(
        comprimento: 200,
        declividade: 0,
        larguraOuEspacamento: 400,
        k: 0.0035,
        a: 0.47,
        vib: 0.00011,
        vazao: 500,
        tempoAplicacao: 0,
        laminaRequerida: 56,
        manningN: 0.04,
      );
      final r = SimuladorInundacao()(params);
      _perto(
        'Q0 unitário',
        r.metricas['Vazão unitária Q0']!,
        500 * 60 / 1000 / 400,
      );
      _perto('Área do tabuleiro', r.metricas['Área do tabuleiro']!, 200 * 400);
      _perto(
        'Volume aplicado = Q0 ti largura',
        r.metricas['Volume aplicado']!,
        r.metricas['Vazão unitária Q0']! *
            r.metricas['Tempo de oportunidade']! *
            400,
      );
      _perto(
        'Lâmina aplicada = Q0 ti/L',
        r.metricas['Lâmina aplicada']!,
        r.metricas['Vazão unitária Q0']! *
            r.metricas['Tempo de oportunidade']! /
            200 *
            1000,
      );
      _perto(
        'Volume infiltrado = lâmina média × área',
        r.metricas['Volume infiltrado']!,
        r.laminaMedia * 200 * 400,
      );
    });

    test('Vmax informado controla Q0max, a vazão total e o alerta', () {
      final base = ProjetoInundacao.exemploAula8Intermitente().copyWith(
        vmaxMMin: 4,
        vazaoTotalLs: null,
      );
      final r = const BasinSimulationCoordinator().executarProjeto(base);
      final q0max = vazaoNaoErosivaMaxima(4, 0.04, 200);
      _perto(
        'Q0max com Vmax 4',
        r.metricas['Vazão unitária máxima Q0max']!,
        q0max,
      );
      _perto(
        'vazão total máxima com Vmax 4',
        r.metricas['Vazão total máxima']!,
        q0max * 20 * 1000 / 60,
      );
      _perto(
        'vazão aplicada padrão = Q0max total',
        r.metricas['Vazão total']!,
        q0max * 20 * 1000 / 60,
      );
      expect(r.alertaVazaoExcedida, isNull);

      final excedida = base.copyWith(
        vazaoTotalLs: q0max * 20 * 1000 / 60 * 1.2,
      );
      final r2 = const BasinSimulationCoordinator().executarProjeto(excedida);
      expect(r2.alertaVazaoExcedida, contains('não erosiva'));
    });

    test('perfil, lâmina final e balanço percentual fecham', () {
      final base = ProjetoInundacao.exemploAula8Intermitente();
      final r = const BasinSimulationCoordinator().executarProjeto(base);
      final y0 = r.metricas['Profundidade normal y0']! / 1000;
      final q0 = r.metricas['Vazão unitária Q0']!;
      final ti = r.metricas['Tempo de oportunidade']!;
      final ta = r.metricas['Tempo de avanço']!;
      expect(r.perfilLongitudinal, hasLength(41));
      _perto(
        'lâmina no fim = 0,80 y0 + Q0(ti−ta)/L',
        r.perfilLongitudinal.last * 1000,
        0.8 * y0 * 1000 + q0 * (ti - ta) / 200 * 1000,
        1e-9,
      );
      _perto(
        'Ea + percolação + escoamento = 100',
        r.eficiencia + r.perdaPercolacao + r.perdaEscoamento,
        100,
        0.01,
      );
      expect(r.perdaPercolacao, inInclusiveRange(0, 100));
      expect(r.perdaEscoamento, inInclusiveRange(0, 100));
      _perto(
        'Lâmina útil + percolada + escoada = aplicada',
        r.metricas['Lâmina útil']! +
            r.metricas['Lâmina percolada']! +
            r.metricas['Lâmina escoada']!,
        r.metricas['Lâmina aplicada']!,
        0.01,
      );
    });

    test('vazão insuficiente continua virando FormatException amigável', () {
      expect(
        () => SimuladorInundacao()(
          const IrrigationParameters(
            comprimento: 200,
            declividade: 0,
            larguraOuEspacamento: 400,
            k: 0.0035,
            a: 0.47,
            vib: 0.00011,
            vazao: 0.5,
            tempoAplicacao: 0,
            laminaRequerida: 56,
            manningN: 0.04,
          ),
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('Vmax inválido é barrado com FormatException antes da hidráulica', () {
      final projeto = ProjetoInundacao.exemploAula8Intermitente().copyWith(
        vmaxMMin: 0,
      );
      expect(
        () => SimuladorInundacao()(projeto.toCompatParameters()),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('coordenação · seleção de vazão, anexos e G3', () {
    test('seleção de candidatas usa a IRN, não a lâmina média Lm', () {
      final projeto = ProjetoInundacao.exemploAula8Intermitente().copyWith(
        laminaInicialMm: 20,
        laminaFinalMm: 10,
        candidatasVazaoLs: const [100, 150, 200, 250],
      );
      expect(projeto.laminaMediaPlanaltoM, closeTo(0.015, 1e-12));
      expect(projeto.irnEfetivaMm, 56);

      final r = const BasinSimulationCoordinator().executarProjeto(projeto);
      final selecao = r.selecaoVazao!;
      final esperado = dimensionar(
        _soloPrimeira,
        l: 200,
        n: 0.04,
        irn: 0.056,
        vazao: 100 * 60 / 1000 / 20,
      );
      expect(selecao.vazaoEscolhidaLs, 100);
      expect(selecao.candidatasAvaliadas, 4);
      expect(selecao.candidatasRejeitadas, 0);
      _perto(
        'Ea da seleção com IRN',
        selecao.eficienciaPercent,
        esperado.eficienciaPercent,
      );
      expect(
        selecao.eficienciaPercent,
        isNot(closeTo(21.5142506215615, 1e-3)),
        reason: 'Lm de 15 mm não pode substituir a IRN de 56 mm',
      );
    });

    test('anexo de parcelas reproduz TPP, NPD, APP, W0, NTT e Q', () {
      final projeto = ProjetoInundacao.exemploAula8Intermitente();
      final r = const BasinSimulationCoordinator().executarProjeto(projeto);
      final anexo = r.planejamentoParcelas!;
      final esperado = const PlanejamentoInundacao().planejarParcelasProjeto(
        projeto.toCompatParameters(),
        q0M3MinM: r.metricas['Vazão unitária Q0']!,
        tiMin: r.metricas['Tempo de oportunidade']!,
        tabuleirosPorParcela: projeto.tabuleirosPorParcela,
        areaTotalM2: projeto.areaTotalM2,
      );
      _perto('TPP', anexo.tppMin, esperado.tppMin);
      _perto('NPD teórico', anexo.npdTeorico, esperado.npdTeorico);
      expect(anexo.npdInteiro, esperado.npdInteiro);
      _perto('APP', anexo.appM2, esperado.appM2);
      _perto('W0', anexo.larguraTabuleiroM, esperado.larguraTabuleiroM);
      expect(anexo.ntt, esperado.ntt);
      _perto('Q total', anexo.qTotalLS, esperado.qTotalLS);
    });

    test('checagem G3 e comparação de cenários', () {
      final projeto = ProjetoInundacao.exemploAula8Intermitente();
      final r = const BasinSimulationCoordinator().executarProjeto(projeto);
      expect(r.checagemOperacional, isNotNull);
      expect(r.checagemOperacional!.viavel, isTrue);

      final comparacao = calcularComparacaoCenarios(projeto);
      _perto(
        'primeira irrigação',
        comparacao.primeira.eficiencia,
        58.24490344811151,
        1e-5,
      );
      _perto(
        'terceira irrigação',
        comparacao.terceira.eficiencia,
        58.869157882385934,
        1e-5,
      );
    });
  });

  group('modelo e controlador · validação e ponte', () {
    test('regime intermitente exige k, a, VIB e Manning no modelo', () {
      final base = ProjetoInundacao.exemploAula8Intermitente();
      for (final entrada in [
        ('k', 'k da infiltração'),
        ('a', 'expoente a da infiltração'),
        ('vib_m_min', 'VIB'),
        ('rugosidade_n', 'Manning'),
      ]) {
        final projeto = ProjetoInundacao.fromMap({
          ...base.toMap(),
          entrada.$1: null,
        });
        final aviso = projeto.impedimento;
        expect(aviso, isNotNull, reason: '${entrada.$1} ausente deve bloquear');
        expect(aviso!.status.bloqueia, isTrue, reason: entrada.$1);
        expect(aviso.mensagem, contains(entrada.$2), reason: entrada.$1);
      }
    });

    test('Vmax inválido bloqueia sem lançar ArgumentError', () {
      final projeto = ProjetoInundacao.exemploAula8Intermitente().copyWith(
        vmaxMMin: 0,
      );
      final aviso = projeto.impedimento;
      expect(aviso, isNotNull);
      expect(aviso!.status.bloqueia, isTrue);
      expect(aviso.mensagem, contains('Vmax'));
    });

    test('Q0max derivado usa o Vmax do projeto', () {
      final projeto = ProjetoInundacao.exemploAula8Intermitente().copyWith(
        vmaxMMin: 4,
      );
      _perto(
        'Q0max total com Vmax 4',
        projeto.q0MaxLsTotal!,
        vazaoNaoErosivaMaxima(4, 0.04, 200) * 20 * 1000 / 60,
      );
    });

    test('getters derivados não lançam durante edição inválida', () {
      final base = ProjetoInundacao.exemploAula8Intermitente();
      final invalidos = [
        base.copyWith(vmaxMMin: 0),
        base.copyWith(vmaxMMin: -1),
        base.copyWith(rugosidadeN: 0),
        base.copyWith(comprimentoM: 0),
        base.copyWith(larguraM: 0),
      ];
      for (final projeto in invalidos) {
        expect(() => projeto.q0MaxLsTotal, returnsNormally);
        expect(projeto.q0MaxLsTotal, isNull);
        expect(projeto.impedimento?.status.bloqueia, isTrue);
      }
    });

    test('candidatas aceitam vírgula decimal sem confundir com separador', () {
      expect(BasinProjectController.parseCandidatasVazao('1,5'), [1.5]);
      expect(BasinProjectController.parseCandidatasVazao('1,5, 2,5'), [
        1.5,
        2.5,
      ]);
      expect(BasinProjectController.parseCandidatasVazao('250, 300,5'), [
        250,
        300.5,
      ]);
      expect(BasinProjectController.parseCandidatasVazao('100 150'), [
        100,
        150,
      ]);
      expect(BasinProjectController.parseCandidatasVazao('100;150'), [
        100,
        150,
      ]);
      expect(BasinProjectController.parseCandidatasVazao('abc'), isNull);

      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(basinProjectProvider.notifier);
      controller.setCandidatasVazao('250, 300,5');
      expect(container.read(basinProjectProvider).candidatasVazaoLs, [
        250,
        300.5,
      ]);
      controller.setCandidatasVazao('');
      expect(container.read(basinProjectProvider).candidatasVazaoLs, isEmpty);
    });

    test('ponte para IrrigationParameters preserva cultura e Pef', () {
      final projeto = ProjetoInundacao.exemploAula8Intermitente().copyWith(
        cultura: 'Arroz irrigado',
        precipitacaoEfetivaMmDia: 2.5,
      );
      final params = projeto.toCompatParameters();
      expect(params.nomeCultura, 'Arroz irrigado');
      expect(params.precipitacaoEfetivaMmDia, 2.5);

      final restaurado = ProjetoInundacao.fromLegacy(params);
      expect(restaurado.cultura, 'Arroz irrigado');
      expect(restaurado.precipitacaoEfetivaMmDia, 2.5);
    });

    test('chuva provável não vira crédito na ponte', () {
      final projeto = ProjetoInundacao.exemploAula8Intermitente().copyWith(
        origemChuva: OrigemChuva.provavel,
        precipitacaoEfetivaMmDia: 3,
      );
      expect(projeto.toCompatParameters().precipitacaoEfetivaMmDia, 0);
    });
  });

  group('tela · fórmulas exibidas nos resultados', () {
    testWidgets('KPI "Eficiência Ea" do permanente mostra a Ea, não a Ec', (
      tester,
    ) async {
      final projeto = ProjetoInundacao.exemploAula8Permanente();
      final resultado = const BasinSimulationCoordinator().executarProjeto(
        projeto,
      );
      final ea = resultado.metricas['Eficiência de aplicação Ea']!;
      final ec = resultado.metricas['Eficiência de condução']!;
      expect(ea, isNot(closeTo(ec, 1e-6)));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: BasinKpis(project: projeto, result: resultado),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Eficiência Ea'), findsOneWidget);
      expect(find.text(f(ea)), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('painel de referência tolera vazão inválida durante a edição', (
      tester,
    ) async {
      final projeto = ProjetoInundacao.exemploAula8Intermitente().copyWith(
        vazaoTotalLs: -10,
      );
      expect(projeto.impedimento?.status.bloqueia, isTrue);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: BasinReferencePanel(projeto: projeto),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.textContaining('Guia de área por vazão'), findsOneWidget);
    });
  });

  group('sanidade do SimulationResult', () {
    test('intermitente preenche todas as métricas e unidades exigidas', () {
      final r = const BasinSimulationCoordinator().executarProjeto(
        ProjetoInundacao.exemploAula8Intermitente(),
      );
      const chaves = [
        'Área do tabuleiro',
        'Vazão total',
        'Vazão total máxima',
        'Vazão unitária Q0',
        'Vazão unitária máxima Q0max',
        'Tempo de oportunidade',
        'Tempo de avanço',
        'Profundidade normal y0',
        'Expoente do avanço',
        'Declividade da superfície líquida S0',
        'Resíduo do balanço',
        'Infiltração no início I0',
        'Volume infiltrado',
        'Volume aplicado',
        'Lâmina aplicada',
        'Lâmina média infiltrada',
        'Lâmina útil',
        'Lâmina percolada',
        'Lâmina escoada',
        'Déficit de lâmina',
      ];
      for (final chave in chaves) {
        expect(r.metricas.containsKey(chave), isTrue, reason: chave);
        expect(r.metricas[chave]!.isFinite, isTrue, reason: chave);
        expect(r.unidadesMetricas.containsKey(chave), isTrue, reason: chave);
      }
      expect(r.alertaInfiltracao, isNull);
    });

    test('resultado permanente mantém as grandezas derivadas finitas', () {
      final r = const BasinSimulationCoordinator().executarProjeto(
        ProjetoInundacao.exemploAula8Permanente(),
      );
      for (final chave in [
        'Turno de rega',
        'Vazão de enchimento',
        'Vazão de manutenção',
        'Tempo de enchimento',
        'Volume de enchimento',
        'Eficiência de condução',
        'Eficiência de aplicação Ea',
        'Lâmina aplicada por semana Las',
        'Lâmina evapotranspirada por semana Les',
      ]) {
        expect(r.metricas[chave]!.isFinite, isTrue, reason: chave);
      }
      expect(r.perfilLongitudinal, everyElement(closeTo(0.15, 1e-12)));
    });
  });
}
