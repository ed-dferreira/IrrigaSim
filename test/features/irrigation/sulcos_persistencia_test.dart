// Persistência do projeto de sulcos: diferente de faixas e inundação, o
// método guarda as entradas agronômicas versionadas, as medições de campo e
// o balanço integral. Estes testes garantem que nada disso se perde ao
// salvar, exportar, reabrir o app ou recarregar o assistente.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:irrigasim/app/codecs.dart';
import 'package:irrigasim/features/cenarios/models/cenario_salvo.dart';
import 'package:irrigasim/features/cenarios/persistence/local_scenario_store.dart';
import 'package:irrigasim/features/cenarios/services/project_store.dart';
import 'package:irrigasim/features/irrigacao_sulcos/models/curva_infiltracao.dart';
import 'package:irrigasim/features/irrigacao_sulcos/models/ensaios_sulco.dart';
import 'package:irrigasim/features/irrigacao_sulcos/models/entradas_projeto.dart';
import 'package:irrigasim/features/irrigacao_sulcos/models/indicadores_balanco.dart';
import 'package:irrigasim/features/irrigacao_sulcos/models/medicoes_campo.dart';
import 'package:irrigasim/features/irrigacao_sulcos/models/proveniencia_dado.dart';
import 'package:irrigasim/features/irrigacao_sulcos/models/tipo_sulco_info.dart';
import 'package:irrigasim/features/irrigacao_sulcos/viewmodels/controlador_parametros_sulco.dart';
import 'package:irrigasim/shared/irrigacao/models/irrigation_parameters.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Projeto com curva digitada, solo do caso milho e avanço estimado.
ControladorParametrosSulco _controladorComCurvaDigitada() {
  final controller = ControladorParametrosSulco();
  controller.definirTipoSulco(TipoSulco.sulcos_comuns);
  controller.definirOrigemCurvaInfiltracao(
    OrigemCurvaInfiltracao.equacaoAcumuladaInformada,
  );
  controller.configurarCurvaInfiltracao(
    tipo: TipoCurvaInfiltracao.acumulada,
    base: BaseInfiltracao.milimetros,
  );
  for (final (campo, valor) in const [
    ('comprimento', '200'),
    ('larguraOuEspacamento', '0,9'),
    ('desnivelM', '1'),
    ('distanciaHorizontalM', '200'),
    ('vazao', '1'),
    ('tempoAplicacao', '130'),
    ('evapotranspiracaoMmDia', '4'),
    ('precipitacaoEfetivaMmDia', '1'),
    ('uccPercentual', '30,5'),
    ('upmpPercentual', '18'),
    ('densidadeAparenteGcm3', '1,12'),
    ('profundidadeRaizesCm', '50'),
    ('fracaoAguaDisponivel', '0,6'),
    ('k', '2,83'),
    ('a', '0,554'),
  ]) {
    controller.atualizarCampo(campo: campo, valor: valor);
  }
  return controller;
}

/// Projeto com avanço e infiltração medidos em campo.
ControladorParametrosSulco _controladorComEnsaiosDeCampo() {
  final controller = ControladorParametrosSulco();
  controller.definirTipoSulco(TipoSulco.sulcos_comuns);
  controller.atualizarCampo(campo: 'comprimento', valor: '200');
  controller.definirOrigemAvanco(OrigemAvanco.ensaio);
  controller.atualizarCampo(campo: 'vazaoEnsaioAvancoLs', valor: '1');
  controller.definirCondicoesEnsaioAvanco(
    'Solo médio, seção em V e mesma orientação do projeto',
  );
  controller.definirMetodoCurvaAvanco(MetodoAjusteAvanco.minimosQuadrados);
  controller.definirPontosEnsaioAvanco(const [
    PontoEnsaioAvanco(distanciaM: 0, tempoMin: 0),
    PontoEnsaioAvanco(distanciaM: 50, tempoMin: 20),
    PontoEnsaioAvanco(distanciaM: 100, tempoMin: 43),
    PontoEnsaioAvanco(distanciaM: 200, tempoMin: 95),
  ]);
  controller.definirOrigemCurvaInfiltracao(
    OrigemCurvaInfiltracao.ensaioEntradaSaida,
  );
  controller.definirMedicoesEntradaSaida(const [
    MedicaoEntradaSaida(tempoMin: 10, vazaoEntradaLs: 1, vazaoSaidaLs: .5),
    MedicaoEntradaSaida(tempoMin: 20, vazaoEntradaLs: 1, vazaoSaidaLs: .6),
    MedicaoEntradaSaida(tempoMin: 30, vazaoEntradaLs: 1, vazaoSaidaLs: .7),
  ]);
  return controller;
}

