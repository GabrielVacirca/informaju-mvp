import 'package:flutter/material.dart';
import '../../core/theme.dart';

/// Campo de busca acessível empilhado com botão de busca para mobile
class CampoBusca extends StatefulWidget {
  final ValueChanged<String> onBuscar;
  final ValueChanged<String>? onChanged;
  final String? termoInicial;
  final bool permiteBuscaVazia;

  const CampoBusca({
    super.key,
    required this.onBuscar,
    this.onChanged,
    this.termoInicial,
    this.permiteBuscaVazia = false,
  });

  @override
  State<CampoBusca> createState() => _CampoBuscaState();
}

class _CampoBuscaState extends State<CampoBusca> {
  late final TextEditingController _controller;
  String? _erroValidacao;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.termoInicial ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _executarBusca() {
    final texto = _controller.text.trim();
    if (texto.isEmpty && !widget.permiteBuscaVazia) {
      setState(() {
        _erroValidacao = 'Por favor, digite o que você procura.';
      });
      return;
    }

    setState(() {
      _erroValidacao = null;
    });
    FocusScope.of(context).unfocus();
    widget.onBuscar(texto);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'O que você está procurando?',
          style: TextStyle(
            fontSize: 20.0,
            fontWeight: FontWeight.w600,
            color: AppTheme.textDark,
          ),
        ),
        const SizedBox(height: 8.0),
        TextField(
          controller: _controller,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _executarBusca(),
          onChanged: (valor) {
            if (_erroValidacao != null) {
              setState(() => _erroValidacao = null);
            }
            widget.onChanged?.call(valor);
          },
          style: const TextStyle(
            fontSize: 18.0,
            color: AppTheme.textDark,
          ),
          decoration: InputDecoration(
            hintText: 'Ex: CRAS, idoso, cesta básica...',
            errorText: _erroValidacao,
            errorStyle: const TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.w600,
              color: AppTheme.coral,
            ),
          ),
        ),
        const SizedBox(height: 6.0),
        const Text(
          'Digite uma palavra simples para encontrar o serviço certo.',
          style: TextStyle(
            fontSize: 16.0,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 12.0),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56.0),
          child: ElevatedButton(
            onPressed: _executarBusca,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryTeal,
              foregroundColor: AppTheme.paper,
              padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 14.0),
              textStyle: const TextStyle(
                fontSize: 18.0,
                fontWeight: FontWeight.w600,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6.0),
              ),
            ),
            child: const Text('Buscar'),
          ),
        ),
      ],
    );
  }
}
