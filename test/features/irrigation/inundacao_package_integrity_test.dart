// Integridade da documentação e dos dados de referência da irrigação por
// inundação em docs/Pacote_Inundacao, docs/documentação_sistema/formulas e
// docs/materiais_origem, bem como sua consistência com TabelasReferencia.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:irrigasim/features/irrigacao_inundacao/content/resumo_inundacao_aula8.dart';
import 'package:irrigasim/features/irrigacao_inundacao/services/tabelas_referencia_inundacao.dart';
import 'package:irrigasim/shared/irrigacao/models/validacao_superficie.dart';

void main() {
  const formulasPath =
      'docs/documentação_sistema/formulas/formulas_inundacao.md';
  const materiaisOrigem = <String>[
    'docs/materiais_origem/Aula 8 - Irrigação por Inundação.pdf',
    'docs/materiais_origem/Projeto Inundação intermitente - Dimensionamento exemplo.xlsx',
    'docs/materiais_origem/Projeto Inundação permanente - Dimensionamento exemplo.xlsx',
  ];

  group('arquivos de documentação e materiais de origem', () {
    test('fórmulas e materiais de origem existem e não estão vazios', () {
      for (final path in [formulasPath, ...materiaisOrigem]) {
        final file = File(path);
        expect(file.existsSync(), isTrue, reason: 'Ausente: $path');
        expect(file.lengthSync(), greaterThan(0), reason: 'Vazio: $path');
      }
    });

    test(
      'resumo de inundação contém seções principais e referências da Aula 8',
      () {
        final resumo = resumoInundacaoAula8;
        for (final trecho in [
          'Aula 8 — Irrigação por Inundação',
          'I(t) = k t^a + VIB t',
          'Q0max = [Vmax^(13/3) n² L / 3600]^(3/7)',
          'TR = DTA f Z / ETc',
          '0,872889',
          '22,029325',
          '58,244903',
          '166,576 L/s',
          '32,944 L/s',
        ]) {
          expect(resumo, contains(trecho));
        }
      },
    );

    test('documento de fórmulas de inundação contém equações essenciais', () {
      final formulas = File(formulasPath).readAsStringSync();
      for (final trecho in [
        'Henderson (1965)',
        r'Z < \frac{2}{3} L_m',
        'Q_{0max}',
        r'\sigma_z',
      ]) {
        expect(formulas, contains(trecho));
      }
    });
  });

  group('integridade de TabelasReferencia', () {
    const tabelas = TabelasReferencia();

    test('guia de área por solo (p. 16) cobre as quatro texturas', () {
      expect(TabelasReferencia.guiaSolo.length, 4);
      expect(tabelas.areaSugerida('arenoso', 10), closeTo(0.01, 1e-9));
      expect(tabelas.areaSugerida('franco-arenoso', 10), closeTo(0.02, 1e-9));
      expect(tabelas.areaSugerida('franco-argiloso', 10), closeTo(0.03, 1e-9));
      expect(tabelas.areaSugerida('argiloso', 10), closeTo(0.04, 1e-9));
    });

    test(
      'tabela de Booher (p. 38) tem grade 7×7 e marca células suspeitas',
      () {
        expect(TabelasReferencia.diametrosCm.length, 7);
        expect(TabelasReferencia.cargasCm.length, 7);
        expect(TabelasReferencia.valoresLs.length, 7);
        for (final linha in TabelasReferencia.valoresLs) {
          expect(linha.length, 7);
        }

        for (final (d, c) in celulasBooherSuspeitas) {
          final celula = tabelas.booher(d, c);
          expect(celula, isNotNull);
          expect(celula!.sobRevisao, isTrue);
          expect(celula.status, StatusValidacao.dadoFonteSuspeito);
          expect(tabelas.sugestao(d, c), isNull);
        }
      },
    );

    test('predefinições da Aula 8 refletem os dados documentados (pp. 63, 73 e 84)', () {
      const p63 = TabelasReferencia.intermitenteAula8;
      expect(p63.k, 0.0035);
      expect(p63.a, 0.47);
      expect(p63.vibMMin, 0.00011);
      expect(p63.kTerceira, 0.0034);
      expect(p63.aTerceira, 0.45);
      expect(p63.vibTerceiraMMin, 0.0001);
      expect(p63.comprimentoM, 200);
      expect(p63.larguraAreaM, 400);
      expect(p63.irnMm, 56);
      expect(p63.vmaxMMin, 8);

      const p73 = TabelasReferencia.continuaAula8;
      expect(p73.areaHa, 20);
      expect(p73.dtaMmCm, 2);
      expect(p73.porosidade, 0.5);
      expect(p73.zCm, 50);
      expect(p73.k0MmDia, 7);
      expect(p73.etMmDia, 7.2);
      expect(p73.laminaMm, 150);
      expect(p73.f, 0.5);

      const p84 = TabelasReferencia.arrozAula8;
      expect(p84.dsGcm3, 1.25);
      expect(p84.dpGcm3, 2.65);
      expect(p84.pciM, 0.60);
      expect(p84.alturaLaminaM, 0.07);
      expect(p84.ksatMDia, 0.0006);
      expect(p84.evaporacaoMmDia, 8);
      expect(p84.periodoDias, 100);
      expect(p84.produtividadeSacosHa, 435.6);
    });
  });
}
