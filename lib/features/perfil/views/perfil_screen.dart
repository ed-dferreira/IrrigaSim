import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:irrigasim/app/router/app_routes.dart';
import 'package:irrigasim/core/theme/app_icons.dart';
import 'package:irrigasim/core/theme/app_irrigation_icons.dart';
import 'package:irrigasim/core/widgets/app_asset_icon.dart';
import 'package:irrigasim/features/cenarios/providers/scenario_providers.dart';
import 'package:irrigasim/features/cenarios/services/resumo_cenarios.dart';
import 'package:irrigasim/shared/irrigacao/models/irrigation_parameters.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/tamanho_fonte.dart';
import '../viewmodels/perfil_controller.dart';
import 'calculos_conteudo_section.dart';
import 'privacidade_card.dart';

const _appVersion = '1.0.0';

class PerfilScreen extends ConsumerWidget {
  const PerfilScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(perfilProvider);
    final viewModel = ref.read(perfilProvider.notifier);
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final cenarios = ref.watch(cenariosProvider).valueOrNull;
    final resumo = resumirCenarios(cenarios ?? const []);

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final padding = constraints.maxWidth < 600 ? 16.0 : 28.0;
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(padding, 20, padding, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          'Perfil e configurações',
                          style: text.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Gerencie seus dados, ajuste o app e consulte os cálculos.',
                        style: text.bodyLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 22),
                      _ProfileCard(
                        name: profile.nome.trim().isEmpty
                            ? 'Usuário'
                            : profile.nome.trim(),
                        institution: profile.instituicao,
                        course: profile.curso,
                        profile: profile,
                        viewModel: viewModel,
                      ),
                      const SizedBox(height: 16),
                      _StatisticsGrid(
                        totalSimulacoes: resumo.total,
                        metodoFavorito: resumo.metodoMaisUsado,
                      ),
                      const SizedBox(height: 16),
                      const _TutorialCard(),
                      const SizedBox(height: 28),
                      const _SectionHeader(title: 'Configurações'),
                      const SizedBox(height: 12),
                      _PreferencesCard(profile: profile, viewModel: viewModel),
                      const SizedBox(height: 28),
                      const _SectionHeader(title: 'Sobre'),
                      const SizedBox(height: 12),
                      const _AboutCard(),
                      const SizedBox(height: 28),
                      const _SectionHeader(title: 'Privacidade'),
                      const SizedBox(height: 12),
                      const PrivacidadeCard(),
                      const SizedBox(height: 28),
                      const _CalculosCard(),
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

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      header: true,
      child: Text(
        title,
        style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _CalculosCard extends StatelessWidget {
  const _CalculosCard();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              AppIcons.projetoCalcular,
              color: colors.onPrimaryContainer,
            ),
          ),
          title: Text(
            'Cálculos',
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            'Quais cálculos cada módulo de irrigação aplica na interface.',
            style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
          iconColor: colors.onSurfaceVariant,
          collapsedIconColor: colors.onSurfaceVariant,
          childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: const [CalculosConteudoSection(expansivel: false)],
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final String name;
  final String? institution;
  final String? course;
  final PerfilState profile;
  final PerfilController viewModel;
  const _ProfileCard({
    required this.name,
    required this.institution,
    required this.course,
    required this.profile,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      label: 'Dados do perfil de $name',
      child: Card(
        color: colors.primaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: profile.editando
              ? _EditProfile(profile: profile, viewModel: viewModel)
              : _ProfileSummary(
                  name: name,
                  institution: institution,
                  course: course,
                  onEdit: viewModel.iniciarEdicao,
                ),
        ),
      ),
    );
  }
}

