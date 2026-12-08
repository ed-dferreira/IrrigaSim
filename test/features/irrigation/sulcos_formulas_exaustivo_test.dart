// Verificação exaustiva das fórmulas do método de sulcos contra
// docs/documentação_sistema/formulas/formulas_sulcos.md.
//
// Cobre geometria, curva de avanço, curva de infiltração (todas as bases),
// vazão máxima não erosiva por textura, vazão reduzida, tempo de
// oportunidade, lâmina requerida/turno, desempenho, planejamento operacional,
// presets dos seis tipos de sulco e persistência.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:irrigasim/features/irrigacao_sulcos/models/curva_infiltracao.dart';
import 'package:irrigasim/features/irrigacao_sulcos/models/ensaios_sulco.dart';
import 'package:irrigasim/features/irrigacao_sulcos/models/entradas_projeto.dart';
import 'package:irrigasim/features/irrigacao_sulcos/models/geometria_sulco.dart';
import 'package:irrigasim/features/irrigacao_sulcos/models/indicadores_balanco.dart';
import 'package:irrigasim/features/irrigacao_sulcos/models/medicoes_campo.dart';
import 'package:irrigasim/features/irrigacao_sulcos/models/proveniencia_dado.dart';
import 'package:irrigasim/features/irrigacao_sulcos/models/tipo_sulco_info.dart';
import 'package:irrigasim/features/irrigacao_sulcos/services/desempenho_lamina.dart';
import 'package:irrigasim/features/irrigacao_sulcos/services/manejo_vazao.dart';
import 'package:irrigasim/features/irrigacao_sulcos/services/modelo_curva_avanco.dart';
import 'package:irrigasim/features/irrigacao_sulcos/services/modelo_infiltracao.dart';
import 'package:irrigasim/features/irrigacao_sulcos/services/seletor_comprimento.dart';
import 'package:irrigasim/features/irrigacao_sulcos/services/tempo_oportunidade.dart';
import 'package:irrigasim/features/irrigacao_sulcos/viewmodels/controlador_parametros_sulco.dart';
import 'package:irrigasim/shared/irrigacao/models/irrigation_parameters.dart';
import 'package:irrigasim/shared/clima/models/clima_demanda.dart';
import 'package:irrigasim/shared/irrigacao/services/lamina_requerida.dart';
import 'package:irrigasim/shared/irrigacao/services/operational_planning.dart';

