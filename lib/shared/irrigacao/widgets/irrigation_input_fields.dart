import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:irrigasim/shared/irrigacao/services/formatacao_numerica.dart';
import 'package:irrigasim/shared/irrigacao/widgets/irrigation_forms.dart';

/// Campo numérico comum às telas de projeto de irrigação.
///
/// O texto é mantido por um [TextEditingController] próprio: quando o valor
/// muda programaticamente (predefinição, dimensionamento por Criddle,
/// carregamento de cenário), o campo é atualizado desde que não esteja em
/// edição. Assim o usuário não perde o foco a cada tecla e a tela continua
/// refletindo o estado real.
class IrrigationNumberField extends StatefulWidget {
  const IrrigationNumberField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.unit,
    this.optional = false,
    this.allowZero = false,
    this.helper,
    this.validator,
    this.fieldKey,
    this.initialText,
  });

  final String label;
  final double? value;
  final String? unit;
  final bool optional;
  final bool allowZero;
  final String? helper;
  final String? Function(String?)? validator;
  final ValueChanged<String> onChanged;
  final Key? fieldKey;

  /// Texto inicial alternativo; quando nulo, o campo usa [value] formatado
  /// por [formatarNumero] (casas: 6, sem zeros finais).
  final String? initialText;

  @override
  State<IrrigationNumberField> createState() => _IrrigationNumberFieldState();
}

class _IrrigationNumberFieldState extends State<IrrigationNumberField> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  String get _textoDoValor =>
      widget.initialText ??
      (widget.value == null
          ? ''
          : formatarNumero(widget.value!, casas: 6, removerZerosFinais: true));

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _textoDoValor);
    _focusNode = FocusNode()..addListener(_aoMudarFoco);
  }

  @override
  void didUpdateWidget(covariant IrrigationNumberField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Chave lógica trocou: o campo representa outro dado e deve reler o valor.
    final trocouCampo = oldWidget.fieldKey != widget.fieldKey;
    final trocouValor =
        oldWidget.value != widget.value ||
        oldWidget.initialText != widget.initialText;
    if (trocouCampo || (trocouValor && !_focusNode.hasFocus)) {
      // O controller não pode notificar durante o build do pai.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _sincronizarTexto();
      });
    }
  }

  void _aoMudarFoco() {
    // Ao sair do campo, descarta uma digitação parcial que não virou estado.
    if (!_focusNode.hasFocus) _sincronizarTexto();
  }

  void _sincronizarTexto() {
    final proximo = _textoDoValor;
    if (_controller.text == proximo) return;
    _controller.value = TextEditingValue(
      text: proximo,
      selection: TextSelection.collapsed(offset: proximo.length),
    );
  }

  @override
  void dispose() {
    _focusNode.removeListener(_aoMudarFoco);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IrrigationLabeledField(
    label: widget.label,
    child: TextFormField(
      key: widget.fieldKey,
      controller: _controller,
      focusNode: _focusNode,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,.-]'))],
      decoration: InputDecoration(
        suffixText: widget.unit,
        helperText: widget.helper,
      ),
      onChanged: widget.onChanged,
      validator: widget.validator,
    ),
  );
}

/// Seletor comum às telas de projeto de irrigação.
class IrrigationSelectField<T> extends StatelessWidget {
  const IrrigationSelectField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.labelFor,
    required this.onChanged,
    this.expanded = true,
  });

  final String label;
  final T value;
  final List<T> options;
  final String Function(T) labelFor;
  final ValueChanged<T> onChanged;
  final bool expanded;

  @override
  Widget build(BuildContext context) => IrrigationLabeledField(
    label: label,
    child: DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: expanded,
      items: [
        for (final option in options)
          DropdownMenuItem<T>(
            value: option,
            child: Text(
              labelFor(option),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: (option) {
        if (option == null) return;
        onChanged(option);
      },
    ),
  );
}
