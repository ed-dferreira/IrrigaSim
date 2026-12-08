import 'package:irrigasim/shared/irrigacao/models/comum/contratos_metodo.dart';
import 'package:irrigasim/shared/irrigacao/models/simulation_result.dart';
import 'package:irrigasim/shared/irrigacao/models/validacao_superficie.dart';

import 'faixa_numerico.dart';

// Reexporta os tipos compartilhados para preservar os imports existentes
// durante a migração; o conteúdo canônico vive em shared/irrigacao.
export 'package:irrigasim/shared/irrigacao/models/validacao_superficie.dart';

/// Erro de domínio/convergência do motor de faixas com código canônico e
/// página da fonte; continua sendo `FormatException` para os tratadores
/// existentes que só precisam da mensagem.
class ExcecaoModeloFaixa extends FormatException {
  final StatusValidacao status;
  final String? pagina;
  const ExcecaoModeloFaixa(this.status, String mensagem, {this.pagina})
    : super(mensagem);

  String get mensagem => message;
  String get codigo => status.codigo;
  AvisoValidacao get aviso => AvisoValidacao(status, mensagem, pagina: pagina);
}

/// Origem declarada do valor/fórmula conforme §10.1.
enum OrigemFonteFaixa { medida, assumida, derivada }

/// Proveniência de uma fórmula usada: documento, página, versão e origem.
class FonteFormulaFaixa {
  final String id;
  final String descricao;
  final String pagina;
  final String versao;
  final OrigemFonteFaixa origem;
  const FonteFormulaFaixa(
    this.id,
    this.descricao,
    this.pagina,
    this.versao,
    this.origem,
  );
}

class PontoPerfilFaixa {
  final double xM, avancoMin, recessaoMin, oportunidadeMin, infiltracaoM;
  const PontoPerfilFaixa(
    this.xM,
    this.avancoMin,
    this.recessaoMin,
    this.oportunidadeMin,
    this.infiltracaoM,
  );
}

class HistoricoConvergenciaFaixa {
  /// Valores por iteração de t0 (oportunidade), r (expoente de avanço) e td
  /// (fim da depleção). A leitura aceita as chaves antigas em inglês para
  /// preservar cenários já salvos.
  final List<double> oportunidadeMin, expoenteAvanco, recessaoFinalMin;
  const HistoricoConvergenciaFaixa({
    this.oportunidadeMin = const [],
    this.expoenteAvanco = const [],
    this.recessaoFinalMin = const [],
  });
  Map<String, dynamic> toMap() => {
    'oportunidadeMin': oportunidadeMin,
    'expoenteAvanco': expoenteAvanco,
    'recessaoFinalMin': recessaoFinalMin,
  };
  factory HistoricoConvergenciaFaixa.fromMap(Map<String, dynamic> map) =>
      HistoricoConvergenciaFaixa(
        oportunidadeMin:
            ((map['oportunidadeMin'] ?? map['opportunityMin']) as List?)
                ?.map((value) => (value as num).toDouble())
                .toList() ??
            const [],
        expoenteAvanco:
            ((map['expoenteAvanco'] ?? map['advanceExponent']) as List?)
                ?.map((value) => (value as num).toDouble())
                .toList() ??
            const [],
        recessaoFinalMin:
            ((map['recessaoFinalMin'] ?? map['recessionEndMin']) as List?)
                ?.map((value) => (value as num).toDouble())
                .toList() ??
            const [],
      );
}

/// Divisão do volume infiltrado (por metro de largura) em relação à IRN.
class VolumesFaixa {
  final double utilM3M, percoladoM3M, deficitM3M;
  final double infiltradoAdequadoM3M, infiltradoDeficitarioM3M;

  /// Comprimento total (inclusive blocos não contíguos) com infiltração ≥ IRN.
  final double comprimentoAdequadoM;
  const VolumesFaixa(
    this.utilM3M,
    this.percoladoM3M,
    this.deficitM3M, [
    this.comprimentoAdequadoM = 0,
    this.infiltradoAdequadoM3M = 0,
    this.infiltradoDeficitarioM3M = 0,
  ]);
}