class _ProfileSummary extends StatelessWidget {
  final String name;
  final String? institution;
  final String? course;
  final VoidCallback onEdit;
  const _ProfileSummary({
    required this.name,
    required this.institution,
    required this.course,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 560;
        final avatar = _UserAvatar(name: name);
        final details = Column(
          crossAxisAlignment: compact
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: text.headlineSmall?.copyWith(
                color: colors.onPrimaryContainer,
                fontWeight: FontWeight.w800,
              ),
              textAlign: compact ? TextAlign.center : TextAlign.start,
            ),
            if (institution != null && institution!.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.school_outlined,
                    size: 17,
                    color: colors.onPrimaryContainer,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      [institution, course]
                          .whereType<String>()
                          .where((v) => v.isNotEmpty)
                          .join(' • '),
                      style: text.bodyMedium?.copyWith(
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        );
        final edit = OutlinedButton.icon(
          onPressed: onEdit,
          style: OutlinedButton.styleFrom(
            foregroundColor: colors.onPrimaryContainer,
            side: BorderSide(
              color: colors.onPrimaryContainer.withValues(alpha: .5),
            ),
          ),
          icon: const Icon(AppIcons.editarPerfil),
          label: const Text('Editar perfil'),
        );
        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: avatar),
              const SizedBox(height: 16),
              details,
              const SizedBox(height: 20),
              edit,
            ],
          );
        }
        return Row(
          children: [
            avatar,
            const SizedBox(width: 20),
            Expanded(child: details),
            const SizedBox(width: 20),
            edit,
          ],
        );
      },
    );
  }
}

