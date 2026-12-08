import 'package:flutter_test/flutter_test.dart';
import 'package:irrigasim/features/irrigacao_sulcos/models/tipo_sulco_info.dart';
import 'package:irrigasim/features/irrigacao_sulcos/viewmodels/controlador_parametros_sulco.dart';

void main() {
  for (final tipo in TipoSulco.values) {
    test('probe $tipo', () async {
      final c = ControladorParametrosSulco();
      c.definirTipoSulco(tipo);
      await c.executarSimulacao();
      // ignore: avoid_print
      print('$tipo erro=${c.state.erro}');
      if (c.state.resultado != null) {
        final r = c.state.resultado!;
        // ignore: avoid_print
        print(
          '  Ea=${r.eficiencia.toStringAsFixed(2)} Lm=${r.laminaAplicadaMediaMm?.toStringAsFixed(2)} '
          'Pp=${r.perdaPercolacao.toStringAsFixed(2)} Pe=${r.perdaEscoamento.toStringAsFixed(2)} '
          'Ta=${r.tempoAvanco.toStringAsFixed(2)}',
        );
      }
    });
  }
}