/// Resultado hidráulico por metro de largura; volumes totais multiplicam W uma vez.
class ResultadoFaixa implements AnexoSimulacao {
  /// Selo do escopo realmente executado (F01–F32), com a versão dos expoentes
  /// da recessão adotada na p.43.
  static const versaoEquacoes = 'faixas-F01-F32-p43-v2';
  static const documentoFonte = 'Aula 7 - Irrigação por faixas.pdf';
  static const paginasFonte = 'Aula 7, pp. 12–73 por bloco';

  /// Páginas da extração por bloco de fórmulas executadas.
  static const blocosFonte = <String, String>{
    'F01–F05 vazão, comprimento e profundidade': 'pp. 53–55',
    'F06–F07 infiltração e oportunidade': 'pp. 47, 56',
    'F09–F12 avanço': 'pp. 45, 57–62',
    'F14–F20 depleção e recessão': 'pp. 43–45, 62–66',
    'F22–F25 perfil, integração e eficiência': 'pp. 46–47, 64, 67–68',
    'F26 busca em vazão': 'p. 67',
    'F27–F32 organização do projeto': 'pp. 69–71',
    'Tabelas Marr e Booher': 'pp. 20, 26',
  };

  /// Proveniência das fórmulas usadas por este motor.
  static const proveniencia = <FonteFormulaFaixa>[
    FonteFormulaFaixa(
      'F01',
      'Hart et al. (1980) — vazão de projeto, reprodução literal',
      'p. 53',
      'única',
      OrigemFonteFaixa.derivada,
    ),
    FonteFormulaFaixa(
      'F03',
      'Walker e Skogerboe (1984) — vazão mínima sugerida',
      'pp. 53–55',
      'única',
      OrigemFonteFaixa.derivada,
    ),
    FonteFormulaFaixa(
      'F04',
      'Limite de comprimento L ≤ qmax/VIB',
      'pp. 53–55',
      'única',
      OrigemFonteFaixa.assumida,
    ),
    FonteFormulaFaixa(
      'F05',
      'Profundidade na entrada y0',
      'pp. 53–55',
      'única',
      OrigemFonteFaixa.derivada,
    ),
    FonteFormulaFaixa(
      'F06',
      'Kostiakov–Lewis I(τ) = k τ^a + VIB τ',
      'pp. 47, 56',
      'única',
      OrigemFonteFaixa.derivada,
    ),
    FonteFormulaFaixa(
      'F07',
      'Oportunidade alvo por Newton–Raphson',
      'pp. 47, 56',
      'única',
      OrigemFonteFaixa.derivada,
    ),
    FonteFormulaFaixa(
      'F08',
      'Lei de avanço ajustada a dados de campo (ensaio medido)',
      'pp. 45, 57–62',
      'única',
      OrigemFonteFaixa.medida,
    ),
    FonteFormulaFaixa(
      'F09',
      'Balanço volumétrico do avanço até a distância X',
      'pp. 45, 57–62',
      'única',
      OrigemFonteFaixa.derivada,
    ),
    FonteFormulaFaixa(
      'F10',
      'Fator de forma σz',
      'pp. 45, 57–62',
      'única',
      OrigemFonteFaixa.derivada,
    ),
    FonteFormulaFaixa(
      'F11',
      'Newton para o avanço',
      'pp. 45, 57–62',
      'única',
      OrigemFonteFaixa.derivada,
    ),
    FonteFormulaFaixa(
      'F12',
      'Iteração de r por ln 2 / ln(ta/tm)',
      'p. 58',
      'única',
      OrigemFonteFaixa.derivada,
    ),
    FonteFormulaFaixa(
      'F14',
      'Relação entre corte ti e término da depleção td',
      'p. 64',
      'única',
      OrigemFonteFaixa.derivada,
    ),
    FonteFormulaFaixa(
      'F15',
      'Velocidade média no instante td',
      'pp. 43–45, 62–66',
      'única',
      OrigemFonteFaixa.derivada,
    ),
    FonteFormulaFaixa(
      'F16',
      'Vazão residual qf, profundidade final e Sy',
      'p. 44',
      'divisão',
      OrigemFonteFaixa.derivada,
    ),
    FonteFormulaFaixa(
      'F17',
      'Duração da recessão, Strelkoff (1977)',
      'p. 43',
      'p43',
      OrigemFonteFaixa.assumida,
    ),
    FonteFormulaFaixa(
      'F18',
      'Recessão alvo tr = td + Δtr',
      'p. 66',
      'p43',
      OrigemFonteFaixa.derivada,
    ),
    FonteFormulaFaixa(
      'F19',
      'Iteração de td até o alvo de oportunidade',
      'p. 66',
      'p43',
      OrigemFonteFaixa.derivada,
    ),
    FonteFormulaFaixa(
      'F20',
      'Verificação e correção de oportunidade na entrada',
      'pp. 62, 64',
      'p43',
      OrigemFonteFaixa.derivada,
    ),
    FonteFormulaFaixa(
      'F22',
      'Recessão linear e perfil τ(x)',
      'pp. 45, 68',
      'única',
      OrigemFonteFaixa.assumida,
    ),
    FonteFormulaFaixa(
      'F23',
      'Regra dos trapézios sobre I(x)',
      'p. 47',
      'única',
      OrigemFonteFaixa.derivada,
    ),
    FonteFormulaFaixa(
      'F24',
      'Avaliação por regiões (déficit e área atendida)',
      'p. 46',
      'única',
      OrigemFonteFaixa.derivada,
    ),
    FonteFormulaFaixa(
      'F25',
      'Eficiência simplificada de dimensionamento',
      'pp. 64, 67',
      'única',
      OrigemFonteFaixa.derivada,
    ),
    FonteFormulaFaixa(
      'F26',
      'Busca discreta em vazão por Δq',
      'p. 67',
      'única',
      OrigemFonteFaixa.assumida,
    ),
    FonteFormulaFaixa(
      'F27–F32',
      'TIP, NPD, APP, W0, NTF e Qt da organização do projeto',
      'pp. 69–71',
      'única',
      OrigemFonteFaixa.assumida,
    ),
    FonteFormulaFaixa(
      'Marr',
      'Tabela de sugestões de dimensionamento (1958)',
      'p. 20',
      'única',
      OrigemFonteFaixa.medida,
    ),
    FonteFormulaFaixa(
      'Booher',
      'Vazão em sifões ou tubos',
      'p. 26',
      'única',
      OrigemFonteFaixa.medida,
    ),
    FonteFormulaFaixa(
      'Geometria',
      'D = St·W, Dmax = 0,4 hn e Wmax = Dmax/|St|',
      'pp. 13, 19',
      'única',
      OrigemFonteFaixa.derivada,
    ),
    FonteFormulaFaixa(
      'Exemplo',
      'Entradas do exemplo da aula (cenários primeira/terceira)',
      'p. 73',
      'única',
      OrigemFonteFaixa.medida,
    ),
  ];