CenarioSalvo _cenario(String id, ControladorParametrosSulco controller) =>
    CenarioSalvo(
      id: id,
      nome: 'Sulco de teste',
      metodo: MetodoIrrigacao.sulco,
      parametros: controller.state.paraParametrosIrrigacao(),
      resultado: controller.state.resultado!,
      dataCriacao: DateTime.utc(2026, 1, 2, 8),
      dataModificacao: DateTime.utc(2026, 1, 2, 8),
    );

void main() {
  setUpAll(registrarCodecs);

  test('curva digitada, solo e geometria atravessam o CenarioSalvo', () async {
    final controller = _controladorComCurvaDigitada();
    await controller.executarSimulacao();
    expect(controller.state.erro, isNull);
    expect(controller.state.resultado, isNotNull);

    final original = _cenario('digitado', controller);
    final loaded = CenarioSalvo.fromMap(original.toMap(), id: 'digitado');
    final entradas = loaded.parametros.entradasProjeto!;

    expect(entradas.versao, 1);
    expect(entradas.uccPercentual, closeTo(30.5, 1e-12));
    expect(entradas.upmpPercentual, closeTo(18, 1e-12));
    expect(entradas.densidadeAparenteGcm3, closeTo(1.12, 1e-12));
    expect(entradas.profundidadeRadicularCm, closeTo(50, 1e-12));
    expect(entradas.fracaoDisponivel, closeTo(0.6, 1e-12));
    expect(entradas.etcAdotadaMmDia, closeTo(4, 1e-12));
    expect(entradas.precipitacaoMmDia, closeTo(1, 1e-12));

    final curva = entradas.curvaInfiltracao!;
    expect(curva.tipo, TipoCurvaInfiltracao.acumulada);
    expect(curva.base, BaseInfiltracao.milimetros);
    expect(curva.coeficiente, closeTo(2.83, 1e-12));
    expect(curva.expoente, closeTo(0.554, 1e-12));
    expect(curva.proveniencia, ProvenienciaDado.informado);

    expect(loaded.parametros.tipoSulco, TipoSulco.sulcos_comuns.name);
    expect(loaded.parametros.comprimento, closeTo(200, 1e-12));
    expect(loaded.parametros.declividade, closeTo(0.005, 1e-12));
    expect(loaded.metodo, MetodoIrrigacao.sulco);
    // O balanço integral de sulcos é anexo do resultado, não só métrica solta.
    expect(loaded.resultado.balancoSulco, isNotNull);
    expect(
      loaded.resultado.balancoSulco!.eficienciaAplicacaoIntegralPercentual,
      closeTo(
        original.resultado.balancoSulco!
            .eficienciaAplicacaoIntegralPercentual,
        1e-9,
      ),
    );

    // Recarregar no assistente reproduz os mesmos parâmetros de cálculo.
    final recarregado = ControladorParametrosSulco()
      ..carregarDeParametros(loaded.parametros);
    expect(recarregado.state.uccPercentual, closeTo(30.5, 1e-9));
    expect(recarregado.state.curvaInfiltracaoSulco?.coeficiente, 2.83);
    expect(
      recarregado.state.origemCurvaInfiltracao,
      OrigemCurvaInfiltracao.equacaoAcumuladaInformada,
    );
    expect(
      recarregado.state.paraParametrosIrrigacao().k,
      closeTo(2.83, 1e-12),
    );
  });

  test('medições de avanço, entrada/saída e balanço sobrevivem', () async {
    final controller = _controladorComEnsaiosDeCampo();
    await controller.executarSimulacao();
    expect(controller.state.erro, isNull);
    final originalResult = controller.state.resultado!;
    expect(originalResult.balancoSulco, isNotNull);
    expect(originalResult.extrapolouAvanco, isFalse);
    expect(originalResult.origemCurvaInfiltracao, 'ensaioEntradaSaida');

    final originalParams = controller.state.paraParametrosIrrigacao();
    final original = _cenario('medido', controller);
    final loaded = CenarioSalvo.fromMap(original.toMap(), id: 'medido');
    final params = loaded.parametros;

    expect(params.usarEnsaioAvanco, isTrue);
    expect(params.metodoCurvaAvancoResolvido, MetodoAjusteAvanco.minimosQuadrados);
    expect(params.medicoesAvancoResolvidas, hasLength(4));
    expect(params.medicoesAvancoResolvidas.last.distanciaM, closeTo(200, 1e-9));
    expect(params.medicoesAvancoResolvidas.last.tempoMin, closeTo(95, 1e-9));
    expect(params.vazaoEnsaioAvancoLs, closeTo(1, 1e-12));
    expect(params.condicoesEnsaioAvanco, contains('seção em V'));

    expect(
      params.origemCurvaInfiltracaoResolvida,
      OrigemCurvaInfiltracao.ensaioEntradaSaida,
    );
    expect(params.medicoesEntradaSaidaResolvidas, hasLength(3));
    expect(
      params.medicoesEntradaSaidaResolvidas.first.vazaoSaidaLs,
      closeTo(.5, 1e-12),
    );
    expect(
      loaded.resultado.perfilLongitudinal,
      hasLength(originalResult.perfilLongitudinal.length),
    );
    expect(
      loaded.resultado.balancoSulco!.laminaMediaInfiltradaMm,
      closeTo(originalResult.balancoSulco!.laminaMediaInfiltradaMm, 1e-9),
    );

    // O assistente recarregado mantém o ensaio e volta a calcular o mesmo
    // resultado — sem cair na curva estimada.
    final recarregado = ControladorParametrosSulco()
      ..carregarDeParametros(params);
    expect(recarregado.state.origemAvanco, OrigemAvanco.ensaio);
    expect(recarregado.state.pontosEnsaioAvanco, hasLength(4));
    expect(
      recarregado.state.metodoCurvaAvanco,
      MetodoAjusteAvanco.minimosQuadrados,
    );
    expect(
      recarregado.state.origemCurvaInfiltracao,
      OrigemCurvaInfiltracao.ensaioEntradaSaida,
    );
    expect(recarregado.state.medicoesEntradaSaida, hasLength(3));

    await recarregado.executarSimulacao();
    expect(recarregado.state.erro, isNull);
    expect(
      recarregado.state.resultado!.eficiencia,
      closeTo(originalResult.eficiencia, 1e-9),
    );
    expect(
      recarregado.state.resultado!.balancoSulco!
          .eficienciaAplicacaoIntegralPercentual,
      closeTo(
        originalResult.balancoSulco!.eficienciaAplicacaoIntegralPercentual,
        1e-9,
      ),
    );
    // O estado serializado do projeto confirma que os ensaios não foram
    // substituídos por defaults ao recarregar.
    expect(
      recarregado.state.paraParametrosIrrigacao().medicoesAvanco.length,
      originalParams.medicoesAvanco.length,
    );
  });

  test('cenário de sulcos sobrevive a fechar e reabrir o banco', () async {
    SharedPreferences.setMockInitialValues({});
    sqfliteFfiInit();
    final diretorio = await Directory.systemTemp.createTemp('sulcos_db_test');
    addTearDown(() async {
      try {
        await diretorio.delete(recursive: true);
      } catch (_) {}
    });
    final arquivo = p.join(diretorio.path, 'sulcos_test.db');
    LocalScenarioStore conectar() => LocalScenarioStore(
      abrirBanco: () => databaseFactoryFfi.openDatabase(arquivo),
    );

    final controller = _controladorComEnsaiosDeCampo();
    await controller.executarSimulacao();
    final original = _cenario('persistido', controller);

    final primeiro = conectar();
    addTearDown(primeiro.dispose);
    await primeiro.salvar(original);

    // Nova instância = app reaberto: lê do SQLite, não da memória.
    final reaberto = conectar();
    addTearDown(reaberto.dispose);
    final lidos = await reaberto.listar();
    expect(lidos, hasLength(1));
    final carregado = lidos.single;
    expect(carregado.id, 'persistido');
    expect(carregado.metodo, MetodoIrrigacao.sulco);
    expect(carregado.parametros.medicoesAvancoResolvidas, hasLength(4));
    expect(carregado.parametros.medicoesEntradaSaidaResolvidas, hasLength(3));
    expect(carregado.resultado.balancoSulco, isNotNull);
    expect(
      carregado.resultado.eficiencia,
      closeTo(original.resultado.eficiencia, 1e-9),
    );
    expect(
      carregado.resultado.balancoSulco!.perdaEscoamentoIntegralPercentual,
      closeTo(
        original.resultado.balancoSulco!.perdaEscoamentoIntegralPercentual,
        1e-9,
      ),
    );

    // Exportar o JSON do mesmo cenário mantém o contrato versionado e o
    // balanço de sulcos no anexo de resultado.
    final store = ProjectStore(
      listar: reaberto.listar,
      salvar: reaberto.salvar,
      buscarPorId: reaberto.buscarPorId,
      excluir: reaberto.excluir,
    );
    final json = await store.exportarJson(carregado);
    expect(json['metodo'], 'sulco');
    expect(json['entradas_projeto_sulco'], isA<Map>());
    final params = json['parametros'] as Map<String, dynamic>;
    expect(params['medicoes_avanco'], hasLength(4));
    expect(params['medicoes_entrada_saida'], hasLength(3));
    expect(params['origem_curva_infiltracao'], 'ensaioEntradaSaida');
    final resultado = json['resultado'] as Map<String, dynamic>;
    expect(resultado['indicadores_balanco_sulco'], isA<Map>());
    expect(resultado['resultado_completo'], isA<Map>());
  });
}