void main() {
  group('geometria do sulco', () {
    test('seção em V: área, perímetro e raio hidráulico', () {
      const geometria = GeometriaSulco(
        forma: FormaSulco.v,
        larguraSuperiorM: 0.30,
        profundidadeM: 0.15,
        espacamentoM: 0.9,
      );
      expect(geometria.areaSecaoM2, closeTo(0.0225, 1e-12));
      expect(geometria.perimetroMolhadoM, closeTo(2 * math.sqrt(0.045), 1e-12));
      expect(
        geometria.raioHidraulicoM,
        closeTo(0.0225 / (2 * math.sqrt(0.045)), 1e-12),
      );
    });

    test('seção retangular: área e perímetro', () {
      const geometria = GeometriaSulco(
        forma: FormaSulco.retangular,
        larguraSuperiorM: 0.30,
        profundidadeM: 0.15,
        espacamentoM: 0.9,
      );
      expect(geometria.areaSecaoM2, closeTo(0.045, 1e-12));
      expect(geometria.perimetroMolhadoM, closeTo(0.30 + 2 * 0.15, 1e-12));
      expect(geometria.raioHidraulicoM, closeTo(0.045 / 0.6, 1e-12));
    });

    test('seção trapezoidal: área e perímetro pelo lado inclinado', () {
      const geometria = GeometriaSulco(
        forma: FormaSulco.trapezoidal,
        larguraSuperiorM: 0.30,
        larguraBaseM: 0.10,
        profundidadeM: 0.15,
        espacamentoM: 0.9,
      );
      final lado = math.sqrt(0.10 * 0.10 + 0.15 * 0.15);
      expect(geometria.areaSecaoM2, closeTo(0.03, 1e-12));
      expect(geometria.perimetroMolhadoM, closeTo(0.10 + 2 * lado, 1e-12));
    });

    test('dimensões ausentes retornam null sem inventar valores', () {
      const incompleta = GeometriaSulco(
        forma: FormaSulco.trapezoidal,
        larguraSuperiorM: 0.3,
        profundidadeM: 0.15,
        espacamentoM: 0.9,
      );
      expect(incompleta.areaSecaoM2, isNull);
      expect(incompleta.perimetroMolhadoM, isNull);
      expect(incompleta.raioHidraulicoM, isNull);
    });

    test('espaçamento E ≤ 2z da regra de raízes', () {
      const geometria = GeometriaSulco(
        forma: FormaSulco.v,
        larguraSuperiorM: 0.2,
        profundidadeM: 0.1,
        espacamentoM: 0.8,
      );
      expect(geometria.espacamentoValido(0.4), isTrue);
      expect(geometria.espacamentoValido(0.39), isFalse);
      expect(geometria.espacamentoValido(0), isFalse);
    });

    test('persistência da geometria preserva forma e dimensões', () {
      const geometria = GeometriaSulco(
        forma: FormaSulco.trapezoidal,
        larguraSuperiorM: 0.3,
        larguraBaseM: 0.1,
        profundidadeM: 0.15,
        espacamentoM: 0.9,
      );
      final volta = GeometriaSulco.fromMap(geometria.toMap());
      expect(volta.forma, FormaSulco.trapezoidal);
      expect(volta.larguraSuperiorM, 0.3);
      expect(volta.larguraBaseM, 0.1);
      expect(volta.profundidadeM, 0.15);
      expect(volta.espacamentoM, 0.9);
    });
  });

  group('curva de avanço Tx = k·x^b', () {
    test('dois pontos do material: k = 0,095 e b = 1,30', () {
      final curva = ModeloCurvaAvanco.ajustarDoisPontos(
        distanciaM: 200,
        tempoMin: 93.5,
        distanciaMetadeM: 100,
        tempoMetadeMin: 37.9,
        pontos: const [],
      );
      expect(curva.expoente, closeTo(1.3027685166, 1e-9));
      expect(curva.coeficiente, closeTo(0.0939944426, 1e-9));
      expect(
        ModeloCurvaAvanco.tempoAvanco(distanciaM: 200, parametros: curva),
        closeTo(93.5, 1e-9),
      );
      expect(
        ModeloCurvaAvanco.distanciaEmTempo(tempoMin: 93.5, parametros: curva),
        closeTo(200, 1e-6),
      );
    });

    test('mínimos quadrados do material: k = 0,0978 e b = 1,2944', () {
      const pontos = [
        PontoEnsaioAvanco(distanciaM: 0, tempoMin: 0),
        PontoEnsaioAvanco(distanciaM: 20, tempoMin: 5),
        PontoEnsaioAvanco(distanciaM: 40, tempoMin: 10.5),
        PontoEnsaioAvanco(distanciaM: 60, tempoMin: 19.2),
        PontoEnsaioAvanco(distanciaM: 80, tempoMin: 30),
        PontoEnsaioAvanco(distanciaM: 100, tempoMin: 37.9),
        PontoEnsaioAvanco(distanciaM: 120, tempoMin: 48),
        PontoEnsaioAvanco(distanciaM: 140, tempoMin: 60.5),
        PontoEnsaioAvanco(distanciaM: 160, tempoMin: 68),
        PontoEnsaioAvanco(distanciaM: 180, tempoMin: 81.3),
        PontoEnsaioAvanco(distanciaM: 200, tempoMin: 93.5),
      ];
      final curva = ModeloCurvaAvanco.ajustarMinimosQuadrados(pontos);
      expect(curva.coeficiente, closeTo(0.0978030764, 1e-9));
      expect(curva.expoente, closeTo(1.2944313738, 1e-9));
      expect(
        ModeloCurvaAvanco.tempoAvanco(distanciaM: 200, parametros: curva),
        closeTo(93.085, 0.01),
      );
      // A origem (0,0) é excluída apenas dos logaritmos.
      expect(curva.pontosOriginais, hasLength(11));
    });

    test('dois pontos rejeita metade que não é metade e ordem invertida', () {
      expect(
        () => ModeloCurvaAvanco.ajustarDoisPontos(
          distanciaM: 200,
          tempoMin: 90,
          distanciaMetadeM: 90,
          tempoMetadeMin: 35,
          pontos: const [],
        ),
        throwsArgumentError,
      );
      expect(
        () => ModeloCurvaAvanco.ajustarDoisPontos(
          distanciaM: 200,
          tempoMin: 30,
          distanciaMetadeM: 100,
          tempoMetadeMin: 35,
          pontos: const [],
        ),
        throwsArgumentError,
      );
    });

    test('validação detecta origem inválida, ordem e tempos repetidos', () {
      final origemInvalida = ModeloCurvaAvanco.validarPontos(const [
        PontoEnsaioAvanco(distanciaM: 0, tempoMin: 5),
        PontoEnsaioAvanco(distanciaM: 10, tempoMin: 10),
      ]);
      expect(origemInvalida.join(' '), contains('origem'));

      final foraDeOrdem = ModeloCurvaAvanco.validarPontos(const [
        PontoEnsaioAvanco(distanciaM: 0, tempoMin: 0),
        PontoEnsaioAvanco(distanciaM: 100, tempoMin: 20),
        PontoEnsaioAvanco(distanciaM: 50, tempoMin: 30),
      ]);
      expect(foraDeOrdem, isNotEmpty);

      final repetido = ModeloCurvaAvanco.validarPontos(const [
        PontoEnsaioAvanco(distanciaM: 0, tempoMin: 0),
        PontoEnsaioAvanco(distanciaM: 50, tempoMin: 20),
        PontoEnsaioAvanco(distanciaM: 100, tempoMin: 20),
      ]);
      expect(repetido.join(' '), contains('Tempo de avanço'));
    });

    test('gerarCurva cobre 0 e o comprimento total', () {
      const curva = ResultadoCurvaAvanco(
        coeficiente: 0.1,
        expoente: 1.3,
        metodo: MetodoAjusteAvanco.doisPontos,
        pontosOriginais: [],
      );
      final pontos = ModeloCurvaAvanco.gerarCurva(
        comprimentoM: 200,
        parametros: curva,
      );
      expect(pontos.first.distanciaM, 0);
      expect(pontos.first.tempoMin, 0);
      expect(pontos.last.distanciaM, 200);
      expect(pontos.last.tempoMin, closeTo(0.1 * math.pow(200, 1.3), 1e-9));
    });

    test('compatibilidade relativa entre k e b', () {
      const a = ResultadoCurvaAvanco(
        coeficiente: 0.1,
        expoente: 1.3,
        metodo: MetodoAjusteAvanco.doisPontos,
        pontosOriginais: [],
      );
      const b = ResultadoCurvaAvanco(
        coeficiente: 0.1005,
        expoente: 1.3005,
        metodo: MetodoAjusteAvanco.doisPontos,
        pontosOriginais: [],
      );
      const c = ResultadoCurvaAvanco(
        coeficiente: 0.2,
        expoente: 1.6,
        metodo: MetodoAjusteAvanco.doisPontos,
        pontosOriginais: [],
      );
      expect(ModeloCurvaAvanco.saoCompativeis(a, b), isTrue);
      expect(ModeloCurvaAvanco.saoCompativeis(a, c), isFalse);
    });
  });

  group('curva de infiltração em todas as bases', () {
    const kDoc = 35.203016822389664;
    const nDoc = -0.31077526032564873;

    CurvaInfiltracao curva({
      required TipoCurvaInfiltracao tipo,
      required BaseInfiltracao base,
      double coeficiente = kDoc,
      double expoente = nDoc,
      double? espacamento,
      double? vib,
    }) => CurvaInfiltracao(
      tipo: tipo,
      base: base,
      coeficiente: coeficiente,
      expoente: expoente,
      espacamentoConversaoM: espacamento,
      vibMmHora: vib,
      proveniencia: ProvenienciaDado.medido,
    );

    test('taxa em mm/h integra para I ≈ 0,851·T^0,689', () {
      final c = curva(
        tipo: TipoCurvaInfiltracao.taxa,
        base: BaseInfiltracao.milimetros,
      );
      final acumulada = c.parametrosAcumulados();
      expect(acumulada.coeficiente, closeTo(0.8512708747, 1e-9));
      expect(acumulada.expoente, closeTo(0.6892247397, 1e-9));
      expect(
        acumulada.coeficiente * math.pow(100, acumulada.expoente).toDouble(),
        closeTo(20.32, 0.05),
      );
    });

    test('a taxa instantânea é exatamente K·T^n (mm/h)', () {
      final c = curva(
        tipo: TipoCurvaInfiltracao.taxa,
        base: BaseInfiltracao.milimetros,
      );
      for (final t in [2.0, 10.0, 100.0, 149.0]) {
        expect(
          c.taxaMmPorHora(t),
          closeTo(kDoc * math.pow(t, nDoc), 1e-9),
          reason: 'T=$t min',
        );
      }
    });

    test('taxa em L/min/m converte pela razão 60/E', () {
      final c = curva(
        tipo: TipoCurvaInfiltracao.taxa,
        base: BaseInfiltracao.litrosPorMetro,
        coeficiente: 1,
        expoente: -0.3,
        espacamento: 1,
      );
      expect(c.taxaMmPorHora(10), closeTo(60 * math.pow(10, -0.3), 1e-9));
      final acumulada = c.parametrosAcumulados();
      expect(acumulada.expoente, closeTo(0.7, 1e-12));
      expect(acumulada.coeficiente, closeTo(1 / (1 * 0.7), 1e-12));
    });

    test('acumulada em L/m divide pelo espaçamento e mantém o expoente', () {
      final c = curva(
        tipo: TipoCurvaInfiltracao.acumulada,
        base: BaseInfiltracao.litrosPorMetro,
        coeficiente: 10,
        expoente: 0.5,
        espacamento: 2,
      );
      final acumulada = c.parametrosAcumulados();
      expect(acumulada.coeficiente, closeTo(5, 1e-12));
      expect(acumulada.expoente, 0.5);
      expect(acumulada.coeficiente * math.pow(100, 0.5), closeTo(50, 1e-9));
    });

    test('expoentes fora do domínio e falta de E são rejeitados', () {
      expect(
        () => curva(
          tipo: TipoCurvaInfiltracao.taxa,
          base: BaseInfiltracao.milimetros,
          expoente: -1,
        ).validar(),
        throwsFormatException,
      );
      expect(
        () => curva(
          tipo: TipoCurvaInfiltracao.acumulada,
          base: BaseInfiltracao.milimetros,
          expoente: 0,
        ).validar(),
        throwsFormatException,
      );
      expect(
        () => curva(
          tipo: TipoCurvaInfiltracao.taxa,
          base: BaseInfiltracao.litrosPorMetro,
        ).validar(),
        throwsFormatException,
      );
      expect(
        () => curva(
          tipo: TipoCurvaInfiltracao.taxa,
          base: BaseInfiltracao.milimetros,
          coeficiente: 0,
        ).validar(),
        throwsFormatException,
      );
    });

    test('cruzamento com a VIB em T ≈ 122,5 min', () {
      final c = curva(
        tipo: TipoCurvaInfiltracao.taxa,
        base: BaseInfiltracao.milimetros,
        vib: 7.9,
      );
      expect(c.tempoCruzamentoVibMin(), closeTo(122.51067, 1e-4));
      expect(
        c.avisoParaOportunidade(200, menorTempoMin: 100),
        contains('abaixo da VIB'),
      );
      expect(c.avisoParaOportunidade(100, menorTempoMin: 100), isNull);
    });

    test('aviso de calibração cobre tempos fora do intervalo medido', () {
      final c = CurvaInfiltracao(
        tipo: TipoCurvaInfiltracao.acumulada,
        base: BaseInfiltracao.milimetros,
        coeficiente: 2,
        expoente: 0.5,
        tempoMinCalibrado: 10,
        tempoMaxCalibrado: 100,
        proveniencia: ProvenienciaDado.medido,
      );
      expect(
        c.avisoParaOportunidade(200, menorTempoMin: 5),
        contains('fora do intervalo'),
      );
      expect(c.avisoParaOportunidade(80, menorTempoMin: 20), isNull);
      expect(c.tempoCruzamentoVibMin(), isNull);
    });

    test('persistência preserva tipo, base, calibração e proveniência', () {
      final original = CurvaInfiltracao(
        tipo: TipoCurvaInfiltracao.taxa,
        base: BaseInfiltracao.litrosPorMetro,
        coeficiente: 1.4,
        expoente: -0.25,
        espacamentoConversaoM: 0.9,
        vibMmHora: 7.9,
        dataEnsaio: DateTime(2026, 11, 4),
        tempoMinCalibrado: 2,
        tempoMaxCalibrado: 149,
        proveniencia: ProvenienciaDado.medido,
      );
      final volta = CurvaInfiltracao.fromMap(original.toMap());
      expect(volta.tipo, original.tipo);
      expect(volta.base, original.base);
      expect(volta.coeficiente, original.coeficiente);
      expect(volta.expoente, original.expoente);
      expect(volta.espacamentoConversaoM, 0.9);
      expect(volta.vibMmHora, 7.9);
      expect(volta.dataEnsaio, DateTime(2026, 11, 4));
      expect(volta.tempoMinCalibrado, 2);
      expect(volta.tempoMaxCalibrado, 149);
      expect(volta.proveniencia, ProvenienciaDado.medido);
    });
  });

  group('vazão máxima não erosiva qmax = C/S0^a', () {
    // [c, a] da tabela Hamad e Stringham (formulas_sulcos.md, §9.2).
    const parametros = {
      TexturaSolo.muitoFina: (0.892, 0.937),
      TexturaSolo.fina: (0.988, 0.550),
      TexturaSolo.media: (0.613, 0.733),
      TexturaSolo.grossa: (0.644, 0.704),
      TexturaSolo.muitoGrossa: (0.665, 0.548),
    };

    test('reproduz a tabela por textura em S = 0,5%', () {
      const esperado = {
        TexturaSolo.muitoFina: 1.707772,
        TexturaSolo.fina: 1.446517,
        TexturaSolo.media: 1.018862,
        TexturaSolo.grossa: 1.049086,
        TexturaSolo.muitoGrossa: 0.972268,
      };
      esperado.forEach((textura, valor) {
        final resultado = ManejoVazao.calcularVazaoMaxima(
          declividadePercent: 0.5,
          textura: textura,
        );
        expect(resultado.qmaxLs, closeTo(valor, 1e-6), reason: '$textura');
        final (c, a) = parametros[textura]!;
        expect(resultado.qmaxLs, closeTo(c / math.pow(0.5, a), 1e-12));
      });
    });

    test('forma simplificada 0,631/S e rejeição de S ≤ 0', () {
      final resultado = ManejoVazao.calcularVazaoMaxima(
        declividadePercent: 2,
        textura: TexturaSolo.media,
      );
      expect(resultado.qmaxSimplificadaLs, closeTo(0.3155, 1e-12));
      expect(
        () => ManejoVazao.calcularVazaoMaxima(
          declividadePercent: 0,
          textura: TexturaSolo.media,
        ),
        throwsArgumentError,
      );
      expect(
        () => ManejoVazao.calcularVazaoMaxima(
          declividadePercent: double.nan,
          textura: TexturaSolo.media,
        ),
        throwsArgumentError,
      );
    });

    test('avaliação de erosão e faixa operacional', () {
      expect(
        ManejoVazao.avaliarVazao(
          vazaoAplicadaLs: 2,
          qmaxLs: 1,
          vazaoReduzidaLs: null,
        ),
        contains('VAZÃO EROSIVA'),
      );
      expect(
        ManejoVazao.avaliarVazao(
          vazaoAplicadaLs: 0.3,
          qmaxLs: 1,
          vazaoReduzidaLs: 0.5,
        ),
        contains('abaixo da faixa operacional'),
      );
      expect(
        ManejoVazao.avaliarVazao(
          vazaoAplicadaLs: 0.8,
          qmaxLs: 1,
          vazaoReduzidaLs: 0.5,
        ),
        isNull,
      );
    });
  });

  group('vazão reduzida Qr = f0·L·E·fator/3600', () {
    test('exemplo do PDF: 7,9 mm/h, 200 m e E = 1 m gera 0,4389 L/s', () {
      final semFator = ManejoVazao.calcularVazaoReduzida(
        f0MmH: 7.9,
        comprimentoM: 200,
        espacamentoM: 1,
      );
      expect(semFator.vazaoReduzidaLs, closeTo(0.4388888889, 1e-9));
      expect(semFator.fatorAplicado, isNull);

      final comFator = ManejoVazao.calcularVazaoReduzida(
        f0MmH: 7.9,
        comprimentoM: 200,
        espacamentoM: 1,
        fator11: 1.1,
      );
      expect(comFator.vazaoReduzidaLs, closeTo(0.4827777778, 1e-9));
      expect(comFator.fatorAplicado, 1.1);
    });

    test('fator só aceita 1,0 a 1,1 e entradas positivas', () {
      expect(
        () => ManejoVazao.calcularVazaoReduzida(
          f0MmH: 7.9,
          comprimentoM: 200,
          espacamentoM: 1,
          fator11: 1.2,
        ),
        throwsArgumentError,
      );
      expect(
        () => ManejoVazao.calcularVazaoReduzida(
          f0MmH: -1,
          comprimentoM: 200,
          espacamentoM: 1,
        ),
        throwsArgumentError,
      );
    });

    test('estimativa pela derivada da curva acumulada', () {
      final resultado = ManejoVazao.estimarVazaoReduzidaDaCurva(
        coeficienteAcumuladoMmMinA: 2.83,
        expoenteAcumulado: 0.554,
        oportunidadeFinalMin: 130,
        comprimentoM: 200,
        espacamentoM: 0.9,
      );
      final taxa = 60 * 2.83 * 0.554 * math.pow(130, 0.554 - 1);
      expect(
        resultado.vazaoReduzidaLs,
        closeTo(taxa * 200 * 0.9 / 3600, 1e-12),
      );
    });

    test('somatório espacial F24 usa trapézios e exige cobertura total', () {
      const estacas = [
        MedicaoAvanco(distanciaM: 0, tempoMin: 0),
        MedicaoAvanco(distanciaM: 100, tempoMin: 40),
        MedicaoAvanco(distanciaM: 200, tempoMin: 90),
      ];
      final soma = ManejoVazao.estimarSomatorioEspacial(
        estacas: estacas,
        comprimentoM: 200,
        espacamentoM: 0.9,
        instanteMudancaMin: 110,
        coeficienteAcumuladoMmMinA: 2.83,
        expoenteAcumulado: 0.554,
      );
      expect(soma.vazaoReduzidaLs, greaterThan(0));
      expect(
        () => ManejoVazao.estimarSomatorioEspacial(
          estacas: estacas,
          comprimentoM: 250,
          espacamentoM: 0.9,
          instanteMudancaMin: 110,
          coeficienteAcumuladoMmMinA: 2.83,
          expoenteAcumulado: 0.554,
        ),
        throwsFormatException,
      );
    });
  });

  group('tempo de oportunidade e de irrigação', () {
    test('To(i) = Tc + Td + Trec − Tx(i)', () {
      final ponto = TempoOportunidade.calcularPonto(
        tempoCorteMin: 200,
        tempoDeplecaoMin: 10,
        tempoRecessoMin: 5,
        tempoAvancoMin: 60,
      );
      expect(ponto.tempoMin, closeTo(155, 1e-12));
      expect(ponto.ehNegativo, isFalse);
    });

    test('oportunidade negativa é rejeitada', () {
      expect(
        () => TempoOportunidade.calcularPonto(
          tempoCorteMin: 20,
          tempoAvancoMin: 25,
        ),
        throwsArgumentError,
      );
    });

    test('Ti = To + Ta e Tc = To + Ta no último ponto', () {
      final resultado = TempoOportunidade.calcularTempoIrrigacao(
        tempoOportunidadeMin: 130,
        tempoAvancoMin: 90,
        pontosAvanco: const [
          PontoAvanco(0, 0),
          PontoAvanco(100, 40),
          PontoAvanco(200, 90),
        ],
      );
      expect(resultado.tempoTotalMin, closeTo(220, 1e-12));
      expect(resultado.tempoTotalH, closeTo(220 / 60, 1e-12));
      expect(resultado.pontos.last.tempoCorteMin, closeTo(220, 1e-12));
      expect(resultado.pontos.last.tempoMin, closeTo(130, 1e-12));
      expect(resultado.pontos[1].tempoMin, closeTo(180, 1e-12));
    });

    test('tempo de corte mínimo e lâmina acumulada por ponto', () {
      expect(
        TempoOportunidade.tempoCorteMinimo(
          tempoDeplecaoMin: 10,
          tempoRecessoMin: 5,
          tempoAvancoMaximoMin: 90,
        ),
        closeTo(75, 1e-12),
      );
      const parametros = ParametrosInfiltracao(
        coeficiente: 60,
        expoente: 0,
        origem: OrigemParametrosInfiltracao.valorInformado,
        unidadeCoeficiente: 'mm/h',
      );
      final laminas = TempoOportunidade.calcularLaminaPorPonto(
        pontosOportunidade: [
          TempoOportunidade.calcularPonto(
            tempoCorteMin: 100,
            tempoAvancoMin: 0,
          ),
          TempoOportunidade.calcularPonto(
            tempoCorteMin: 100,
            tempoAvancoMin: 100,
          ),
        ],
        parametrosInfiltracao: parametros,
      );
      // I = (60/(60·1))·T = T mm.
      expect(laminas[0], closeTo(100, 1e-9));
      expect(laminas[1], 0);
    });
  });

  group('lâmina requerida e turno de rega', () {
    test('IRN = [(UCC−UPMP)/10]·Ds·z·f e TR = IRN/(ETc−Pef)', () {
      final resultado = LaminaRequeridaCalculator.calcular(
        uccPercentual: 35,
        upmpPercentual: 15,
        densidadeGcm3: 1.3,
        profundidadeRaizesCm: 60,
        fracaoAguaDisponivel: 0.4,
        demandaLiquidaMmDia: 5,
      );
      expect(resultado.irnMm, closeTo(62.4, 1e-9));
      expect(resultado.turnoCalculadoDias, closeTo(12.48, 1e-9));
      expect(resultado.turnoOperacionalDias, 12);
      expect(resultado.faad, closeTo(0.2, 1e-12));
    });

    test('turno operacional tem piso de 1 dia', () {
      final resultado = LaminaRequeridaCalculator.calcular(
        uccPercentual: 20,
        upmpPercentual: 18,
        densidadeGcm3: 1.2,
        profundidadeRaizesCm: 10,
        fracaoAguaDisponivel: 0.2,
        demandaLiquidaMmDia: 50,
      );
      expect(resultado.turnoCalculadoDias, lessThan(1));
      expect(resultado.turnoOperacionalDias, 1);
    });

    test('rejeita UCC ≤ UPMP, fração fora de 0–1 e demanda não positiva', () {
      expect(
        () => LaminaRequeridaCalculator.calcular(
          uccPercentual: 15,
          upmpPercentual: 15,
          densidadeGcm3: 1.4,
          profundidadeRaizesCm: 40,
          fracaoAguaDisponivel: 0.5,
          demandaLiquidaMmDia: 4,
        ),
        throwsArgumentError,
      );
      expect(
        () => LaminaRequeridaCalculator.calcular(
          uccPercentual: 30,
          upmpPercentual: 15,
          densidadeGcm3: 1.4,
          profundidadeRaizesCm: 40,
          fracaoAguaDisponivel: 1.2,
          demandaLiquidaMmDia: 4,
        ),
        throwsArgumentError,
      );
      expect(
        () => LaminaRequeridaCalculator.calcular(
          uccPercentual: 30,
          upmpPercentual: 15,
          densidadeGcm3: 1.4,
          profundidadeRaizesCm: 40,
          fracaoAguaDisponivel: 0.5,
          demandaLiquidaMmDia: 0,
        ),
        throwsArgumentError,
      );
    });
  });

  group('lâmina aplicada e eficiências', () {
    test('Lm = 60 mm com Tt = 3,33 h, q = 1 L/s, C = 200 m e L = 1 m', () {
      expect(
        DesempenhoLamina.laminaConstante(
          tempoTotalMin: 200,
          vazaoLs: 1,
          espacamentoM: 1,
          comprimentoM: 200,
        ),
        closeTo(60, 1e-9),
      );
    });

    test('Lm com redução de vazão ≈ 36,45 mm (PDF §14.4)', () {
      expect(
        DesempenhoLamina.laminaComReducao(
          tempoTotalMin: 200,
          tempoReducaoMin: 140,
          vazaoInicialLs: 1,
          vazaoReduzidaLs: 0.4388888889,
          espacamentoM: 1,
          comprimentoM: 200,
        ),
        closeTo(36.45, 0.05),
      );
    });

    test('Ea, Ed, Pp, Pe e GA do exemplo resolvido', () {
      final desempenho = DesempenhoLamina.calcularDesempenho(
        perfilInfiltrado: const [31.2, 30.0],
        laminaRequerida: 30,
        laminaAplicada: 60,
      );
      expect(desempenho.laminaMediaInfiltrada, closeTo(30.6, 1e-9));
      expect(desempenho.eficienciaAplicacao, closeTo(50, 1e-9));
      expect(desempenho.eficienciaDistribuicao, closeTo(98.0392156863, 1e-9));
      expect(desempenho.perdaPercolacao, closeTo(1, 1e-9));
      expect(desempenho.perdaEscoamento, closeTo(49, 1e-9));
      expect(desempenho.eficienciaAdequacao, closeTo(100, 1e-9));
    });

    test('média espacial por trapézios com pontos intermediários', () {
      final desempenho = DesempenhoLamina.calcularDesempenho(
        perfilInfiltrado: const [10, 20, 30],
        laminaRequerida: 20,
        laminaAplicada: 60,
      );
      // Trapézios: (10 + 2·20 + 30) / (2·(3−1)) = 20.
      expect(desempenho.laminaMediaInfiltrada, closeTo(20, 1e-12));
      expect(desempenho.eficienciaAplicacao, closeTo(50, 1e-9));
    });

    test('diagnóstico aponta Ea, percolação, escoamento e distribuição', () {
      const desempenho = DesempenhoResultado(
        eficienciaAplicacao: 50,
        eficienciaDistribuicao: 60,
        eficienciaConducao: 100,
        eficienciaAdequacao: 80,
        perdaPercolacao: 20,
        perdaEscoamento: 30,
        laminaMediaInfiltrada: 30,
        laminaAplicada: 60,
        laminaRequerida: 25,
        classificacaoEa: 'Ruim',
        classificacaoCuc: 'Ruim',
        classificacaoDu: 'Ruim',
      );
      final avisos = DesempenhoLamina.diagnosticar(desempenho: desempenho);
      expect(
        avisos.any((aviso) => aviso.contains('Eficiência de aplicação')),
        isTrue,
      );
      expect(avisos.any((aviso) => aviso.contains('percolação')), isTrue);
      expect(avisos.any((aviso) => aviso.contains('escoamento')), isTrue);
      expect(avisos.any((aviso) => aviso.contains('Distribuição')), isTrue);
    });

    test('redução exige Tr ≤ Tt e qr ≤ qi', () {
      expect(
        () => DesempenhoLamina.laminaComReducao(
          tempoTotalMin: 60,
          tempoReducaoMin: 61,
          vazaoInicialLs: 1,
          vazaoReduzidaLs: 0.5,
          espacamentoM: 1,
          comprimentoM: 100,
        ),
        throwsArgumentError,
      );
      expect(
        () => DesempenhoLamina.laminaComReducao(
          tempoTotalMin: 60,
          tempoReducaoMin: 30,
          vazaoInicialLs: 1,
          vazaoReduzidaLs: 1.5,
          espacamentoM: 1,
          comprimentoM: 100,
        ),
        throwsArgumentError,
      );
    });
  });

  group('planejamento operacional NTS/NSD/TIP/NPD/NSP/Q', () {
    test('cenário de 600 sulcos em 10 dias', () {
      final plano = OperationalPlanning.calcular(
        areaTotalM2: 600 * 200,
        comprimentoSulcoM: 200,
        espacamentoM: 1,
        periodoIrrigacaoDias: 10,
        tempoFornecimentoH: 220 / 60,
        tempoMudancaParcelaH: 0.5,
        jornadaDiariaH: 14,
        vazaoInicialLs: 1,
        perdasConducaoLs: 0.5,
        vazaoDisponivelLs: 20,
      );
      expect(plano.ntsTeorico, closeTo(600, 1e-12));
      expect(plano.nsdTeorico, closeTo(60, 1e-12));
      expect(plano.tipH, closeTo(4.1666666667, 1e-9));
      expect(plano.npdTeorico, closeTo(14 / (220 / 60 + 0.5), 1e-12));
      expect(plano.ntsOperacional, 600);
      expect(plano.nsdOperacional, 60);
      expect(plano.npdOperacional, 3);
      expect(plano.nspOperacional, 20);
      expect(plano.qProjetoOperacional, closeTo(20.5, 1e-12));
      expect(plano.diasNecessariosOperacional, 10);
      expect(plano.agendaViavel, isTrue);
      // A vazão de projeto (20,5 L/s) supera a disponível (20 L/s).
      expect(plano.vazaoDisponivelSuficiente, isFalse);
    });

    test('NPD é o piso inteiro da jornada dividida pelo TIP', () {
      final plano = OperationalPlanning.calcular(
        areaTotalM2: 10000,
        comprimentoSulcoM: 100,
        espacamentoM: 1,
        periodoIrrigacaoDias: 10,
        tempoFornecimentoH: 3,
        tempoMudancaParcelaH: 0.5,
        jornadaDiariaH: 14,
        vazaoInicialLs: 1,
      );
      expect(plano.tipH, closeTo(3.5, 1e-12));
      expect(plano.npdTeorico, closeTo(4, 1e-12));
      expect(plano.npdOperacional, 4);
      expect(plano.nspOperacional, (plano.nsdOperacional / 4).ceil());
    });

    test('razão TIP > jornada torna a agenda inviável', () {
      final plano = OperationalPlanning.calcular(
        areaTotalM2: 10000,
        comprimentoSulcoM: 100,
        espacamentoM: 1,
        periodoIrrigacaoDias: 10,
        tempoFornecimentoH: 9,
        tempoMudancaParcelaH: 0.5,
        jornadaDiariaH: 8,
        vazaoInicialLs: 1,
      );
      expect(plano.npdOperacional, 0);
      expect(plano.agendaViavel, isFalse);
      expect(plano.motivoInviabilidade, contains('excede a jornada'));
    });

    test('vazão de projeto acima da disponível é sinalizada', () {
      final plano = OperationalPlanning.calcular(
        areaTotalM2: 10000,
        comprimentoSulcoM: 100,
        espacamentoM: 1,
        periodoIrrigacaoDias: 10,
        tempoFornecimentoH: 3,
        tempoMudancaParcelaH: 0.5,
        jornadaDiariaH: 14,
        vazaoInicialLs: 1,
        vazaoDisponivelLs: 1,
      );
      expect(plano.vazaoDisponivelSuficiente, isFalse);
      expect(plano.motivoInviabilidade, contains('excede a vazão disponível'));
    });

    test('auxiliares de jornada e dias completos', () {
      expect(
        OperationalPlanning.tempoDiarioIrrigacao(
          parcelasPorDia: 3,
          tempoFornecimentoH: 4,
          tempoMudancaParcelaH: 0.5,
        ),
        closeTo(13.5, 1e-12),
      );
      expect(
        OperationalPlanning.verificarJornada(
          jornadaDiariaH: 14,
          parcelasPorDia: 3,
          tempoFornecimentoH: 4,
          tempoMudancaParcelaH: 0.5,
        ),
        isTrue,
      );
      expect(OperationalPlanning.diasParaCompletar(nsd: 60, npd: 4), 15);
      expect(OperationalPlanning.diasParaCompletar(nsd: 60, npd: 0), 60);
    });
  });

  group('seletor de comprimento', () {
    const avanco = ResultadoCurvaAvanco(
      coeficiente: 0.1,
      expoente: 1.2,
      metodo: MetodoAjusteAvanco.doisPontos,
      pontosOriginais: [],
    );
    const infiltracao = ParametrosInfiltracao(
      coeficiente: 60,
      expoente: 0,
      origem: OrigemParametrosInfiltracao.valorInformado,
      unidadeCoeficiente: 'mm/h',
    );

    test('gera candidatos regulares incluindo o máximo', () {
      expect(
        SeletorComprimento.gerarCandidatos(
          comprimentoMaximo: 230,
          comprimentoMinimo: 50,
          intervalo: 50,
        ),
        [50, 100, 150, 200, 230],
      );
    });

    test('vazão erosiva reprova o candidato', () {
      final resultado = SeletorComprimento.selecionar(
        comprimentosCandidatos: const [100],
        parametrosAvanco: avanco,
        parametrosInfiltracao: infiltracao,
        vazaoLs: 5,
        espacamentoM: 1,
        declividadePercent: 0.5,
        tempoAplicacaoMin: 100,
        textura: TexturaSolo.media,
      );
      expect(resultado.comprimentoEscolhidoM, isNull);
      expect(resultado.avaliacoes.single.motivo, contains('Vazão erosiva'));
    });

    test(
      'eficiência abaixo do mínimo reprova e comprimento máximo é respeitado',
      () {
        const infiltracaoLenta = ParametrosInfiltracao(
          coeficiente: 6,
          expoente: 0,
          origem: OrigemParametrosInfiltracao.valorInformado,
          unidadeCoeficiente: 'mm/h',
        );
        final abaixo = SeletorComprimento.selecionar(
          comprimentosCandidatos: const [100],
          parametrosAvanco: avanco,
          parametrosInfiltracao: infiltracaoLenta,
          vazaoLs: 1,
          espacamentoM: 1,
          declividadePercent: 0.5,
          tempoAplicacaoMin: 100,
          eficienciaMinima: 90,
        );
        expect(abaixo.comprimentoEscolhidoM, isNull);
        expect(abaixo.avaliacoes.single.motivo, contains('abaixo do mínimo'));

        final limitado = SeletorComprimento.selecionar(
          comprimentosCandidatos: const [100],
          parametrosAvanco: avanco,
          parametrosInfiltracao: infiltracao,
          vazaoLs: 0.5,
          espacamentoM: 1,
          declividadePercent: 0.5,
          tempoAplicacaoMin: 100,
          comprimentoMaximo: 90,
        );
        expect(limitado.comprimentoEscolhidoM, isNull);
        expect(
          limitado.avaliacoes.single.motivo,
          contains('comprimento máximo do terreno'),
        );
      },
    );
  });

  group('presets dos seis tipos de sulco', () {
    for (final tipo in TipoSulco.values) {
      test('${tipo.displayName} calcula e fecha o balanço', () async {
        final controller = ControladorParametrosSulco();
        controller.definirTipoSulco(tipo);
        final estado = controller.state;
        expect(estado.comprimento, greaterThan(0));
        expect(estado.vazao, greaterThan(0));
        expect(estado.larguraOuEspacamento, greaterThan(0));
        expect(estado.tempoAvancoFinalMin, greaterThan(0));

        await controller.executarSimulacao();
        expect(controller.state.erro, isNull, reason: '$tipo');
        final resultado = controller.state.resultado!;
        final balanco = resultado.balancoSulco!;

        expect(resultado.tempoAvanco, greaterThan(0));
        expect(resultado.laminaAplicadaMediaMm, greaterThan(0));
        expect(resultado.eficiencia, inInclusiveRange(0, 100));
        expect(resultado.eficienciaRequerimento, inInclusiveRange(0, 100));
        expect(resultado.eficienciaDistribuicaoEd, inInclusiveRange(0, 100));
        expect(resultado.adequacaoUtilGa, inInclusiveRange(0, 100));
        expect(
          balanco.laminaUtilMm + balanco.laminaPercoladaMm,
          closeTo(balanco.laminaMediaInfiltradaMm, 1e-8),
        );
        expect(
          balanco.laminaUtilMm +
              balanco.laminaPercoladaMm +
              balanco.laminaEscoadaMm,
          closeTo(resultado.laminaAplicadaMediaMm!, 1e-8),
        );
        expect(resultado.planejamentoOperacional, isNotNull);
      });
    }

    test('cada tipo tem faixa de declividade própria', () {
      expect(
        TipoSulcoInfo.para(TipoSulco.sulcos_comuns).declividade.usavelMax,
        1.0,
      );
      expect(
        TipoSulcoInfo.para(TipoSulco.sulcos_corrugados).declividade.usavelMax,
        15.0,
      );
      expect(
        TipoSulcoInfo.para(TipoSulco.sulcos_nivel_fechados)
            .declividade
            .faixaUsavelLabel,
        '0% a 0.5%',
      );
      expect(
        TipoSulcoInfo.para(TipoSulco.sulcos_contorno)
            .declividade
            .faixaUsavelLabel,
        'Não informado',
      );
    });
  });

  group('dimensionamento por Criddle', () {
    test('usa a curva de infiltração medida, não o k/a legado', () {
      final controller = ControladorParametrosSulco();
      controller.atualizarCampo(
        campo: 'comprimentoMaximoTerrenoM',
        valor: '200',
      );
      controller.definirOrigemAvanco(OrigemAvanco.ensaio);
      controller.atualizarCampo(campo: 'vazaoEnsaioAvancoLs', valor: '1');
      controller.definirCondicoesEnsaioAvanco(
        'Solo médio, seção em V e orientação do projeto',
      );
      controller.definirPontosEnsaioAvanco(const [
        PontoEnsaioAvanco(distanciaM: 0, tempoMin: 0),
        PontoEnsaioAvanco(distanciaM: 50, tempoMin: 20),
        PontoEnsaioAvanco(distanciaM: 100, tempoMin: 40),
        PontoEnsaioAvanco(distanciaM: 150, tempoMin: 60),
        PontoEnsaioAvanco(distanciaM: 200, tempoMin: 90),
      ]);
      controller.definirOrigemCurvaInfiltracao(
        OrigemCurvaInfiltracao.ensaioEntradaSaida,
      );
      controller.atualizarCampo(
        campo: 'distanciaEnsaioInfiltracaoM',
        valor: '100',
      );
      controller.atualizarCampo(
        campo: 'espacamentoEnsaioInfiltracaoM',
        valor: '0.9',
      );
      controller.definirMedicoesEntradaSaida(const [
        MedicaoEntradaSaida(tempoMin: 10, vazaoEntradaLs: 1, vazaoSaidaLs: 0.5),
        MedicaoEntradaSaida(tempoMin: 20, vazaoEntradaLs: 1, vazaoSaidaLs: 0.6),
        MedicaoEntradaSaida(tempoMin: 30, vazaoEntradaLs: 1, vazaoSaidaLs: 0.7),
      ]);
      // Valores legados absurdos: não podem contaminar o dimensionamento.
      controller.atualizarCampo(campo: 'k', valor: '0.001');
      controller.atualizarCampo(campo: 'a', valor: '0.1');

      final area = 100 * 0.9;
      final pontosMedidos = [
        for (final medicao in controller.state.medicoesEntradaSaida)
          PontoInfiltracaoMedido(
            tempoMin: medicao.tempoMin,
            taxaMmHora: ModeloInfiltracao.viEnsaioSaida(
              qEntradaLs: medicao.vazaoEntradaLs,
              qSaidaLs: medicao.vazaoSaidaLs,
              areaM2: area,
            ),
          ),
      ];
      final ajuste = ModeloInfiltracao.ajustarCurva(pontosMedidos);
      final expoente = ajuste.expoente + 1;
      final coeficiente = ajuste.coeficiente / (60 * expoente);
      final irn = controller.state.laminaRequerida;
      final toEsperado = math.pow(irn / coeficiente, 1 / expoente).toDouble();

      controller.dimensionarComprimentoCriddle();

      expect(
        controller.state.mensagemPlanejamento,
        contains('regra prática de Criddle'),
      );
      expect(controller.state.tempoAplicacao, closeTo(toEsperado, 1e-6));
      expect(
        controller.state.tempoAvancoFinalMin,
        closeTo(controller.state.tempoAplicacao / 4, 1e-8),
      );
      expect(controller.state.comprimento, inInclusiveRange(0, 200));
    });
  });

  group('persistência das entradas e dos indicadores', () {
    test('EntradasProjeto com curva e proveniências faz round-trip', () {
      final entradas = EntradasProjeto(
        uccPercentual: 30.5,
        upmpPercentual: 18,
        densidadeAparenteGcm3: 1.12,
        profundidadeRadicularCm: 50,
        fracaoDisponivel: 0.6,
        etcAdotadaMmDia: 7,
        precipitacaoMmDia: 3,
        origemChuva: OrigemChuva.efetiva,
        desnivelLongitudinalM: 1,
        baseLongitudinalM: 200,
        orientacaoSulco: 'norte-sul',
        provenienciaGeometria: ProvenienciaDado.medido,
        dimensionarComprimentoCriddle: true,
        origens: const {
          'uccPercentual': ProvenienciaDado.informado,
          'kc': ProvenienciaDado.ilustrativo,
        },
        curvaInfiltracao: CurvaInfiltracao(
          tipo: TipoCurvaInfiltracao.acumulada,
          base: BaseInfiltracao.milimetros,
          coeficiente: 2.83,
          expoente: 0.554,
          proveniencia: ProvenienciaDado.informado,
        ),
      );
      final volta = EntradasProjeto.fromMap(entradas.toMap());
      expect(volta.uccPercentual, 30.5);
      expect(volta.upmpPercentual, 18);
      expect(volta.origemChuva, OrigemChuva.efetiva);
      expect(volta.provenienciaGeometria, ProvenienciaDado.medido);
      expect(volta.dimensionarComprimentoCriddle, isTrue);
      expect(volta.origens['uccPercentual'], ProvenienciaDado.informado);
      expect(volta.origens['kc'], ProvenienciaDado.ilustrativo);
      expect(volta.curvaInfiltracao!.coeficiente, 2.83);
      expect(volta.curvaInfiltracao!.expoente, 0.554);
    });

    test('indicadores de balanço aceitam chaves legadas em camelCase', () {
      final indicadores = IndicadoresBalancoSulco.fromMap({
        'eficienciaAplicacaoSlidePercentual': 50.0,
        'eficienciaAplicacaoIntegralPercentual': 45.0,
        'perdaPercolacaoIntegralPercentual': 5.0,
        'perdaEscoamentoIntegralPercentual': 50.0,
        'laminaInfiltradaMm': 30.0,
        'laminaUtilMm': 25.0,
        'laminaPercoladaMm': 5.0,
        'laminaEscoadaMm': 30.0,
        'deficitMm': 2.0,
      });
      expect(indicadores.eficienciaAplicacaoSlidePercentual, 50);
      expect(indicadores.laminaMediaInfiltradaMm, 30);
      expect(indicadores.perdaPercolacaoSlidePercentual, isNull);
    });
  });
}
