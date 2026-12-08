import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:irrigasim/app/theme/app_theme.dart';
import 'package:irrigasim/features/cenarios/models/cenario_salvo.dart';
import 'package:irrigasim/features/cenarios/providers/scenario_providers.dart';
import 'package:irrigasim/features/cenarios/views/cenarios_screen.dart';
import 'package:irrigasim/features/home/views/home_screen.dart';
import 'package:irrigasim/features/irrigacao_faixas/views/projeto_faixa_screen.dart';
import 'package:irrigasim/features/irrigacao_inundacao/views/basin_project_screen.dart';
import 'package:irrigasim/features/irrigacao_sulcos/views/tipo_sulco_screen.dart';
import 'package:irrigasim/features/perfil/perfil.dart';
import 'package:irrigasim/features/tutorial/routes.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Diretrizes aplicadas em todas as telas principais.
///
/// - `textContrastGuideline`: WCAG 1.4.3 (contraste mínimo de 4,5:1 para texto
///   normal e 3:1 para texto grande).
/// - `labeledTapTargetGuideline`: WCAG 1.1.1/2.4.4 (todo alvo acionável tem
///   nome acessível).
/// - `androidTapTargetGuideline`: 48 × 48 dp (eMAG/WCAG 2.5.5).
/// - `iOSTapTargetGuideline`: 44 × 44 dp.
Future<void> _expectAcessivel(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(textContrastGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
}

Future<void> _pumpHome(
  WidgetTester tester, {
  ThemeData? theme,
  Size size = const Size(1200, 800),
}) async {
  SharedPreferences.setMockInitialValues({'perfil_nome': 'Maria Silva'});
  await PreferenciasApp.init();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: theme ?? AppTheme.light(),
        home: const HomeScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpPerfil(
  WidgetTester tester, {
  ThemeData? theme,
  Size size = const Size(800, 900),
}) async {
  SharedPreferences.setMockInitialValues({});
  await PreferenciasApp.init();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        cenariosProvider.overrideWith((ref) => Stream.value(const [])),
      ],
      child: MaterialApp(
        theme: theme ?? AppTheme.light(),
        home: const PerfilScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpCenarios(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1200, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        cenariosProvider.overrideWith(
          (ref) => Stream<List<CenarioSalvo>>.value(const []),
        ),
      ],
      child: MaterialApp(theme: AppTheme.light(), home: const CenariosScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpTutorial(WidgetTester tester) async {
  final router = GoRouter(
    initialLocation: '/perfil/tutorial',
    routes: [
      GoRoute(
        path: '/perfil',
        builder: (_, _) => const Scaffold(),
        routes: tutorialRoutes,
      ),
    ],
  );
  addTearDown(router.dispose);
  tester.view.physicalSize = const Size(1200, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp.router(routerConfig: router, theme: AppTheme.light()),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpProjeto(
  WidgetTester tester,
  Widget screen, {
  Size size = const Size(1200, 900),
  ThemeData? theme,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: theme ?? AppTheme.light(),
        home: screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _expectAcessivelTela(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(textContrastGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
}

/// Abre cada etapa pelo indicador e valida a tela correspondente.
///
/// Cobre os formulários de projeto (rótulos de campo, selects e botões), não
/// apenas a primeira etapa exibida na carga inicial.
Future<void> _percorrerEtapas(
  WidgetTester tester,
  List<String> titulos,
) async {
  for (var i = 0; i < titulos.length; i++) {
    final rotulo = '${i + 1}. ${titulos[i]}';
    final alvo = find.text(rotulo);
    await tester.ensureVisible(alvo);
    await tester.pumpAndSettle();
    await tester.tap(alvo);
    await tester.pumpAndSettle();
    await _expectAcessivelTela(tester);
  }
}

Future<void> _pumpTutorialArtigo(
  WidgetTester tester,
  String artigoId,
) async {
  final router = GoRouter(
    initialLocation: '/perfil/tutorial/$artigoId',
    routes: [
      GoRoute(
        path: '/perfil',
        builder: (_, _) => const Scaffold(),
        routes: tutorialRoutes,
      ),
    ],
  );
  addTearDown(router.dispose);
  tester.view.physicalSize = const Size(1200, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp.router(routerConfig: router, theme: AppTheme.light()),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Home atende contraste, rótulos e alvos de toque', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pumpHome(tester);
    await _expectAcessivel(tester);
    handle.dispose();
  });

  testWidgets('Home em tema escuro atende contraste e alvos', (tester) async {
    final handle = tester.ensureSemantics();
    await _pumpHome(tester, theme: AppTheme.dark());
    await _expectAcessivel(tester);
    handle.dispose();
  });

  testWidgets('Perfil atende contraste, rótulos e alvos de toque', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pumpPerfil(tester);
    await _expectAcessivel(tester);
    handle.dispose();
  });

  testWidgets('Cenários vazios atendem contraste, rótulos e alvos', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pumpCenarios(tester);
    await _expectAcessivelTela(tester);
    handle.dispose();
  });

  testWidgets('Tutorial atende contraste, rótulos e alvos de toque', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pumpTutorial(tester);
    await _expectAcessivelTela(tester);
    handle.dispose();
  });

  testWidgets('Projeto de sulcos atende contraste, rótulos e alvos', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pumpProjeto(tester, const TipoSulcoScreen());
    await _expectAcessivelTela(tester);
    handle.dispose();
  });

  testWidgets('Projeto de faixas atende contraste, rótulos e alvos', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pumpProjeto(tester, const ProjetoFaixaScreen());
    await _expectAcessivelTela(tester);
    handle.dispose();
  });

  testWidgets('Todas as etapas do projeto de faixas atendem às diretrizes', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pumpProjeto(tester, const ProjetoFaixaScreen());
    await _percorrerEtapas(tester, const [
      'Área e geometria',
      'Dimensões da faixa',
      'Solo',
      'Cultura e sistema radicular',
      'Clima e demanda',
      'Avanço e manejo',
      'Operação',
      'Revisão',
    ]);
    handle.dispose();
  });

  testWidgets('Projeto de inundação atende contraste, rótulos e alvos', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pumpProjeto(tester, const BasinProjectScreen());
    await _expectAcessivelTela(tester);
    handle.dispose();
  });

  testWidgets('Todas as etapas do projeto de inundação atendem às diretrizes', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pumpProjeto(tester, const BasinProjectScreen());
    await _percorrerEtapas(tester, const [
      'Regime',
      'Área e geometria',
      'Tabuleiro e taipa',
      'Solo e infiltração',
      'Cultura e sistema radicular',
      'Clima e demanda',
      'Operação',
      'Revisão',
    ]);
    handle.dispose();
  });

  testWidgets('Artigo do tutorial atende contraste, rótulos e alvos', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pumpTutorialArtigo(tester, 'resultados');
    await _expectAcessivelTela(tester);
    handle.dispose();
  });

  testWidgets('Projeto de faixas em tema escuro atende às diretrizes', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pumpProjeto(
      tester,
      const ProjetoFaixaScreen(),
      theme: AppTheme.dark(),
    );
    await _expectAcessivelTela(tester);
    handle.dispose();
  });

  testWidgets('Projeto de inundação em tema escuro atende às diretrizes', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pumpProjeto(
      tester,
      const BasinProjectScreen(),
      theme: AppTheme.dark(),
    );
    await _expectAcessivelTela(tester);
    handle.dispose();
  });
}
