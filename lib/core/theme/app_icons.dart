import 'package:material_ui/material_ui.dart';

class AppIcons {
  AppIcons._();

  // ==================== MARCA & NAVEGAÇÃO ====================
  static const logoApp = Icons.water_drop_rounded;
  static const navSimulacao = Icons.water_drop_rounded;
  static const navCenarios = Icons.assignment_rounded;
  static const navPerfil = Icons.person_rounded;

  // ==================== MÉTODOS DE IRRIGAÇÃO ====================
  static const sulco = Icons.agriculture_rounded;
  static const faixa = Icons.straighten_rounded;
  static const inundacao = Icons.water_rounded;

  // ==================== TUTORIAL / GUIA DIDÁTICO ====================
  static const guiaDidatico = Icons.menu_book_rounded;
  static const saudacao = Icons.waving_hand_rounded;
  static const pularTutorial = Icons.bolt_rounded;

  // ==================== PRESET DE SOLO (Kostiakov-Lewis) ====================
  static const soloArenoso = Icons.grain_rounded;
  static const soloFranco = Icons.layers_rounded;
  static const soloArgiloso = Icons.terrain_rounded;

  // ==================== AÇÕES DE SIMULAÇÃO ====================
  static const simular = Icons.play_arrow_rounded;
  static const executarSimulacao = Icons.rocket_launch_rounded;
  static const resumoConfiguracao = Icons.summarize_rounded;
  static const declividade = Icons.straighten_rounded;

  // ==================== RESULTADOS & FEEDBACK ====================
  static const desempenhoExcelente = Icons.emoji_events_rounded;
  static const atencao = Icons.warning_rounded;
  static const salvarCenario = Icons.save_rounded;
  static const sucesso = Icons.check_circle_rounded;
  static const exportarDados = Icons.download_rounded;
  static const balancoHidrico = Icons.donut_large_rounded;
  static const curvaAvanco = Icons.show_chart_rounded;
  static const perfilInfiltracao = Icons.area_chart_rounded;
  static const recomendacao = Icons.lightbulb_rounded;

  // ==================== STATUS DE RESULTADO ====================
  // Sucesso e atenção reutilizam AppIcons.sucesso/atencao; apenas o
  // bloqueio tem ícone próprio (junto com sucesso, define os três estados).
  static const statusBloqueio = Icons.cancel_rounded;

  // ==================== PROJETO DE IRRIGAÇÃO ====================
  static const projetoArea = Icons.landscape_rounded;
  static const projetoSulco = Icons.agriculture_rounded;
  static const projetoSolo = Icons.layers_rounded;
  static const projetoCultura = Icons.eco_rounded;
  static const projetoClima = Icons.cloud_rounded;
  static const climaSolar = Icons.wb_sunny_outlined;
  static const projetoEnsaio = Icons.science_rounded;
  static const projetoOperacao = Icons.tune_rounded;
  static const projetoRevisao = Icons.fact_check_rounded;
  static const projetoCalcular = Icons.calculate_rounded;
  static const etapasAnteriores = Icons.chevron_left_rounded;
  static const etapasSeguintes = Icons.chevron_right_rounded;
  static const terreno = Icons.grid_on_rounded;
  static const relatorio = Icons.description_rounded;
  static const duplicar = Icons.content_copy_rounded;
  static const comparar = Icons.compare_arrows_rounded;
  static const lamina = Icons.straighten_rounded;
  static const indicadores = Icons.bar_chart_rounded;
  static const oportunidade = Icons.timer_rounded;

  // ==================== HISTÓRICO DE CENÁRIOS ====================
  static const importarCenario = Icons.upload_file_rounded;
  static const novoCenario = Icons.add_rounded;
  static const criarNovaSimulacao = Icons.add_circle_rounded;
  static const dataSalvamento = Icons.calendar_today_rounded;
  static const visualizarCenario = Icons.visibility_rounded;
  static const excluirCenario = Icons.delete_rounded;

  // ==================== PERFIL & AUTENTICAÇÃO ====================
  static const editarPerfil = Icons.edit_rounded;
  static const fecharErro = Icons.close_rounded;

  // ==================== CONFIGURAÇÕES DE ACESSIBILIDADE ====================
  static const temaEscuro = Icons.dark_mode_rounded;
  static const altoContraste = Icons.contrast_rounded;
  static const textoNegrito = Icons.format_bold_rounded;
  static const animacoesReduzidas = Icons.slow_motion_video_rounded;
  static const leitorDeTela = Icons.record_voice_over_rounded;
  static const tamanhoFonte = Icons.format_size_rounded;
  static const estatisticas = Icons.insights_rounded;
  static const privacidade = Icons.shield_outlined;
  static const avisoPrivacidade = Icons.policy_outlined;
  static const apagarDados = Icons.delete_forever_rounded;
  static const abrirChangelog = Icons.open_in_new_rounded;
  static const abrirPerfilGitHub = Icons.open_in_new_rounded;
  static const abrirLinkExterno = Icons.open_in_new_rounded;

  // ==================== ÍCONES GENÉRICOS ====================
  static const home = Icons.home_rounded;
  static const simulations = Icons.science_rounded;
  static const history = Icons.history_rounded;
  static const profile = Icons.person_rounded;
  static const waterDrop = Icons.water_drop_rounded;
  static const furrow = Icons.call_made_rounded;
  static const border = Icons.horizontal_rule_rounded;
  static const basin = Icons.grid_view_rounded;
  static const chart = Icons.bar_chart_rounded;
  static const save = Icons.save_rounded;
  static const delete = Icons.delete_rounded;
  static const warning = Icons.warning_rounded;
  static const success = Icons.check_circle_rounded;
  static const error = Icons.error_rounded;
}
