import 'package:flutter_test/flutter_test.dart';
import 'package:irrigasim/features/irrigacao_sulcos/models/tipo_sulco_info.dart';
import 'package:irrigasim/features/irrigacao_sulcos/viewmodels/controlador_parametros_sulco.dart';

void main() {
  for (final tipo in TipoSulco.values) {
    test('preset $tipo', () {
      final c = ControladorParametrosSulco();
      c.definirTipoSulco(tipo);
      // ignore: avoid_print
      print('$tipo lamina=${c.state.laminaRequerida} irn=${c.state.laminaRequeridaResultado?.irnMm} '
          'comp=${c.state.comprimento} esp=${c.state.larguraOuEspacamento} Q=${c.state.vazao} '
          'To=${c.state.tempoAplicacao} ta=${c.state.tempoAvancoFinalMin}');
    });
  }
}
