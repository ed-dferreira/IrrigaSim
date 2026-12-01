import 'package:go_router/go_router.dart';

import 'package:irrigasim/app/router/app_routes.dart';

import 'views/projeto_faixa_screen.dart';
import 'views/resultados_faixa_screen.dart';

/// Rotas da feature de irrigação por faixas.
///
/// São subrotas da Home (`/home`), portanto os caminhos são
/// relativos; o composition root (`app/router/app_router.dart`) as injeta
/// via `children` para preservar os deep links existentes.
final faixasRoutes = <RouteBase>[
  GoRoute(
    path: 'irrigation/projeto-faixa',
    builder: (context, state) => const ProjetoFaixaScreen(),
  ),
  // Deep links antigos (em inglês) continuam válidos.
  GoRoute(
    path: 'irrigation/border-project',
    redirect: (context, state) => AppRoutes.faixasProjeto,
  ),
  GoRoute(
    path: 'irrigation/resultados-faixa',
    builder: (context, state) => const ResultadosFaixaScreen(),
  ),
  GoRoute(
    path: 'irrigation/border-results',
    redirect: (context, state) => AppRoutes.faixasResultados,
  ),
];
