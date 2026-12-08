import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:irrigasim/app/router/app_routes.dart';
import 'package:irrigasim/core/theme/app_colors.dart';
import 'package:irrigasim/core/theme/app_irrigation_icons.dart';
import 'package:irrigasim/core/widgets/app_asset_icon.dart';
import 'package:irrigasim/features/irrigacao_sulcos/models/tipo_sulco_info.dart';
import 'package:irrigasim/features/irrigacao_sulcos/models/tabela_corrugados.dart';
import 'package:irrigasim/features/irrigacao_sulcos/viewmodels/controlador_parametros_sulco.dart';

class TipoSulcoScreen extends ConsumerWidget {
  const TipoSulcoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tipoSelecionado = ref.watch(provedorParametrosSulco).tipoSulco;

    return Scaffold(
      appBar: AppBar(title: const Text('Tipo de Sulco')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                'Selecione o Tipo de Sulco',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Escolha o tipo de sulco mais adequado para suas condições de terreno e cultura.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            if (tipoSelecionado == TipoSulco.sulcos_corrugados) ...[
              OutlinedButton(
                onPressed: () => _consultarCorrugados(context),
                child: const Text('Consultar tabela de corrugados (p.9)'),
              ),
              const SizedBox(height: 8),
            ],
            Expanded(
              child: ListView.separated(
                itemCount: TipoSulco.values.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final tipo = TipoSulco.values[index];
                  return _TipoSulcoCard(
                    tipo: tipo,
                    onTap: () => _open(context, ref, tipo),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, WidgetRef ref, TipoSulco tipo) {
    ref.read(provedorParametrosSulco.notifier).definirTipoSulco(tipo);
    context.push(AppRoutes.sulcosProjeto);
  }

  void _consultarCorrugados(BuildContext context) {
    var raiz = RaizCorrugado.profunda;
    var textura = TexturaCorrugado.fina;
    var declive = 2;
    showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final dimensao = TabelaCorrugados.consultar(
            raiz: raiz,
            declivePercent: declive,
            textura: textura,
          );
          return AlertDialog(
            title: const Text('Corrugados · tabela p.9'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<RaizCorrugado>(
                    initialValue: raiz,
                    decoration: const InputDecoration(labelText: 'Raízes'),
                    items: RaizCorrugado.values
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(
                              value == RaizCorrugado.profunda
                                  ? 'Profundas'
                                  : 'Rasas',
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => raiz = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: declive,
                    decoration: const InputDecoration(labelText: 'Declive (%)'),
                    items: [2, 4, 6, 8, 10, 12]
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text('$value%'),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => declive = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<TexturaCorrugado>(
                    initialValue: textura,
                    decoration: const InputDecoration(labelText: 'Textura'),
                    items: TexturaCorrugado.values
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(switch (value) {
                              TexturaCorrugado.fina => 'Fina',
                              TexturaCorrugado.media => 'Média',
                              TexturaCorrugado.grossa => 'Grossa',
                            }),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => textura = value);
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    dimensao == null
                        ? 'Célula não informada na aula.'
                        : 'Comprimento: ${dimensao.comprimentoM.toStringAsFixed(0)} m · '
                              'Espaçamento: ${dimensao.espacamentoM.toStringAsFixed(2)} m',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Consulta literal para 2–12%; sem interpolação até 15%.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Fechar'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TipoSulcoCard extends StatelessWidget {
  const _TipoSulcoCard({required this.tipo, required this.onTap});

  final TipoSulco tipo;
  final VoidCallback onTap;

  Color get _color => AppColors.sulco;

  String get _iconAsset => switch (tipo) {
    TipoSulco.sulcos_comuns => AppIrrigationIcons.sulcoComum,
    TipoSulco.sulcos_contorno => AppIrrigationIcons.sulcoContorno,
    TipoSulco.sulcos_corrugados => AppIrrigationIcons.sulcoCorrugado,
    TipoSulco.sulcos_nivel_tabuleiros =>
      AppIrrigationIcons.sulcoNivelTabuleiros,
    TipoSulco.sulcos_nivel_fechados => AppIrrigationIcons.sulcoNivelFechados,
    TipoSulco.sulcos_em_zigue_zague => AppIrrigationIcons.sulcoZigueZague,
  };

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final info = TipoSulcoInfo.para(tipo);

    return Semantics(
      label: 'Tipo de sulco: ${tipo.displayName}. ${tipo.descricao}',
      button: true,
      child: Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: _color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: AppAssetIcon(_iconAsset, color: _color, size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tipo.displayName,
                        style: textTheme.titleMedium?.copyWith(
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tipo.descricao,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          _InfoChip(
                            label: 'Declividade',
                            value: info.declividade.faixaIdealLabel,
                          ),
                          _InfoChip(
                            label: 'Comprimento',
                            value: info.comprimentoFaixa,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$label: $value',
        style: Theme.of(context).textTheme.labelSmall,
      ),
    );
  }
}