  /// Fórmulas efetivamente executadas por uma simulação hidráulica padrão.
  /// Ensaio medido, busca e cronograma são etapas independentes.
  static List<FonteFormulaFaixa> get provenienciaHidraulicaExecutada =>
      proveniencia
          .where(
            (fonte) => {
              'F01',
              'F03',
              'F05',
              'F06',
              'F07',
              'F09',
              'F10',
              'F11',
              'F12',
              'F14',
              'F15',
              'F16',
              'F17',
              'F18',
              'F19',
              'F20',
              'F22',
              'F23',
              'F24',
              'F25',
              'Geometria',
            }.contains(fonte.id),
          )
          .toList();

  final double t0Min, taMetadeMin, taFinalMin, tiMin, tdMin, trFinalMin;

  /// Profundidade de entrada y0, expoente de avanço r, fator de forma σz e
  /// vazão residual Qf = Q0 − VIM·L (§3.2 e §8).
  final double y0M, r, sigmaZ, qfM3MinM, residualOportunidadeM;
  final double residualAvancoM3M, residualRecessaoMin;
  final double volumeEntradaM3M, volumeUtilM3M, volumePercoladoM3M;
  final double volumeEscoadoM3M, volumeDeficitM3M;

  /// Eficiências e perdas em % (§6.2, itens l e n): Ea = eficiência de
  /// aplicação, Er = eficiência de armazenamento, Pp = perdas por
  /// percolação e Pe = perdas por escoamento.
  final double ea, er, pp, pe;
  final double comprimentoAdequadoM, volumeAdequadoM3M, volumeDeficitarioM3M;
  final double infiltracaoFinalM;
  final double larguraM;

