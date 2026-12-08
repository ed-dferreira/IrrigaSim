import 'dart:math' as math;

import 'faixa_resultado.dart';

class EstacaFaixa {
  final double xM, avancoMin;
  final double? recessaoMin;
  const EstacaFaixa(this.xM, this.avancoMin, {this.recessaoMin});

  Map<String, dynamic> toMap() => {
    'xM': xM,
    'avancoMin': avancoMin,
    'recessaoMin': recessaoMin,
  };
  factory EstacaFaixa.fromMap(Map<String, dynamic> map) => EstacaFaixa(
    (map['xM'] as num).toDouble(),
    (map['avancoMin'] as num).toDouble(),
    recessaoMin: (map['recessaoMin'] as num?)?.toDouble(),
  );
}

class PontoTerrenoFaixa {
  final double xM, cotaM;
  const PontoTerrenoFaixa(this.xM, this.cotaM);
  Map<String, double> toMap() => {'xM': xM, 'cotaM': cotaM};
  factory PontoTerrenoFaixa.fromMap(Map<String, dynamic> map) =>
      PontoTerrenoFaixa(
        (map['xM'] as num).toDouble(),
        (map['cotaM'] as num).toDouble(),
      );
}

class AvancoMedidoFaixa {
  final List<EstacaFaixa> stakes;
  final double p, r, rmseMin;
  const AvancoMedidoFaixa(this.stakes, this.p, this.r, this.rmseMin);

  double arrival(double x) {
    if (x < 0 || x > stakes.last.xM) {
      throw const ExcecaoModeloFaixa(
        StatusValidacao.foraDoDominio,
        'Extrapolação de ensaio fora das estacas.',
        pagina: 'pp. 45, 57–62',
      );
    }
    if (x == 0) return 0;
    return math.pow(x / p, 1 / r).toDouble();
  }
}