class _EditProfile extends StatelessWidget {
  final PerfilState profile;
  final PerfilController viewModel;
  const _EditProfile({required this.profile, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Editar informações',
          style: text.titleLarge?.copyWith(
            color: colors.onPrimaryContainer,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 18),
        _EditField(
          label: 'Nome',
          value: profile.nome,
          onChanged: viewModel.atualizarNome,
        ),
        const SizedBox(height: 12),
        _EditField(
          label: 'Instituição',
          value: profile.instituicao,
          onChanged: viewModel.atualizarInstituicao,
        ),
        const SizedBox(height: 12),
        _EditField(
          label: 'Curso',
          value: profile.curso,
          onChanged: viewModel.atualizarCurso,
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: viewModel.cancelarEdicao,
                child: const Text('Cancelar'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                onPressed: viewModel.salvarEdicao,
                child: const Text('Salvar alterações'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _EditField extends StatelessWidget {
  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  const _EditField({
    required this.label,
    required this.value,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) => TextFormField(
    initialValue: value,
    onChanged: onChanged,
    decoration: InputDecoration(labelText: label),
  );
}

class _UserAvatar extends StatelessWidget {
  final String name;
  const _UserAvatar({required this.name});
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return Semantics(
      image: true,
      label: 'Foto de perfil de $name',
      child: CircleAvatar(
        radius: 43,
        backgroundColor: colors.onPrimaryContainer.withValues(alpha: .12),
        child: Text(
          initials.isEmpty ? '?' : initials,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: colors.onPrimaryContainer,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _StatisticsGrid extends StatelessWidget {
  final int totalSimulacoes;
  final MetodoIrrigacao? metodoFavorito;

  const _StatisticsGrid({
    required this.totalSimulacoes,
    required this.metodoFavorito,
  });

  String? get _metodoIconAsset => switch (metodoFavorito) {
    MetodoIrrigacao.sulco => AppIrrigationIcons.metodoSulcos,
    MetodoIrrigacao.faixa => AppIrrigationIcons.metodoFaixas,
    MetodoIrrigacao.inundacao => AppIrrigationIcons.metodoInundacao,
    null => null,
  };

  @override
  Widget build(BuildContext context) {
    final favoritoLabel = metodoFavorito?.nomeNoPerfil ?? 'ainda não definido';
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns = constraints.maxWidth >= 520;
        final width = twoColumns
            ? (constraints.maxWidth - 12) / 2
            : constraints.maxWidth;
        return Semantics(
          label:
              '$totalSimulacoes simulações salvas. Método favorito: $favoritoLabel',
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: width,
                child: _StatCard(
                  value: totalSimulacoes.toString(),
                  label: 'Simulações salvas',
                  icon: AppIcons.estatisticas,
                  primary: true,
                ),
              ),
              SizedBox(
                width: width,
                child: _StatCard(
                  value: metodoFavorito?.nomeNoPerfil ?? '—',
                  label: 'Método favorito',
                  icon: AppIcons.simulations,
                  iconAsset: _metodoIconAsset,
                  primary: false,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData? icon;
  final String? iconAsset;
  final bool primary;
  const _StatCard({
    required this.value,
    required this.label,
    this.icon,
    this.iconAsset,
    required this.primary,
  }) : assert(icon != null || iconAsset != null);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = primary
        ? colors.onSecondaryContainer
        : colors.onTertiaryContainer;
    return Card(
      color: primary ? colors.secondaryContainer : colors.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: foreground.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: iconAsset != null
                  ? Center(
                      child: AppAssetIcon(
                        iconAsset!,
                        color: foreground,
                        size: 26,
                      ),
                    )
                  : Icon(icon, color: foreground),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: foreground.withValues(alpha: .78)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TutorialCard extends StatelessWidget {
  const _TutorialCard();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final content = Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(AppIcons.guiaDidatico, color: colors.onPrimaryContainer),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tutorial e ajuda',
                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Aprenda a operar o IrrigaSIM e consulte quando precisar.',
                style: text.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final button = FilledButton.icon(
      onPressed: () => context.push(AppRoutes.tutorial),
      icon: const Icon(AppIcons.guiaDidatico),
      label: const Text('Abrir tutorial'),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 560) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [content, const SizedBox(height: 16), button],
              );
            }
            return Row(
              children: [
                Expanded(child: content),
                const SizedBox(width: 20),
                button,
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PreferencesCard extends StatelessWidget {
  final PerfilState profile;
  final PerfilController viewModel;
  const _PreferencesCard({required this.profile, required this.viewModel});
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          _PreferenceSwitch(
            title: 'Tema escuro',
            description: 'Usa a paleta grafite e esmeralda',
            icon: AppIcons.temaEscuro,
            value: profile.temaEscuro,
            onChanged: viewModel.alternarTemaEscuro,
          ),
          const _InsetDivider(),
          _PreferenceSwitch(
            title: 'Alto contraste',
            description: 'Aumenta a separação entre elementos',
            icon: AppIcons.altoContraste,
            value: profile.altoContraste,
            onChanged: viewModel.alternarAltoContraste,
          ),
          const _InsetDivider(),
          _PreferenceSwitch(
            title: 'Texto em negrito',
            description: 'Reforça o peso de todos os textos',
            icon: AppIcons.textoNegrito,
            value: profile.textoNegrito,
            onChanged: viewModel.alternarTextoNegrito,
          ),
          const _InsetDivider(),
          _PreferenceSwitch(
            title: 'Reduzir animações',
            description: 'Diminui movimentos e transições',
            icon: AppIcons.animacoesReduzidas,
            value: profile.animacoesReduzidas,
            onChanged: viewModel.alternarAnimacoesReduzidas,
          ),
          const _InsetDivider(),
          _PreferenceSwitch(
            title: 'Leitor de tela',
            description: 'Fornece descrições mais detalhadas',
            icon: AppIcons.leitorDeTela,
            value: profile.modoLeitorTela,
            onChanged: viewModel.alternarModoLeitorTela,
          ),
          const _InsetDivider(),
          _FontSizeControl(
            value: profile.tamanhoFonte,
            onChanged: viewModel.definirTamanhoFonte,
          ),
        ],
      ),
    );
  }
}

class _PreferenceSwitch extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _PreferenceSwitch({
    required this.title,
    required this.description,
    required this.icon,
    required this.value,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      button: true,
      toggled: value,
      label: '$title. $description',
      onTap: () => onChanged(!value),
      // O Switch interno criaria um nó acionável sem rótulo próprio; o nó
      // externo concentra rótulo, estado e ação (WCAG 4.1.2 / eMAG).
      excludeSemantics: true,
      child: InkWell(
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: colors.onPrimaryContainer, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Switch(value: value, onChanged: onChanged),
            ],
          ),
        ),
      ),
    );
  }
}

class _FontSizeControl extends StatelessWidget {
  final TamanhoFonte value;
  final ValueChanged<TamanhoFonte> onChanged;
  const _FontSizeControl({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final options = TamanhoFonte.values;
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  AppIcons.tamanhoFonte,
                  color: colors.onPrimaryContainer,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tamanho da fonte', style: text.titleMedium),
                    Text(
                      'Ajusta o texto em todo o aplicativo',
                      style: text.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Slider(
            value: value.index.toDouble(),
            min: 0,
            max: (options.length - 1).toDouble(),
            divisions: options.length - 1,
            label: value.label,
            padding: const EdgeInsets.symmetric(vertical: 14),
            semanticFormatterCallback: (next) =>
                options[next.round().clamp(0, options.length - 1)].label,
            onChanged: (next) =>
                onChanged(options[next.round().clamp(0, options.length - 1)]),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  options.first.label,
                  style: text.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: Text(
                  options.last.label,
                  style: text.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InsetDivider extends StatelessWidget {
  const _InsetDivider();
  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, indent: 20, endIndent: 20);
}

class _AboutCard extends StatelessWidget {
  const _AboutCard();
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final intro = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: colors.tertiaryContainer,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                Icons.info_outline_rounded,
                color: colors.onTertiaryContainer,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sobre o IrrigaSim',
                    style: text.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Apoio à aprendizagem e à simulação de irrigação por '
                    'superfície.',
                    style: text.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const _InfoRow(label: 'Versão', value: _appVersion),
        const SizedBox(height: 14),
        _InfoRow(
          label: 'Instituição',
          value: 'UNIPAMPA - Campus Alegrete',
          onTap: () =>
              _openExternalUrl(context, 'https://unipampa.edu.br/alegrete/'),
        ),
      ],
    );

    final developers = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Desenvolvido por',
          style: text.labelLarge?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        _DeveloperLink(
          name: 'Eduardo Ferreira',
          username: '@ed-dferreira',
          onTap: () =>
              _openExternalUrl(context, 'https://github.com/ed-dferreira'),
        ),
        const SizedBox(height: 8),
        _DeveloperLink(
          name: 'Luan Martins',
          username: '@lowgue',
          onTap: () => _openExternalUrl(context, 'https://github.com/lowgue'),
        ),
      ],
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 700) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [intro, const SizedBox(height: 20), developers],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: intro),
                const SizedBox(width: 28),
                Expanded(flex: 2, child: developers),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _openExternalUrl(BuildContext context, String url) async {
    try {
      final opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (opened || !context.mounted) return;
    } catch (_) {
      if (!context.mounted) return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Não foi possível abrir o link.')),
    );
  }
}

class _DeveloperLink extends StatelessWidget {
  const _DeveloperLink({
    required this.name,
    required this.username,
    required this.onTap,
  });

  final String name;
  final String username;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      link: true,
      label: '$name, GitHub $username',
      child: Material(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          name,
                          style: text.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          username,
                          style: text.bodySmall?.copyWith(
                            color: colors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    AppIcons.abrirPerfilGitHub,
                    color: colors.primary,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback? onTap;
  const _InfoRow({required this.label, required this.value, this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final content = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(label, style: TextStyle(color: colors.onSurfaceVariant)),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w700),
            textAlign: TextAlign.end,
          ),
        ),
        if (onTap != null) ...[
          const SizedBox(width: 8),
          Icon(AppIcons.abrirLinkExterno, color: colors.primary, size: 20),
        ],
      ],
    );
    if (onTap == null) return content;
    return Semantics(
      link: true,
      button: true,
      label: '$label, $value',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: content,
          ),
        ),
      ),
    );
  }
}
