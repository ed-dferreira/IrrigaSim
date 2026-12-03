/// Ícones ilustrados dos métodos de irrigação e dos tipos de sulco.
///
/// Os arquivos vêm do pacote criado para o IrrigaSIM e são desenhados em
/// traço; o widget [AppAssetIcon] aplica a cor do tema em tempo de execução.
class AppIrrigationIcons {
  AppIrrigationIcons._();

  static const _base = 'assets/icons/irrigacao';

  // ==================== MÉTODOS DE IRRIGAÇÃO ====================
  static const metodoSulcos = '$_base/metodo_sulcos.png';
  static const metodoFaixas = '$_base/metodo_faixas.png';
  static const metodoInundacao = '$_base/metodo_inundacao.png';

  // ==================== TIPOS DE SULCO ====================
  static const sulcoComum = '$_base/sulco_comum.png';
  static const sulcoContorno = '$_base/sulco_contorno.png';
  static const sulcoCorrugado = '$_base/sulco_corrugado.png';
  static const sulcoNivelTabuleiros = '$_base/sulco_nivel_tabuleiros.png';
  static const sulcoNivelFechados = '$_base/sulco_nivel_fechados.png';
  static const sulcoZigueZague = '$_base/sulco_zigue_zague.png';
}
