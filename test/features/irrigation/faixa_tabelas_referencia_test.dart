import 'package:flutter_test/flutter_test.dart';
import 'package:irrigasim/features/irrigacao_faixas/models/faixa_resultado.dart';
import 'package:irrigasim/shared/irrigacao/models/irrigation_parameters.dart';
import 'package:irrigasim/features/irrigacao_faixas/services/faixa_tabelas_referencia.dart';

void main() {
  const tables = TabelasReferenciaFaixa();
  test('limite compartilhado Marr apresenta duas sugestões sem infiltração inventada', () {
    expect(tables.sugestoesMarr(TexturaSolo.fina, .6).length, 2);
    expect(tables.sugestoesMarr(TexturaSolo.grossa, .6), isEmpty);
  });
  test('células Booher impressas suspeitas não são usadas automaticamente', () {
    expect(tables.booher(12.5, 10)!.impressoLs, 1.03);
    expect(tables.booher(25, 15)!.revisaoPendente, isTrue);
    expect(tables.booher(35, 15)!.propostoLs, 99.1);
    expect(tables.booher(15, 10)!.revisaoPendente, isFalse);
    expect(tables.booher(16, 10), isNull);
  });

  test(
    'três células suspeitas carregam dado_fonte_suspeito e nunca são sugestão',
    () {
      final suspeitas = [
        tables.booher(12.5, 10)!,
        tables.booher(25, 15)!,
        tables.booher(35, 15)!,
      ];
      for (final cell in suspeitas) {
        expect(cell.status, StatusValidacao.dadoFonteSuspeito);
        expect(cell.status.codigo, 'dado_fonte_suspeito');
        expect(tables.sugestao(cell.diametroCm, cell.cargaCm), isNull);
      }
      // Nenhuma das 49 células é suspeita fora das três conhecidas.
      for (final d in TabelasReferenciaFaixa.diametrosCm) {
        for (final c in TabelasReferenciaFaixa.cargasCm) {
          final cell = tables.booher(d, c)!;
          final suspeita = cell.status == StatusValidacao.dadoFonteSuspeito;
          expect(suspeita, cell.revisaoPendente);
          expect(tables.sugestao(d, c) == null, suspeita);
        }
      }
      expect(tables.sugestao(15, 10), isNotNull);
      expect(tables.sugestao(16, 10), isNull);
      // Marr é orientativa, nunca coeficiente de infiltração.
      expect(
        tables.sugestoesMarr(TexturaSolo.fina, .6).first.status,
        StatusValidacao.avisoOrientativo,
      );
    },
  );
}
