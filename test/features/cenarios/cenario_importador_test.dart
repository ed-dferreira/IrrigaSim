import 'package:flutter_test/flutter_test.dart';
import 'package:irrigasim/app/codecs.dart';
import 'package:irrigasim/features/cenarios/models/cenario_salvo.dart';
import 'package:irrigasim/features/cenarios/services/cenario_importador.dart';
import 'package:irrigasim/features/cenarios/services/project_store.dart';
import 'package:irrigasim/features/irrigacao_faixas/models/faixa_projeto.dart';
import 'package:irrigasim/features/irrigacao_faixas/services/executar_simulacao_faixa.dart';
import 'package:irrigasim/shared/irrigacao/models/irrigation_parameters.dart';

void main() {
  setUpAll(registrarCodecs);

  final store = ProjectStore(
    listar: () async => const [],
    salvar: (_) async {},
    buscarPorId: (_) async => null,
    excluir: (_) async {},
  );
  final importador = CenarioImportador();

  CenarioSalvo cenario(String nome) {
    final parametros = ProjetoFaixa.ilustrativo.toCompatParameters();
    final resultado = const SimuladorFaixas()(parametros);
    return CenarioSalvo(
      id: 'x',
      nome: nome,
      metodo: MetodoIrrigacao.faixa,
      parametros: parametros,
      resultado: resultado,
      dataCriacao: DateTime(2024, 1, 2, 8),
      dataModificacao: DateTime(2024, 1, 2, 8),
    );
  }

  group('importarCsv (round-trip com exportarCsv)', () {
    test('reconstrói método, nome e parâmetros principais', () {
      final original = cenario('Faixa ida e volta');
      final importado = importador.importarCsv(store.exportarCsv(original));

      expect(importado.metodo, MetodoIrrigacao.faixa);
      expect(importado.nome, 'Faixa ida e volta');
      // Id fica vazio: a UI gera o id real no momento de salvar.
      expect(importado.id, '');

      final p = importado.parametros;
      final po = original.parametros;
      expect(p.comprimento, closeTo(po.comprimento, 0.5));
      expect(p.larguraOuEspacamento, closeTo(po.larguraOuEspacamento, 0.005));
      expect(p.vazao, closeTo(po.vazao, 0.005));
      expect(p.declividade, closeTo(po.declividade, 0.0005));
      expect(p.tempoAplicacao, closeTo(po.tempoAplicacao, 0.5));
      expect(p.laminaRequerida, closeTo(po.laminaRequerida, 0.5));
      expect(p.k, closeTo(po.k, 0.005));
      expect(p.a, closeTo(po.a, 0.005));
      expect(p.areaHectares, closeTo(po.areaHectares, 0.005));
      expect(p.periodoIrrigacaoDias, po.periodoIrrigacaoDias);
      expect(p.texturaSolo, po.texturaSolo);
      expect(p.manejoSulco, po.manejoSulco);
    });

    test('reconstrói os indicadores-chave do resultado', () {
      final original = cenario('Faixa resultados');
      final importado = importador.importarCsv(store.exportarCsv(original));
      final r = importado.resultado;
      final ro = original.resultado;

      expect(r.eficiencia, closeTo(ro.eficiencia, 0.005));
      expect(
        r.eficienciaRequerimento,
        closeTo(ro.eficienciaRequerimento, 0.005),
      );
      expect(r.cuc, closeTo(ro.cuc, 0.005));
      expect(r.du, closeTo(ro.du, 0.005));
      // O CSV registra a lâmina em mm (2 casas): tolerância de 1e-5 m.
      expect(r.laminaMedia, closeTo(ro.laminaMedia, 0.00001));
      expect(r.tempoAvanco, closeTo(ro.tempoAvanco, 0.005));
      expect(r.perdaPercolacao, closeTo(ro.perdaPercolacao, 0.005));
      expect(r.perdaEscoamento, closeTo(ro.perdaEscoamento, 0.005));
    });

    test('aceita BOM, CRLF e células escapadas com separador', () {
      final original = cenario('Nome; com "aspas"');
      final csv = '\uFEFF${store.exportarCsv(original)}'.replaceAll(
        '\n',
        '\r\n',
      );
      final importado = importador.importarCsv(csv);
      expect(importado.nome, 'Nome; com "aspas"');
      expect(importado.metodo, MetodoIrrigacao.faixa);
    });

    test('usa o nome do arquivo quando o CSV não traz o campo Nome', () {
      final semNome = store
          .exportarCsv(cenario('Descartável'))
          .split('\n')
          .where((linha) => !linha.startsWith('Cenário;Nome;'))
          .join('\n');
      final importado = importador.importarCsv(
        semNome,
        nomeArquivo: 'cenario-da-fazenda.csv',
      );
      expect(importado.nome, 'cenario-da-fazenda');
    });

    test('rejeita conteúdo que não é CSV do IrrigaSim', () {
      expect(
        () => importador.importarCsv('a;b;c\n1;2;3\n'),
        throwsFormatException,
      );
      expect(() => importador.importarCsv(''), throwsFormatException);
    });

    test('rejeita método desconhecido com mensagem específica', () {
      final csv = store
          .exportarCsv(cenario('Troca método'))
          .replaceFirst('Método;Faixa', 'Método;Gotejamento');
      expect(
        () => importador.importarCsv(csv),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('Gotejamento'),
          ),
        ),
      );
    });
  });

  group('robustez do formato', () {
    String csvCom(String campo, String valor) {
      final csv = store.exportarCsv(cenario('Robustez'));
      final linhas = csv.split('\n').map((linha) {
        final colunas = linha.split(';');
        if (colunas.length >= 3 && colunas[1] == campo) {
          colunas[2] = valor;
          return colunas.join(';');
        }
        return linha;
      });
      return linhas.join('\n');
    }

    test('aceita decimal com vírgula e separador de milhar', () {
      final importado = importador.importarCsv(
        csvCom('Comprimento (m)', '1.234,5'),
      );
      expect(importado.parametros.comprimento, closeTo(1234.5, 1e-9));
    });

    test('aceita decimal com ponto quando não há vírgula', () {
      final importado = importador.importarCsv(
        csvCom('Declividade (m/m)', '0.0125'),
      );
      expect(importado.parametros.declividade, closeTo(0.0125, 1e-9));
    });

    test('ignora espaços ao redor de números e do método', () {
      final csv = csvCom(
        'Vazão (L/s)',
        '  12,50  ',
      ).replaceFirst('Método;Faixa', 'Método;  faixa  ');
      final importado = importador.importarCsv(csv);
      expect(importado.metodo, MetodoIrrigacao.faixa);
      expect(importado.parametros.vazao, closeTo(12.5, 1e-9));
    });

    test('preserva nomes com ponto e vírgula, aspas e quebra de linha', () {
      final original = cenario('Nome; com "aspas" e\nquebra');
      final importado = importador.importarCsv(store.exportarCsv(original));
      expect(importado.nome, 'Nome; com "aspas" e\nquebra');
    });

    test('textura ou manejo desconhecidos caem nos padrões seguros', () {
      final csv = csvCom(
        'Textura do solo',
        'solo lunar',
      ).replaceFirst('Manejo;Vazão constante', 'Manejo;modo inventado');
      final importado = importador.importarCsv(csv);

      expect(importado.parametros.texturaSolo, TexturaSolo.media);
      expect(importado.parametros.manejoSulco, ManejoSulco.constante);
    });

    test('campos opcionais ausentes usam os padrões do modelo', () {
      final csv = store
          .exportarCsv(cenario('Sem opcionais'))
          .split('\n')
          .where(
            (linha) =>
                !linha.startsWith('Dados de entrada;Área efetiva (ha);') &&
                !linha.startsWith(
                  'Dados de entrada;Período de irrigação (dias);',
                ) &&
                !linha.startsWith('Dados de entrada;Textura do solo;') &&
                !linha.startsWith('Dados de entrada;Manejo;'),
          )
          .join('\n');
      final importado = importador.importarCsv(csv);

      expect(importado.parametros.areaHectares, 2);
      expect(importado.parametros.periodoIrrigacaoDias, 10);
      expect(importado.parametros.texturaSolo, TexturaSolo.media);
      expect(importado.parametros.manejoSulco, ManejoSulco.constante);
    });

    test('VIB ausente vira zero; VIB inválida é rejeitada', () {
      final semVib = importador.importarCsv(
        store.exportarCsv(cenario('Sem VIB')),
      );
      expect(semVib.parametros.vib, 0);

      expect(
        () => importador.importarCsv(
          store
              .exportarCsv(cenario('VIB inválida'))
              .replaceFirst(
                'Dados de entrada;Expoente a;',
                'Dados de entrada;Velocidade de infiltração básica (m/min);rápido\\n'
                    'Dados de entrada;Expoente a;',
              ),
        ),
        throwsFormatException,
      );
    });

    test('rejeita números não finitos que quebrariam a interface', () {
      for (final valor in ['NaN', 'Infinity', '-Infinity']) {
        expect(
          () => importador.importarCsv(
            csvCom('Eficiência de aplicação Ea (%)', valor),
          ),
          throwsFormatException,
          reason: 'aceitou $valor',
        );
      }
    });

    test('ignora opcional não finito e usa o padrão', () {
      final importado = importador.importarCsv(
        csvCom('Área efetiva (ha)', 'NaN'),
      );
      expect(importado.parametros.areaHectares, 2);
    });

    test('campo obrigatório ausente é rejeitado', () {
      final semComprimento = store
          .exportarCsv(cenario('Sem comprimento'))
          .split('\n')
          .where(
            (linha) => !linha.startsWith('Dados de entrada;Comprimento (m);'),
          )
          .join('\n');
      expect(
        () => importador.importarCsv(semComprimento),
        throwsFormatException,
      );
    });

    test('linhas curtas ou vazias são ignoradas', () {
      final csv =
          'Seção;Campo;Valor\n'
          ';\n'
          'Cenário;Nome;Nome válido\n'
          'Cenário;Método;faixa\n'
          '${store.exportarCsv(cenario('Base')).split('\n').skip(2).join('\n')}';
      final importado = importador.importarCsv(csv);
      expect(importado.nome, 'Nome válido');
      expect(importado.metodo, MetodoIrrigacao.faixa);
    });

    test('nome de arquivo sem extensão também vira nome do cenário', () {
      final semNome = store
          .exportarCsv(cenario('Descartável'))
          .split('\n')
          .where((linha) => !linha.startsWith('Cenário;Nome;'))
          .join('\n');
      expect(
        importador.importarCsv(semNome, nomeArquivo: 'fazenda-sul').nome,
        'fazenda-sul',
      );
      expect(
        importador.importarCsv(semNome, nomeArquivo: '.csv').nome,
        'Cenário importado',
      );
    });
  });
}