  /// Vazão máxima não erosiva alternativa (F02) calculada quando
  /// ρ1, ρ2 e Vmax foram informados; nula caso contrário.
  final double? qmaxF02M3MinM;
  final List<PontoPerfilFaixa> perfil;
  final StatusValidacao status;
  final List<AvisoValidacao> avisos;

  /// Grupo numérico efetivamente usado nesta execução.
  final ConfiguracaoNumericaFaixa numerico;
  final HistoricoConvergenciaFaixa convergencia;

  const ResultadoFaixa({
    required this.t0Min,
    required this.taMetadeMin,
    required this.taFinalMin,
    required this.tiMin,
    required this.tdMin,
    required this.trFinalMin,
    required this.y0M,
    required this.r,
    required this.sigmaZ,
    required this.qfM3MinM,
    required this.residualOportunidadeM,
    required this.residualAvancoM3M,
    required this.residualRecessaoMin,
    required this.volumeEntradaM3M,
    required this.volumeUtilM3M,
    required this.volumePercoladoM3M,
    required this.volumeEscoadoM3M,
    required this.volumeDeficitM3M,
    required this.ea,
    required this.er,
    required this.pp,
    required this.pe,
    this.comprimentoAdequadoM = 0,
    this.volumeAdequadoM3M = 0,
    this.volumeDeficitarioM3M = 0,
    this.infiltracaoFinalM = 0,
    required this.larguraM,
    this.qmaxF02M3MinM,
    required this.perfil,
    required this.status,
    required this.avisos,
    this.numerico = ConfiguracaoNumericaFaixa.padrao,
    this.convergencia = const HistoricoConvergenciaFaixa(),
  });

  double get volumeEntradaTotalM3 => volumeEntradaM3M * larguraM;
  double get volumeUtilTotalM3 => volumeUtilM3M * larguraM;
  double get volumePercoladoTotalM3 => volumePercoladoM3M * larguraM;
  double get volumeEscoadoTotalM3 => volumeEscoadoM3M * larguraM;

  @override
  Map<String, dynamic> toMap() => {
    'versaoEquacoes': versaoEquacoes,
    'paginasFonte': paginasFonte,
    'situacao': status.codigo,
    't0Min': t0Min,
    'taMetadeMin': taMetadeMin,
    'taFinalMin': taFinalMin,
    'tiMin': tiMin,
    'tdMin': tdMin,
    'trFinalMin': trFinalMin,
    'y0M': y0M,
    'r': r,
    'sigmaZ': sigmaZ,
    'qfM3MinM': qfM3MinM,
    'residualOportunidadeM': residualOportunidadeM,
    'residualAvancoM3M': residualAvancoM3M,
    'residualRecessaoMin': residualRecessaoMin,
    'volumeEntradaM3M': volumeEntradaM3M,
    'volumeUtilM3M': volumeUtilM3M,
    'volumePercoladoM3M': volumePercoladoM3M,
    'volumeEscoadoM3M': volumeEscoadoM3M,
    'volumeDeficitM3M': volumeDeficitM3M,
    'ea': ea,
    'er': er,
    'pp': pp,
    'pe': pe,
    'comprimentoAdequadoM': comprimentoAdequadoM,
    'volumeAdequadoM3M': volumeAdequadoM3M,
    'volumeDeficitarioM3M': volumeDeficitarioM3M,
    'infiltracaoFinalM': infiltracaoFinalM,
    'larguraM': larguraM,
    'qmaxF02M3MinM': qmaxF02M3MinM,
    'numerico': numerico.toMap(),
    'convergencia': convergencia.toMap(),
    'avisos': avisos.map((notice) => notice.toMap()).toList(),
    'perfil': perfil
        .map(
          (p) => {
            'xM': p.xM,
            'avancoMin': p.avancoMin,
            'recessaoMin': p.recessaoMin,
            'oportunidadeMin': p.oportunidadeMin,
            'infiltracaoM': p.infiltracaoM,
          },
        )
        .toList(),
  };

