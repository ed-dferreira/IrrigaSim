import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:irrigasim/core/theme/app_icons.dart';
import 'package:irrigasim/features/cenarios/providers/scenario_providers.dart';
import 'package:irrigasim/features/perfil/viewmodels/perfil_controller.dart';

/// Aviso de privacidade (LGPD) e ação de exclusão dos dados locais.
///
/// O IrrigaSim não envia dados para servidores; ainda assim, o usuário deve
/// saber o que fica no dispositivo e poder apagar tudo quando quiser.
class PrivacidadeCard extends ConsumerWidget {
  const PrivacidadeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(
                    AppIcons.privacidade,
                    color: colors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Privacidade e dados',
                        style: text.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'O IrrigaSim funciona offline e não envia dados '
                        'pessoais para servidores. Não há login, telemetria '
                        'nem compartilhamento automático.',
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
            const SizedBox(height: 12),
            Theme(
              data: Theme.of(context)
                  .copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: 8),
                leading: Icon(AppIcons.avisoPrivacidade, color: colors.primary),
                title: Text(
                  'Aviso de privacidade (LGPD)',
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                children: const [_AvisoPrivacidade()],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Você pode remover seu perfil, suas preferências e todos os '
              'cenários salvos deste dispositivo a qualquer momento.',
              style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _confirmarExclusao(context, ref),
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.error,
                  side: BorderSide(color: colors.error.withValues(alpha: .6)),
                  minimumSize: const Size.fromHeight(48),
                ),
                icon: const Icon(AppIcons.apagarDados),
                label: const Text('Apagar meus dados'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmarExclusao(BuildContext context, WidgetRef ref) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final dialogColors = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: const Text('Apagar todos os dados?'),
          content: const Text(
            'Serão removidos deste dispositivo o perfil, as preferências de '
            'acessibilidade e todos os cenários salvos. Esta ação não pode '
            'ser desfeita.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: dialogColors.error,
                foregroundColor: dialogColors.onError,
              ),
              child: const Text('Apagar tudo'),
            ),
          ],
        );
      },
    );
    if (confirmado != true || !context.mounted) return;

    await ref.read(scenarioServiceProvider).excluirTodos();
    if (!context.mounted) return;
    await ref.read(perfilProvider.notifier).apagarDadosLocais();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Dados apagados deste dispositivo.')),
    );
  }
}

class _AvisoPrivacidade extends StatelessWidget {
  const _AvisoPrivacidade();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(left: 8, right: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _BlocoPrivacidade(
            titulo: 'Dados tratados',
            texto:
                'Nome, instituição e curso (todos opcionais), preferências de '
                'acessibilidade e cenários de simulação com seus resultados.',
          ),
          SizedBox(height: 12),
          _BlocoPrivacidade(
            titulo: 'Finalidade',
            texto:
                'Personalizar o aplicativo e manter seu histórico de '
                'simulações neste dispositivo.',
          ),
          SizedBox(height: 12),
          _BlocoPrivacidade(
            titulo: 'Armazenamento',
            texto:
                'Tudo fica no armazenamento local do aplicativo (SQLite e '
                'SharedPreferences). Não há sincronização em nuvem.',
          ),
          SizedBox(height: 12),
          _BlocoPrivacidade(
            titulo: 'Compartilhamento',
            texto:
                'Nenhum dado é transmitido automaticamente. A exportação em '
                'CSV ou PDF só acontece quando você escolhe salvar ou '
                'compartilhar o arquivo.',
          ),
          SizedBox(height: 12),
          _BlocoPrivacidade(
            titulo: 'Segurança',
            texto:
                'O banco local não é criptografado. Proteja o acesso ao '
                'dispositivo e faça backup das exportações que precisar.',
          ),
          SizedBox(height: 12),
          _BlocoPrivacidade(
            titulo: 'Seus direitos',
            texto:
                'Edite o perfil a qualquer momento, exclua cenários na aba '
                'Cenários e use "Apagar meus dados" para remover tudo.',
          ),
          SizedBox(height: 12),
          _BlocoPrivacidade(
            titulo: 'Responsabilidade',
            texto:
                'O IrrigaSim não coleta dados para os desenvolvedores. O '
                'tratamento fica sob responsabilidade de quem usa o aplicativo, '
                'conforme a LGPD (Lei nº 13.709/2018).',
          ),
        ],
      ),
    );
  }
}

class _BlocoPrivacidade extends StatelessWidget {
  final String titulo;
  final String texto;

  const _BlocoPrivacidade({required this.titulo, required this.texto});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: text.labelLarge?.copyWith(
            color: colors.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          texto,
          style: text.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}
