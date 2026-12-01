import 'package:flutter_test/flutter_test.dart';
import 'package:irrigasim/features/irrigacao_faixas/models/faixa_medicoes.dart';
import 'package:irrigasim/features/irrigacao_faixas/models/faixa_projeto.dart';
import 'package:irrigasim/features/irrigacao_faixas/models/faixa_resultado.dart';
import 'package:irrigasim/features/cenarios/services/faixa_csv.dart';
import 'package:irrigasim/features/irrigacao_faixas/services/faixa_ensaio_campo.dart';

void main() {
  const trial = EnsaioCampoFaixa();
  const stakes = [
    EstacaFaixa(0, 0, recessaoMin: 80),
    EstacaFaixa(20, 10, recessaoMin: 85),
    EstacaFaixa(40, 20, recessaoMin: 90),
    EstacaFaixa(60, 30, recessaoMin: 95),
  ];
  test('ajuste de campo não extrapola e preserva pontos', () {
    final curve = trial.ajustar(stakes);
    expect(curve.r, closeTo(1, 1e-8));
    expect(curve.rmseMin, closeTo(0, 1e-8));
    expect(curve.arrival(40), closeTo(20, 1e-8));
    expect(() => curve.arrival(70), throwsFormatException);
    expect(curve.stakes.length, 4);
  });
  test('ensaio sem corte não anuncia Ea, mas fornece perfil medido', () {
    final project = ProjetoFaixa.ilustrativo.copyWith(comprimentoM: 60);
    final result = trial.avaliar(project, stakes);
    expect(result.ea, isNull);
    expect(result.perfil.length, 401);
    final at15 = result.perfil.firstWhere(
      (point) => (point.xM - 15).abs() < 1e-8,
    );
    expect(at15.recessaoMin, closeTo(83.75, 1e-8));
    expect(at15.avancoMin, closeTo(7.5, 1e-8));
    final withCut = trial.avaliar(project, stakes, cutoffMin: 30);
    expect(
      result.avisos.map((n) => n.status),
      contains(StatusValidacao.avisoOrientativo),
    );
    expect(withCut.entradaM3M, greaterThan(0));
    expect(withCut.deficitM3M, greaterThan(0));
    expect(
      withCut.utilM3M! + withCut.percoladoM3M! + withCut.escoadoM3M!,
      closeTo(withCut.entradaM3M!, 1e-8),
    );
  });

  test('avisos do ensaio carregam código canônico e página', () {
    final project = ProjetoFaixa.ilustrativo.copyWith(comprimentoM: 60);
    final semRecessao = trial.avaliar(project, const [
      EstacaFaixa(0, 0),
      EstacaFaixa(20, 10),
      EstacaFaixa(40, 20),
      EstacaFaixa(60, 30),
    ]);
    expect(semRecessao.status, StatusValidacao.avisoOrientativo);
    final csv = csvEnsaioFaixa(project, semRecessao);
    expect(csv, contains('status;aviso_orientativo;'));
    expect(csv, contains('[aviso_orientativo]'));
    expect(
      semRecessao.avisos.any(
        (n) => n.status == StatusValidacao.avisoOrientativo && n.pagina != null,
      ),
      isTrue,
    );

    final completo = trial.avaliar(project, const [
      EstacaFaixa(0, 0, recessaoMin: 80),
      EstacaFaixa(20, 10, recessaoMin: 85),
      EstacaFaixa(40, 20, recessaoMin: 90),
      EstacaFaixa(60, 30, recessaoMin: 95),
    ], cutoffMin: 30);
    expect(completo.avisos, isEmpty);
    expect(completo.status, StatusValidacao.validoNoModelo);

    expect(
      () => trial.avaliar(project, const [
        EstacaFaixa(0, 0, recessaoMin: 80),
        EstacaFaixa(20, 10, recessaoMin: 85),
        EstacaFaixa(40, 20, recessaoMin: 90),
      ]),
      throwsA(
        isA<ExcecaoModeloFaixa>().having(
          (e) => e.status,
          'status',
          StatusValidacao.entradaInvalida,
        ),
      ),
    );
  });

  test(
    'estacas fora de 10–30 m geram aviso orientativo sem descartar o ensaio',
    () {
      final project = ProjetoFaixa.ilustrativo.copyWith(comprimentoM: 80);
      final result = trial.avaliar(project, const [
        EstacaFaixa(0, 0),
        EstacaFaixa(40, 20),
        EstacaFaixa(80, 40),
      ]);
      expect(result.avanco.stakes, hasLength(3));
      expect(
        result.avisos.any((notice) => notice.mensagem.contains('10–30 m')),
        isTrue,
      );
    },
  );
}