  factory ResultadoFaixa.fromMap(Map<String, dynamic> map) {
    double n(String key) => (map[key] as num).toDouble();
    return ResultadoFaixa(
      t0Min: n('t0Min'),
      taMetadeMin: n('taMetadeMin'),
      taFinalMin: n('taFinalMin'),
      tiMin: n('tiMin'),
      tdMin: n('tdMin'),
      trFinalMin: n('trFinalMin'),
      y0M: n('y0M'),
      r: n('r'),
      sigmaZ: n('sigmaZ'),
      qfM3MinM: n('qfM3MinM'),
      residualOportunidadeM: n('residualOportunidadeM'),
      residualAvancoM3M: n('residualAvancoM3M'),
      residualRecessaoMin: n('residualRecessaoMin'),
      volumeEntradaM3M: n('volumeEntradaM3M'),
      volumeUtilM3M: n('volumeUtilM3M'),
      volumePercoladoM3M: n('volumePercoladoM3M'),
      volumeEscoadoM3M: n('volumeEscoadoM3M'),
      volumeDeficitM3M: n('volumeDeficitM3M'),
      ea: n('ea'),
      er: n('er'),
      pp: n('pp'),
      pe: n('pe'),
      comprimentoAdequadoM:
          (map['comprimentoAdequadoM'] as num?)?.toDouble() ?? 0,
      volumeAdequadoM3M: (map['volumeAdequadoM3M'] as num?)?.toDouble() ?? 0,
      volumeDeficitarioM3M:
          (map['volumeDeficitarioM3M'] as num?)?.toDouble() ?? 0,
      infiltracaoFinalM: (map['infiltracaoFinalM'] as num?)?.toDouble() ?? 0,
      larguraM: n('larguraM'),
      qmaxF02M3MinM: (map['qmaxF02M3MinM'] as num?)?.toDouble(),
      status: StatusValidacao.deNome(
        (map['situacao'] ?? map['status']) as String?,
      ),
      numerico: map['numerico'] is Map
          ? ConfiguracaoNumericaFaixa.fromMap(
              Map<String, dynamic>.from(map['numerico'] as Map),
            )
          : ConfiguracaoNumericaFaixa.padrao,
      convergencia: map['convergencia'] is Map
          ? HistoricoConvergenciaFaixa.fromMap(
              Map<String, dynamic>.from(map['convergencia'] as Map),
            )
          : const HistoricoConvergenciaFaixa(),
      avisos:
          (map['avisos'] as List?)?.map(AvisoValidacao.fromMap).toList() ??
          const [],
      perfil: (map['perfil'] as List).map((item) {
        final p = Map<String, dynamic>.from(item as Map);
        return PontoPerfilFaixa(
          (p['xM'] as num).toDouble(),
          (p['avancoMin'] as num).toDouble(),
          (p['recessaoMin'] as num).toDouble(),
          (p['oportunidadeMin'] as num).toDouble(),
          (p['infiltracaoM'] as num).toDouble(),
        );
      }).toList(),
    );
  }
}

/// Chave persistida do resultado de faixa (parte do JSON salvo).
const chaveAnexoResultadoFaixa = 'resultadoFaixa';

extension ResultadoFaixaEmSimulacao on SimulationResult {
  ResultadoFaixa? get resultadoFaixa =>
      anexos[chaveAnexoResultadoFaixa] as ResultadoFaixa?;
}
