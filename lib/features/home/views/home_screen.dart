import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:irrigasim/app/router/app_routes.dart';
import 'package:irrigasim/core/theme/app_icons.dart';
import 'package:irrigasim/core/theme/app_irrigation_icons.dart';
import 'package:irrigasim/core/widgets/app_asset_icon.dart';
import 'package:irrigasim/features/perfil/perfil.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final userName = ref.watch(perfilProvider.select((state) => state.nome));
    final firstName = userName.trim().isEmpty
        ? 'Usuário'
        : userName.trim().split(' ').first;
    final portrait = MediaQuery.orientationOf(context) == Orientation.portrait;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontal = constraints.maxWidth < 600 ? 16.0 : 28.0;
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(horizontal, 16, horizontal, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _HomeHero(firstName: firstName, portrait: portrait),
                      SizedBox(height: horizontal < 24 ? 20 : 28),
                      Semantics(
                        header: true,
                        child: Text(
                          'Novo projeto',
                          style: text.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Escolha o método para começar a simulação.',
                        style: text.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _MethodsGrid(portrait: portrait),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HomeHero extends StatelessWidget {
  final String firstName;
  final bool portrait;

  const _HomeHero({required this.firstName, required this.portrait});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final foreground = colors.onPrimaryContainer;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colors.primaryContainer, colors.secondaryContainer],
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(portrait ? 16 : 22),
          child: Row(
            children: [
              ExcludeSemantics(
                child: Container(
                  width: portrait ? 44 : 52,
                  height: portrait ? 44 : 52,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(portrait ? 14 : 16),
                  ),
                  child: Icon(AppIcons.logoApp, color: colors.onPrimary),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      container: true,
                      header: true,
                      excludeSemantics: true,
                      label: 'Olá, $firstName',
                      child: Text(
                        'Olá, $firstName',
                        style: text.headlineSmall?.copyWith(
                          color: foreground,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Simule irrigação por superfície e planeje antes de ir '
                      'a campo.',
                      style: text.bodyMedium?.copyWith(
                        color: foreground.withValues(alpha: .85),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _CardTone { primary, secondary, tertiary }

class _Metodo {
  final String route;
  final String title;
  final String description;
  final String ideal;
  final String iconAsset;
  final _CardTone tone;

  const _Metodo({
    required this.route,
    required this.title,
    required this.description,
    required this.ideal,
    required this.iconAsset,
    required this.tone,
  });
}

const _metodos = <_Metodo>[
  _Metodo(
    route: AppRoutes.sulcosTipo,
    title: 'Sulcos',
    description: 'Água conduzida em canais entre as linhas de cultivo.',
    ideal: 'Ideal para culturas em linha',
    iconAsset: AppIrrigationIcons.metodoSulcos,
    tone: _CardTone.primary,
  ),
  _Metodo(
    route: AppRoutes.faixasProjeto,
    title: 'Faixas',
    description: 'Lâmina contínua aplicada em faixas do terreno.',
    ideal: 'Ideal para terrenos inclinados',
    iconAsset: AppIrrigationIcons.metodoFaixas,
    tone: _CardTone.secondary,
  ),
  _Metodo(
    route: AppRoutes.inundacaoProjeto,
    title: 'Inundação',
    description: 'Alagamento controlado em talhões nivelados.',
    ideal: 'Ideal para áreas niveladas',
    iconAsset: AppIrrigationIcons.metodoInundacao,
    tone: _CardTone.tertiary,
  ),
];

class _MethodsGrid extends StatelessWidget {
  final bool portrait;

  const _MethodsGrid({required this.portrait});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 12.0;
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final cardHeight = portrait
            ? null
            : 248.0 * (textScale < 1 ? 1 : textScale);
        final columns = portrait
            ? 1
            : constraints.maxWidth >= 840
            ? 3
            : constraints.maxWidth >= 520
            ? 2
            : 1;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final metodo in _metodos)
              _MethodCard(
                width: width,
                height: cardHeight,
                compact: portrait,
                metodo: metodo,
              ),
          ],
        );
      },
    );
  }
}

class _MethodCard extends StatelessWidget {
  final double width;
  final double? height;
  final bool compact;
  final _Metodo metodo;

  const _MethodCard({
    required this.width,
    required this.height,
    required this.compact,
    required this.metodo,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (background, foreground) = switch (metodo.tone) {
      _CardTone.primary => (colors.primaryContainer, colors.onPrimaryContainer),
      _CardTone.secondary => (
        colors.secondaryContainer,
        colors.onSecondaryContainer,
      ),
      _CardTone.tertiary => (
        colors.tertiaryContainer,
        colors.onTertiaryContainer,
      ),
    };
    void open() => context.push(metodo.route);
    final descriptionLabel = metodo.description.endsWith('.')
        ? metodo.description.substring(0, metodo.description.length - 1)
        : metodo.description;

    final content = compact
        ? _CompactCardContent(metodo: metodo, foreground: foreground)
        : _WideCardContent(metodo: metodo, foreground: foreground);

    return SizedBox(
      width: width,
      height: height,
      child: Semantics(
        button: true,
        excludeSemantics: true,
        label:
            '${metodo.title}. $descriptionLabel. ${metodo.ideal}. '
            'Iniciar simulação.',
        onTap: open,
        child: Card(
          color: background,
          child: InkWell(
            onTap: open,
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: EdgeInsets.all(compact ? 14 : 20),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

class _CompactCardContent extends StatelessWidget {
  final _Metodo metodo;
  final Color foreground;

  const _CompactCardContent({required this.metodo, required this.foreground});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        _MethodIcon(
          iconAsset: metodo.iconAsset,
          foreground: foreground,
          size: 44,
          radius: 14,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      metodo.title,
                      style: text.titleMedium?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: foreground,
                    size: 20,
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                metodo.description,
                style: text.bodySmall?.copyWith(
                  color: foreground.withValues(alpha: .82),
                  height: 1.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              _MethodHint(
                text: metodo.ideal,
                foreground: foreground,
                compact: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WideCardContent extends StatelessWidget {
  final _Metodo metodo;
  final Color foreground;

  const _WideCardContent({required this.metodo, required this.foreground});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _MethodIcon(
              iconAsset: metodo.iconAsset,
              foreground: foreground,
              size: 48,
              radius: 15,
            ),
            const Spacer(),
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: foreground.withValues(alpha: .12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_forward_rounded,
                color: foreground,
                size: 18,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          metodo.title,
          style: text.titleLarge?.copyWith(
            color: foreground,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: Align(
            alignment: Alignment.topLeft,
            child: Text(
              metodo.description,
              style: text.bodyMedium?.copyWith(
                color: foreground.withValues(alpha: .82),
                height: 1.35,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        const SizedBox(height: 12),
        _MethodHint(text: metodo.ideal, foreground: foreground),
      ],
    );
  }
}

class _MethodIcon extends StatelessWidget {
  final String iconAsset;
  final Color foreground;
  final double size;
  final double radius;

  const _MethodIcon({
    required this.iconAsset,
    required this.foreground,
    required this.size,
    required this.radius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: foreground.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Center(
        child: AppAssetIcon(
          iconAsset,
          color: foreground,
          size: size * .56,
        ),
      ),
    );
  }
}

class _MethodHint extends StatelessWidget {
  final String text;
  final Color foreground;
  final bool compact;

  const _MethodHint({
    required this.text,
    required this.foreground,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final style = (compact ? textTheme.labelSmall : textTheme.labelMedium)
        ?.copyWith(color: foreground, fontWeight: FontWeight.w600);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: foreground.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.lightbulb_outline_rounded,
            size: compact ? 13 : 15,
            color: foreground,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              style: style,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
