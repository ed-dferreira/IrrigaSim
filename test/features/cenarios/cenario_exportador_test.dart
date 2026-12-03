import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:irrigasim/app/codecs.dart';
import 'package:irrigasim/features/cenarios/models/cenario_salvo.dart';
import 'package:irrigasim/features/cenarios/services/cenario_exportador.dart';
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
  final exportador = CenarioExportador(projectStore: store);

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

  group('exportarCsv', () {
    test('inclui cabeçalho, seções e dados do cenário', () {
      final csv = store.exportarCsv(cenario('Faixa headland'));

      expect(csv.startsWith('Seção;Campo;Valor'), isTrue);
      expect(csv, contains('Cenário'));
      expect(csv, contains('Dados de entrada'));
      expect(csv, contains('Resultados'));
      expect(csv, contains('Faixa headland'));
      expect(csv, contains('Espaçamento/largura (m)'));
      expect(csv, contains('Eficiência de aplicação Ea (%)'));
    });

    test('usa vírgula decimal e escapa célula com separador ou aspas', () {
      final csv = store.exportarCsv(cenario('Nome; com "aspas"'));

      final linhaNome = csv
          .split('\n')
          .firstWhere((linha) => linha.startsWith('Cenário;Nome;'));
      expect(linhaNome, 'Cenário;Nome;"Nome; com ""aspas"""');
    });

    test('valores numéricos não carregam ponto decimal', () {
      final csv = store.exportarCsv(cenario('Faixa numérica'));
      final valores = csv
          .split('\n')
          .where(
            (linha) =>
                linha.contains('(m)') ||
                linha.contains('(%)') ||
                linha.contains('(mm)'),
          )
          .map((linha) => linha.split(';').last)
          .join(' ');
      expect(valores, contains(','));
      expect(valores, isNot(contains('.')));
    });
  });

  group('gerarPdf', () {
    test('produz bytes de PDF válido', () async {
      final bytes = await exportador.gerarPdf(cenario('Faixa ensaio'));

      expect(String.fromCharCodes(bytes.sublist(0, 5)), '%PDF-');
      // Relatório com dezenas de linhas nunca cabe em 2 KB.
      expect(bytes.length, greaterThan(2000));
    });
  });

  group('exportar em dispositivo móvel', () {
    late Directory temporario;

    setUp(() async {
      temporario = await Directory.systemTemp.createTemp('irrigasim_movel');
    });

    tearDown(() async {
      await temporario.delete(recursive: true);
    });

    CenarioExportador exportadorMovel({bool cancelar = false}) {
      return CenarioExportador(
        projectStore: store,
        dispositivoMovel: true,
        // Não deve ser chamado no fluxo móvel.
        escolherDestino: (_, _) async => throw StateError('diálogo desktop'),
        salvarEmDispositivo: (nome, _, bytes) async {
          if (cancelar) return null;
          final caminho = '${temporario.path}/$nome';
          await File(caminho).writeAsBytes(bytes);
          return caminho;
        },
      );
    }

    test('exportarCsv usa o diálogo nativo de gravação', () async {
      final caminho = await exportadorMovel().exportarCsv(
        cenario('Faixa Android'),
      );

      expect(caminho, endsWith('.csv'));
      expect(File(caminho!).existsSync(), isTrue);
      expect(utf8.decode(File(caminho).readAsBytesSync()), contains('Cenário'));
    });

    test('exportarPdf usa o diálogo nativo de gravação', () async {
      final caminho = await exportadorMovel().exportarPdf(
        cenario('Faixa Android pdf'),
      );

      expect(caminho, endsWith('.pdf'));
      expect(
        String.fromCharCodes(File(caminho!).readAsBytesSync().sublist(0, 5)),
        '%PDF-',
      );
    });

    test('cancelar o diálogo nativo devolve null', () async {
      expect(
        await exportadorMovel(cancelar: true).exportarCsv(cenario('Cancela')),
        isNull,
      );
    });
  });

  group('exportarCsv/exportarPdf com destino escolhido', () {
    late Directory temporario;

    setUp(() async {
      temporario = await Directory.systemTemp.createTemp('irrigasim_export');
    });

    tearDown(() async {
      await temporario.delete(recursive: true);
    });

    // Exportador com destino fake em diretório temporário.
    CenarioExportador exportadorComDestino() {
      return CenarioExportador(
        projectStore: store,
        escolherDestino: (nome, _) async => '${temporario.path}/$nome',
      );
    }

    test(
      'exportarCsv grava o arquivo com BOM e conteúdo do relatório',
      () async {
        final caminho = await exportadorComDestino().exportarCsv(
          cenario('Faixa destino csv'),
        );

        expect(caminho, endsWith('.csv'));
        expect(File(caminho!).existsSync(), isTrue);
        final bytes = File(caminho).readAsBytesSync();
        // BOM UTF-8 para o Excel respeitar a codificação.
        expect(bytes.first, 0xEF);
        expect(utf8.decode(bytes), contains('Seção;Campo;Valor'));
      },
    );

    test('exportarPdf grava um PDF válido no destino escolhido', () async {
      final caminho = await exportadorComDestino().exportarPdf(
        cenario('Faixa destino pdf'),
      );

      expect(caminho, endsWith('.pdf'));
      final bytes = File(caminho!).readAsBytesSync();
      expect(String.fromCharCodes(bytes.sublist(0, 5)), '%PDF-');
      expect(bytes.length, greaterThan(2000));
    });

    test('cancelar o destino devolve null sem gravar arquivo', () async {
      final cancelado = CenarioExportador(
        projectStore: store,
        escolherDestino: (_, _) async => null,
      );

      expect(await cancelado.exportarCsv(cenario('Cancela csv')), isNull);
      expect(await cancelado.exportarPdf(cenario('Cancela pdf')), isNull);
    });
  });

  group('nome do arquivo exportado', () {
    late String? nomeCapturado;

    CenarioExportador exportadorQueCapturaNome() {
      return CenarioExportador(
        projectStore: store,
        dispositivoMovel: true,
        salvarEmDispositivo: (nome, _, _) async {
          nomeCapturado = nome;
          return nome;
        },
      );
    }

    setUp(() => nomeCapturado = null);

    test('remove separadores repetidos e pontas soltas do nome', () async {
      await exportadorQueCapturaNome().exportarCsv(
        cenario('  Relatório / teste /// final  '),
      );

      expect(nomeCapturado, isNotNull);
      expect(nomeCapturado, startsWith('cenario-Relatório-teste-final-'));
      expect(nomeCapturado, isNot(contains('--')));
      expect(nomeCapturado, endsWith('.csv'));
    });

    test('usa nome padrão quando o cenário só tem pontuação', () async {
      await exportadorQueCapturaNome().exportarCsv(cenario('!!! ??? ///'));

      expect(nomeCapturado, isNotNull);
      expect(nomeCapturado, startsWith('cenario-'));
      expect(nomeCapturado, isNot(contains('--')));
      expect(nomeCapturado, endsWith('.csv'));
    });

    test('mantém letras acentuadas e números no nome', () async {
      await exportadorQueCapturaNome().exportarPdf(cenario('Café 2ª safra'));

      expect(nomeCapturado, startsWith('cenario-Café-2ª-safra-'));
      expect(nomeCapturado, endsWith('.pdf'));
    });
  });
}
