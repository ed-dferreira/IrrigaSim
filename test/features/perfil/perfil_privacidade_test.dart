import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:irrigasim/features/cenarios/models/cenario_salvo.dart';
import 'package:irrigasim/features/cenarios/persistence/local_scenario_store.dart';
import 'package:irrigasim/features/cenarios/providers/scenario_providers.dart';
import 'package:irrigasim/features/cenarios/services/scenario_service.dart';
import 'package:irrigasim/features/perfil/perfil.dart';
import 'package:irrigasim/shared/irrigacao/models/irrigation_parameters.dart';
import 'package:irrigasim/shared/irrigacao/models/simulation_result.dart';
import 'package:shared_preferences/shared_preferences.dart';

LocalScenarioStore _storeMemoria() => LocalScenarioStore(
  abrirBanco: () => Future.error(StateError('sem banco em teste')),
);

CenarioSalvo _cenario() => CenarioSalvo(
  id: 'c1',
  nome: 'Cenário de teste',
  metodo: MetodoIrrigacao.sulco,
  parametros: const IrrigationParameters(
    comprimento: 100,
    declividade: 0.01,
    larguraOuEspacamento: 1,
    k: 1,
    a: 1,
    vib: 1,
    vazao: 1,
    tempoAplicacao: 60,
    laminaRequerida: 50,
  ),
  resultado: const SimulationResult(
    eficiencia: .8,
    eficienciaRequerimento: .8,
    cuc: .8,
    du: .8,
    laminaMedia: 50,
    laminaRequerida: 50,
    tempoAvanco: 60,
    perdaPercolacao: 0,
    perdaEscoamento: 0,
    curvaAvanco: [],
    perfilLongitudinal: [],
    resumoTextual: '',
  ),
  dataCriacao: DateTime(2026, 1, 1),
  dataModificacao: DateTime(2026, 1, 1),
);

Future<void> _pumpPerfil(
  WidgetTester tester, {
  required ScenarioService service,
  List<CenarioSalvo> cenarios = const [],
}) async {
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        scenarioServiceProvider.overrideWithValue(service),
        cenariosProvider.overrideWith((ref) => Stream.value(cenarios)),
      ],
      child: const MaterialApp(home: PerfilScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('perfil exibe aviso de privacidade e detalhes da LGPD', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await PreferenciasApp.init();

    await _pumpPerfil(tester, service: ScenarioService(_storeMemoria()));

    await tester.ensureVisible(find.text('Privacidade'));
    await tester.pumpAndSettle();
    expect(find.text('Privacidade'), findsOneWidget);
    expect(find.text('Privacidade e dados'), findsOneWidget);
    expect(find.text('Aviso de privacidade (LGPD)'), findsOneWidget);
    expect(find.text('Apagar meus dados'), findsOneWidget);

    await tester.ensureVisible(find.text('Aviso de privacidade (LGPD)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aviso de privacidade (LGPD)'));
    await tester.pumpAndSettle();

    expect(find.text('Dados tratados'), findsOneWidget);
    expect(find.textContaining('Lei nº 13.709/2018'), findsOneWidget);
  });

  testWidgets('apagar meus dados limpa perfil, preferências e cenários', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'perfil_nome': 'Ana',
      'perfil_instituicao': 'UNIPAMPA',
      'perfil_curso': 'Agronomia',
      'tema_escuro': true,
    });
    await PreferenciasApp.init();

    final store = _storeMemoria();
    final cenario = _cenario();
    await store.salvar(cenario);
    final service = ScenarioService(store);

    await _pumpPerfil(tester, service: service, cenarios: [cenario]);
    expect(find.text('Ana'), findsOneWidget);

    await tester.ensureVisible(find.text('Apagar meus dados'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apagar meus dados'));
    await tester.pumpAndSettle();

    expect(find.text('Apagar todos os dados?'), findsOneWidget);
    await tester.tap(find.text('Apagar tudo'));
    await tester.pumpAndSettle();

    expect(await store.listar(), isEmpty);
    expect(PreferenciasApp.perfilNome(), isEmpty);
    expect(PreferenciasApp.perfilInstituicao(), isEmpty);
    expect(PreferenciasApp.perfilCurso(), isEmpty);
    expect(PreferenciasApp.temaEscuro(), isFalse);
    expect(find.text('Usuário'), findsOneWidget);
    expect(find.text('Dados apagados deste dispositivo.'), findsOneWidget);
  });
}
