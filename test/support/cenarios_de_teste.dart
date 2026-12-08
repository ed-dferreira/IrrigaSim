import 'package:irrigasim/features/cenarios/models/cenario_salvo.dart';
import 'package:irrigasim/features/irrigacao_faixas/models/faixa_projeto.dart';
import 'package:irrigasim/features/irrigacao_faixas/services/executar_simulacao_faixa.dart';
import 'package:irrigasim/features/irrigacao_inundacao/models/projeto_inundacao.dart';
import 'package:irrigasim/features/irrigacao_inundacao/viewmodels/basin_simulation_coordinator.dart';
import 'package:irrigasim/features/irrigacao_sulcos/models/entradas_projeto.dart';
import 'package:irrigasim/features/irrigacao_sulcos/viewmodels/coordenador_simulacao_sulcos.dart';
import 'package:irrigasim/shared/irrigacao/models/irrigation_parameters.dart';

/// Gera cenários de apoio aos testes — dois por método de irrigação —
/// executando os simuladores reais de cada método, para exercitar a
/// interface (comparação, detalhes e resultados completos) com dados
/// completos.
class CenariosDeTeste {
  const CenariosDeTeste();

  List<CenarioSalvo> gerar() {
    final cenarios = <CenarioSalvo>[];

    void adicionar(CenarioSalvo Function() criar) {
      try {
        cenarios.add(criar());
      } catch (_) {
        // Um cenário inválido não pode derrubar a interface; fica de fora.
      }
    }

    adicionar(
      () => _sulco(
        'teste-sulco-1',
        'Teste Sulco · básico 1 L/s',
        _paramsSulcoBase,
      ),
    );
    adicionar(
      () => _sulco(
        'teste-sulco-2',
        'Teste Sulco · vazão 1,3 L/s',
        _paramsSulcoBase.copyWith(
          vazao: 1.3,
          tempoAplicacao: 110,
          tempoAvancoMetadeMin: 30,
          tempoAvancoFinalMin: 80,
        ),
      ),
    );
    adicionar(
      () => _faixa(
        'teste-faixa-1',
        'Teste Faixa · perfil ilustrativo',
        ProjetoFaixa.ilustrativo,
      ),
    );
    adicionar(
      () => _faixa(
        'teste-faixa-2',
        'Teste Faixa · vazão 10/3 L/s/m',
        ProjetoFaixa.ilustrativo.copyWith(
          desnivelLongitudinalM: 0.4,
          vazaoUnitariaLsM: 10 / 3,
        ),
      ),
    );
    adicionar(
      () => _inundacao(
        'teste-inundacao-1',
        'Teste Inundação · intermitente',
        ProjetoInundacao.exemploAula8Intermitente(),
      ),
    );
    adicionar(
      () => _inundacao(
        'teste-inundacao-2',
        'Teste Inundação · permanente',
        ProjetoInundacao.exemploAula8Permanente(),
      ),
    );
    return cenarios;
  }

  CenarioSalvo _sulco(String id, String nome, IrrigationParameters parametros) {
    final now = DateTime.now();
    final resultado = const CoordenadorSimulacaoSulcos().executar(parametros);
    return CenarioSalvo(
      id: id,
      nome: nome,
      metodo: MetodoIrrigacao.sulco,
      parametros: parametros,
      resultado: resultado,
      dataCriacao: now,
      dataModificacao: now,
    );
  }

  CenarioSalvo _faixa(String id, String nome, ProjetoFaixa projeto) {
    final now = DateTime.now();
    final resultado = const SimuladorFaixas()(projeto.toCompatParameters());
    return CenarioSalvo(
      id: id,
      nome: nome,
      metodo: MetodoIrrigacao.faixa,
      parametros: projeto.toCompatParameters(),
      resultado: resultado,
      dataCriacao: now,
      dataModificacao: now,
    );
  }

  CenarioSalvo _inundacao(String id, String nome, ProjetoInundacao projeto) {
    final now = DateTime.now();
    final resultado = const BasinSimulationCoordinator().executarProjeto(
      projeto,
    );
    return CenarioSalvo(
      id: id,
      nome: nome,
      metodo: MetodoIrrigacao.inundacao,
      parametros: projeto.toCompatParameters(),
      resultado: resultado,
      dataCriacao: now,
      dataModificacao: now,
    );
  }

  /// Parâmetros base de sulco — mesmos valores já validados nos testes do
  /// balanço de sulco (resultados determinísticos e completos).
  static const _paramsSulcoBase = IrrigationParameters(
    projetoMetodo: EntradasProjeto(
      desnivelLongitudinalM: 1.0,
      baseLongitudinalM: 200,
    ),
    comprimento: 200,
    declividade: 0.005,
    larguraOuEspacamento: 0.9,
    k: 2.83,
    a: 0.554,
    vib: 0.0001,
    vazao: 1,
    tempoAplicacao: 130,
    laminaRequerida: 42,
    tipoSulco: 'sulcos_comuns',
    tempoAvancoMetadeMin: 35,
    tempoAvancoFinalMin: 90,
  );
}
