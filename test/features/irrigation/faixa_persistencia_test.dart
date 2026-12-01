import 'package:flutter_test/flutter_test.dart';
import 'package:irrigasim/features/cenarios/models/cenario_salvo.dart';
import 'package:irrigasim/features/irrigacao_faixas/models/faixa_numerico.dart';
import 'package:irrigasim/features/irrigacao_faixas/models/faixa_agronomia.dart';
import 'package:irrigasim/features/irrigacao_faixas/models/faixa_projeto.dart';
import 'package:irrigasim/features/irrigacao_faixas/models/faixa_resultado.dart';
import 'package:irrigasim/shared/irrigacao/models/irrigation_parameters.dart';
import 'package:irrigasim/features/irrigacao_faixas/services/executar_simulacao_faixa.dart';
import 'package:irrigasim/app/codecs.dart';

void main() {
  setUpAll(registrarCodecs);

  const project = ProjetoFaixa.ilustrativo;
  final params = project.toCompatParameters();
  final result = const SimuladorFaixas()(params);
  CenarioSalvo scenario(MetodoIrrigacao method) => CenarioSalvo(
    id: 'x',
    nome: 'Teste',
    metodo: method,
    parametros: params,
    resultado: result,
    dataCriacao: DateTime(2020),
    dataModificacao: DateTime(2020),
  );

  test('projeto tipado e perfil de resultados atravessam o cenário', () {
    final loaded = CenarioSalvo.fromMap(
      scenario(MetodoIrrigacao.faixa).toMap(),
    );
    expect(loaded.parametros.projetoFaixa!.versao, ProjetoFaixa.versaoAtual);
    expect(
      loaded.parametros.projetoFaixa!.vazaoUnitariaLsM,
      project.vazaoUnitariaLsM,
    );
    expect(
      loaded.resultado.resultadoFaixa!.volumeEntradaTotalM3,
      closeTo(result.resultadoFaixa!.volumeEntradaTotalM3, 1e-7),
    );
  });

  test('dados adicionais da cultura de faixa persistem no projeto', () {
    final projectWithCrop = project.copyWith(
      cultura: 'Milho',
      agronomia: const AgronomiaFaixa(
        kc: 1.2,
        espacamentoFileirasM: .8,
        espacamentoPlantasM: .2,
        profundidadeRaizesCm: 100,
        fracaoAguaDisponivel: .55,
      ),
    );
    final loaded = ProjetoFaixa.fromMap(projectWithCrop.toMap());
    expect(loaded.cultura, 'Milho');
    expect(loaded.agronomia?.kc, 1.2);
    expect(loaded.agronomia?.espacamentoFileirasM, .8);
    expect(loaded.agronomia?.espacamentoPlantasM, .2);
    expect(loaded.agronomia?.profundidadeRaizesCm, 100);
    expect(loaded.agronomia?.fracaoAguaDisponivel, .55);
  });

  test(
    'contrato versionado preserva revisão de alternativas e janela de água',
    () {
      final changed = project.copyWith(
        diasFornecimento: [1, 3, 5],
        periodoDias: 7,
        janelaFornecimentoHorasDia: 8,
        alternativas: [
          const RegistroAlternativaFaixa(
            comprimentoM: 400,
            vazaoLsM: 2.5,
            motivoRejeicao: 'Oferta insuficiente',
          ),
        ],
      );
      final loaded = ProjetoFaixa.fromMap(changed.toMap());
      expect(loaded.diasFornecimento, [1, 3, 5]);
      expect(loaded.alternativas.single.motivoRejeicao, 'Oferta insuficiente');
      expect(loaded.versao, ProjetoFaixa.versaoAtual);
    },
  );

  test(
    'faixa legada interpreta q0 e W sem novos defaults ou converter tempo',
    () {
      final saved = scenario(MetodoIrrigacao.faixa).toMap();
      final map = saved['parametros'] as Map<String, dynamic>;
      map.remove('projetoFaixa');
      map['larguraOuEspacamento'] = 50;
      map['vazao'] = 1.8;
      map['sigmaZ'] = .66;
      map['tempoAplicacao'] = 130;
      final restored = CenarioSalvo.fromMap(saved).parametros.projetoFaixa!;
      expect(restored.legado, isTrue);
      expect(restored.versao, 0);
      expect(restored.larguraM, 50);
      expect(restored.vazaoUnitariaLsM, 1.8);
      expect(restored.rInicial, .66);
      expect(restored.tempoAplicacaoLegadoMin, 130);
      expect(restored.alturaDiqueM, isNull);
    },
  );

  test('outros métodos não recebem contrato de faixas na leitura', () {
    for (final method in [MetodoIrrigacao.sulco, MetodoIrrigacao.inundacao]) {
      final saved = scenario(method).toMap();
      final loaded = CenarioSalvo.fromMap(saved);
      expect(loaded.parametros.projetoFaixa, isNull);
      expect(loaded.parametros.vazao, params.vazao);
      expect(loaded.parametros.tempoAplicacao, params.tempoAplicacao);
    }
  });

  test('grupo numérico atravessa o cenário; registro antigo usa defaults', () {
    expect(project.nSegmentos, ProjetoFaixa.nSegmentosPadrao);
    expect(project.numerico.toleranciaPasso, 1e-10);
    expect(project.numerico.toleranciaResiduo, 1e-12);
    expect(project.numerico.maxIteracoes, 250);
    expect(project.numerico.versaoExpoentesRecessao, 'p43');
    expect(
      project.numerico.metodoIntegracao,
      ConfiguracaoNumericaFaixa.metodoIntegracaoPadrao,
    );
    final withSegments = project.copyWith(
      numerico: const ConfiguracaoNumericaFaixa(nSegmentos: 1000),
    );
    final reloaded = ProjetoFaixa.fromMap(withSegments.toMap());
    expect(reloaded.nSegmentos, 1000);
    expect(reloaded.numerico.toleranciaPasso, 1e-10);
    // Mapa do grupo serializado como campo próprio do projeto.
    final saved = scenario(MetodoIrrigacao.faixa).toMap();
    final parametros = saved['parametros'] as Map<String, dynamic>;
    final projeto = Map<String, dynamic>.from(
      parametros['projetoFaixa'] as Map,
    );
    final numericoSalvo = Map<String, dynamic>.from(projeto['numerico'] as Map);
    expect(numericoSalvo['nSegmentos'], ProjetoFaixa.nSegmentosPadrao);
    expect(numericoSalvo['versaoExpoentesRecessao'], 'p43');
    // Registro legado sem o grupo lê os defaults explícitos.
    projeto.remove('numerico');
    parametros['projetoFaixa'] = projeto;
    final legado = CenarioSalvo.fromMap(saved).parametros.projetoFaixa!;
    expect(legado.nSegmentos, ProjetoFaixa.nSegmentosPadrao);
    expect(legado.numerico.maxIteracoes, 250);
    // Chave plana antiga (nSegmentos na raiz) continua sendo aceita.
    expect(ProjetoFaixa.fromMap(const {'nSegmentos': 1000}).nSegmentos, 1000);
  });

  test(
    'resultado legado (status de enum e avisos em texto) abre com defaults',
    () {
      final atual = ResultadoFaixa.fromMap(result.resultadoFaixa!.toMap());
      expect(atual.status.codigo, result.resultadoFaixa!.status.codigo);
      expect(atual.numerico.nSegmentos, ProjetoFaixa.nSegmentosPadrao);
      expect(
        atual.avisos.first.codigo,
        result.resultadoFaixa!.avisos.first.codigo,
      );

      // Formato antigo: status em camelCase e avisos como lista de strings.
      final legado = ResultadoFaixa.fromMap(
        {
            ...result.resultadoFaixa!.toMap(),
            'status': 'geometriaIncompativel',
            'avisos': ['Profundidade na entrada excede a altura do dique.'],
          }
          ..remove('numerico')
          ..remove('situacao'),
      );
      expect(legado.status, StatusValidacao.foraDoDominio);
      expect(legado.avisos.single.status, StatusValidacao.avisoOrientativo);
      expect(legado.avisos.single.mensagem, contains('excede'));
      expect(legado.numerico.toleranciaPasso, 1e-10);
      expect(legado.numerico.maxIteracoes, 250);

      // Histórico de convergência com as chaves antigas em inglês.
      final convergenciaLegada = ResultadoFaixa.fromMap({
        ...result.resultadoFaixa!.toMap(),
        'convergencia': {
          'opportunityMin': [30.0],
          'advanceExponent': [0.55],
          'recessionEndMin': [120.0],
        },
      });
      expect(convergenciaLegada.convergencia.oportunidadeMin, [30.0]);
      expect(convergenciaLegada.convergencia.expoenteAvanco, [0.55]);
      expect(convergenciaLegada.convergencia.recessaoFinalMin, [120.0]);

      final pendente = ResultadoFaixa.fromMap(
        {
            ...result.resultadoFaixa!.toMap(),
            'status': 'geometriaPendente',
            'avisos': ['Altura real do dique não informada.'],
          }
          ..remove('numerico')
          ..remove('situacao'),
      );
      expect(pendente.status, StatusValidacao.entradaInvalida);
      expect(result.resultadoFaixa!.status, StatusValidacao.entradaInvalida);
    },
  );

  test('alternativa rejeitada preserva texto e código no cenário', () {
    const record = RegistroAlternativaFaixa(
      comprimentoM: 400,
      vazaoLsM: 2.5,
      motivoRejeicao: 'Oferta de água insuficiente',
      status: StatusValidacao.foraDoDominio,
    );
    final loaded = ProjetoFaixa.fromMap(
      ProjetoFaixa.ilustrativo.copyWith(alternativas: const [record]).toMap(),
    );
    expect(
      loaded.alternativas.single.motivoRejeicao,
      'Oferta de água insuficiente',
    );
    expect(loaded.alternativas.single.status, StatusValidacao.foraDoDominio);
    expect(loaded.alternativas.single.status!.codigo, 'fora_do_dominio');
    // Registro antigo sem código continua legível.
    final antigo = ProjetoFaixa.fromMap(const {
      'alternativas': [
        {
          'comprimentoM': 400.0,
          'vazaoLsM': 2.5,
          'eficienciaPercentual': null,
          'motivoRejeicao': 'antigo',
        },
      ],
    });
    expect(antigo.alternativas.single.status, isNull);
    // Chave antiga "status" continua sendo lida após a migração para "situacao".
    final comStatusAntigo = ProjetoFaixa.fromMap(const {
      'alternativas': [
        {'comprimentoM': 400.0, 'vazaoLsM': 2.5, 'status': 'fora_do_dominio'},
      ],
    });
    expect(
      comStatusAntigo.alternativas.single.status,
      StatusValidacao.foraDoDominio,
    );
  });
}
