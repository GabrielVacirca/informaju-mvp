import 'package:flutter/material.dart';
import '../../../core/theme.dart';
import '../../../data/datasources/catalogo_api_client.dart';
import '../../../data/models/necessidade_busca.dart';
import '../common/badge_data_atualizacao.dart';

/// Painel acessível de descoberta de serviços a partir da necessidade em linguagem natural (MVP-11).
/// Consome `POST /api/v1/servicos/busca-necessidade` com transparência de IA e suporte a `FALLBACK_TEXTUAL`.
class PainelBuscaNecessidade extends StatefulWidget {
  final CatalogoApiClient apiClient;
  final ValueChanged<ServicoRecomendado> onSelecionarServico;
  final String relatoInicial;
  final NecessidadeBuscaResponse? resultadoInicial;
  final void Function(String relato, NecessidadeBuscaResponse? resultado)?
      onEstadoAlterado;

  const PainelBuscaNecessidade({
    super.key,
    required this.apiClient,
    required this.onSelecionarServico,
    this.relatoInicial = '',
    this.resultadoInicial,
    this.onEstadoAlterado,
  });

  @override
  State<PainelBuscaNecessidade> createState() => _PainelBuscaNecessidadeState();
}

class _PainelBuscaNecessidadeState extends State<PainelBuscaNecessidade> {
  static const String _avisoTransparenciaPadrao =
      'Esta orientação foi sugerida por inteligência artificial para ajudar você a encontrar o serviço certo. O InformAju não substitui o atendimento oficial. Confirme sempre nos locais indicados.';

  static final RegExp _regexAlfanumerico = RegExp(r'[\p{L}\p{N}]', unicode: true);

  late final TextEditingController _controller;
  final FocusNode _focusNodeCampo = FocusNode();

  NecessidadeBuscaResponse? _resultado;
  bool _carregando = false;
  String? _erroValidacao;
  String? _erroBusca;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.relatoInicial);
    _resultado = widget.resultadoInicial;
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNodeCampo.dispose();
    super.dispose();
  }

  String? _validarRelato(String texto) {
    final limpo = texto.replaceAll(RegExp(r'\s+'), ' ').trim();
    final qtdAlfanumericos = _regexAlfanumerico.allMatches(limpo).length;

    if (limpo.isEmpty || qtdAlfanumericos < 3) {
      setState(() {
        _erroValidacao =
            'Conte com pelo menos 3 letras o que você precisa para que possamos ajudar.';
      });
      _focusNodeCampo.requestFocus();
      return null;
    }

    if (limpo.length > 500) {
      setState(() {
        _erroValidacao = 'Use um relato mais curto, com até 500 caracteres.';
      });
      _focusNodeCampo.requestFocus();
      return null;
    }

    return limpo;
  }

  Future<void> _executarBusca(String textoValidado) async {
    setState(() {
      _erroValidacao = null;
      _erroBusca = null;
      _carregando = true;
    });

    try {
      final resposta = await widget.apiClient.buscarPorNecessidade(textoValidado);
      if (!mounted) return;
      setState(() {
        _resultado = resposta;
        _carregando = false;
      });
      widget.onEstadoAlterado?.call(_controller.text, resposta);
    } on CatalogoApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        if (e.statusCode == 400 || e.statusCode == 422) {
          _erroValidacao = e.message;
        } else {
          _erroBusca = e.message;
        }
      });
      if (e.statusCode == 400 || e.statusCode == 422) {
        _focusNodeCampo.requestFocus();
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _erroBusca =
            'Não foi possível buscar orientações no momento. Tente novamente em alguns instantes.';
      });
    }
  }

  void _submeter() {
    final validado = _validarRelato(_controller.text);
    if (validado == null) return;
    FocusScope.of(context).unfocus();
    _executarBusca(validado);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Prefere explicar com suas palavras? Conte o que você precisa.',
          style: TextStyle(
            fontSize: 18.0,
            color: AppTheme.textDark,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 16.0),
        TextField(
          controller: _controller,
          focusNode: _focusNodeCampo,
          minLines: 3,
          maxLines: 5,
          maxLength: 500,
          textInputAction: TextInputAction.newline,
          style: const TextStyle(
            fontSize: 18.0,
            color: AppTheme.textDark,
            height: 1.5,
          ),
          decoration: const InputDecoration(
            labelText: 'Conte o que você precisa',
            hintText:
                'Ex.: Minha mãe tem 68 anos e precisa de remédios para pressão sem pagar...',
            alignLabelWithHint: true,
          ),
          buildCounter: (
            _, {
            required currentLength,
            required isFocused,
            required maxLength,
          }) =>
              const SizedBox.shrink(),
          onChanged: (valor) {
            setState(() {
              if (_erroValidacao != null) {
                _erroValidacao = null;
              }
            });
            widget.onEstadoAlterado?.call(valor, _resultado);
          },
        ),
        const SizedBox(height: 8.0),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12.0,
          runSpacing: 4.0,
          children: [
            const Text(
              'Escreva sua situação como contaria para um atendente.',
              style: TextStyle(
                fontSize: 15.0,
                color: AppTheme.textSecondary,
                height: 1.4,
              ),
            ),
            Text(
              '${_controller.text.length} / 500 caracteres',
              style: const TextStyle(
                fontSize: 15.0,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ),
        if (_erroValidacao != null) ...[
          const SizedBox(height: 10.0),
          Semantics(
            liveRegion: true,
            child: Text(
              _erroValidacao!,
              style: const TextStyle(
                fontSize: 16.0,
                fontWeight: FontWeight.w600,
                color: AppTheme.alertForeground,
                height: 1.4,
              ),
            ),
          ),
        ],
        const SizedBox(height: 14.0),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56.0),
          child: ElevatedButton.icon(
            onPressed: _carregando ? null : _submeter,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(48.0, 56.0),
              backgroundColor: AppTheme.primaryDark,
              foregroundColor: AppTheme.paper,
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 14.0,
              ),
            ),
            icon: const ExcludeSemantics(
              child: Icon(Icons.lightbulb_outline_rounded, size: 22.0),
            ),
            label: Text(
              _carregando ? 'Buscando orientação...' : 'Buscar orientação',
              textAlign: TextAlign.center,
            ),
          ),
        ),
        if (_carregando) ...[
          const SizedBox(height: 20.0),
          _buildCarregando(),
        ],
        if (!_carregando && _erroBusca != null) ...[
          const SizedBox(height: 20.0),
          _buildErro(),
        ],
        if (!_carregando && _erroBusca == null && _resultado != null) ...[
          const SizedBox(height: 24.0),
          _buildResultados(_resultado!),
        ],
      ],
    );
  }

  Widget _buildCarregando() {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(20.0),
        decoration: const BoxDecoration(
          color: AppTheme.neutralSurface,
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(8.0),
            bottomRight: Radius.circular(8.0),
          ),
          border: Border(
            left: BorderSide(color: AppTheme.primaryTeal, width: 4.0),
          ),
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 24.0,
              height: 24.0,
              child: CircularProgressIndicator(
                strokeWidth: 3.0,
                color: AppTheme.primaryTeal,
              ),
            ),
            SizedBox(width: 14.0),
            Expanded(
              child: Text(
                'Analisando sua necessidade para encontrar os serviços certos...',
                style: TextStyle(
                  fontSize: 17.0,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textDark,
                  height: 1.45,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErro() {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(20.0),
        decoration: const BoxDecoration(
          color: AppTheme.alertBackground,
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(8.0),
            bottomRight: Radius.circular(8.0),
          ),
          border: Border(
            left: BorderSide(color: AppTheme.alertBorder, width: 4.0),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: const Text(
                'Não foi possível concluir a busca agora',
                style: TextStyle(
                  fontSize: 20.0,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                  height: 1.3,
                ),
              ),
            ),
            const SizedBox(height: 8.0),
            Text(
              _erroBusca!,
              style: const TextStyle(
                fontSize: 17.0,
                color: AppTheme.textDark,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16.0),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56.0),
              child: ElevatedButton.icon(
                onPressed: _submeter,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(48.0, 56.0),
                  backgroundColor: AppTheme.primaryTeal,
                  foregroundColor: AppTheme.paper,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18.0,
                    vertical: 14.0,
                  ),
                ),
                icon: const ExcludeSemantics(
                  child: Icon(Icons.refresh_rounded, size: 22.0),
                ),
                label: const Text('Tentar novamente'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultados(NecessidadeBuscaResponse resultado) {
    final aviso = resultado.avisoTransparencia.trim().isNotEmpty
        ? resultado.avisoTransparencia.trim()
        : _avisoTransparenciaPadrao;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20.0),
          decoration: const BoxDecoration(
            color: AppTheme.primarySoft,
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(8.0),
              bottomRight: Radius.circular(8.0),
            ),
            border: Border(
              left: BorderSide(color: AppTheme.orientacaoBorder, width: 4.0),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ExcludeSemantics(
                    child: Padding(
                      padding: EdgeInsets.only(top: 3.0),
                      child: Icon(
                        Icons.auto_awesome_outlined,
                        color: AppTheme.primaryDark,
                        size: 24.0,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10.0),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: const Text(
                        'Orientação sugerida para sua necessidade',
                        style: TextStyle(
                          fontSize: 22.0,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryDark,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (resultado.orientacaoGeral.trim().isNotEmpty) ...[
                const SizedBox(height: 10.0),
                Text(
                  resultado.orientacaoGeral,
                  style: const TextStyle(
                    fontSize: 18.0,
                    color: AppTheme.textDark,
                    height: 1.55,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (resultado.isFallbackTextual) ...[
          const SizedBox(height: 14.0),
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: const BoxDecoration(
              color: AppTheme.controlSurface,
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(8.0),
                bottomRight: Radius.circular(8.0),
              ),
              border: Border(
                left: BorderSide(color: AppTheme.primaryDark, width: 4.0),
              ),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: Padding(
                    padding: EdgeInsets.only(top: 2.0),
                    child: Icon(
                      Icons.info_outline_rounded,
                      color: AppTheme.primaryDark,
                      size: 22.0,
                    ),
                  ),
                ),
                SizedBox(width: 10.0),
                Expanded(
                  child: Text(
                    'Busca realizada diretamente no catálogo oficial de serviços de Aracaju.',
                    style: TextStyle(
                      fontSize: 16.0,
                      color: AppTheme.textDark,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18.0),
        if (resultado.servicosRecomendados.isEmpty)
          Container(
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              color: AppTheme.neutralSurface,
              borderRadius: BorderRadius.circular(8.0),
              border: Border.all(color: AppTheme.divider, width: 1.0),
            ),
            child: const Text(
              'Não encontramos um serviço específico para essa descrição. Tente explicar com outras palavras ou use a busca por palavra-chave.',
              style: TextStyle(
                fontSize: 18.0,
                color: AppTheme.textDark,
                height: 1.5,
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: resultado.servicosRecomendados.length,
            separatorBuilder: (_, _) => const SizedBox(height: 16.0),
            itemBuilder: (context, index) {
              return _buildCardServicoRecomendado(
                resultado.servicosRecomendados[index],
              );
            },
          ),
        const SizedBox(height: 18.0),
        Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: AppTheme.neutralSurface,
            borderRadius: BorderRadius.circular(8.0),
            border: Border.all(color: AppTheme.divider, width: 1.0),
          ),
          child: Text(
            aviso,
            style: const TextStyle(
              fontSize: 15.0,
              color: AppTheme.textSecondary,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCardServicoRecomendado(ServicoRecomendado servico) {
    final orgaoTexto = servico.orgaoNome.isNotEmpty
        ? (servico.orgaoEsfera.isNotEmpty
            ? '${servico.orgaoNome} • Esfera ${servico.orgaoEsfera.toLowerCase()}'
            : servico.orgaoNome)
        : 'Órgão público responsável';

    final temBadgeData =
        (servico.dataAtualizacaoFormatada?.trim().isNotEmpty ?? false) ||
            (servico.rotuloAtualizacao?.trim().isNotEmpty ?? false) ||
            (servico.publicadaEm?.trim().isNotEmpty ?? false);

    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: AppTheme.paper,
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: AppTheme.divider, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            header: true,
            child: Text(
              servico.nome,
              style: const TextStyle(
                fontSize: 22.0,
                fontWeight: FontWeight.w600,
                color: AppTheme.textDark,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(height: 6.0),
          Text(
            orgaoTexto,
            style: const TextStyle(
              fontSize: 16.0,
              color: AppTheme.textSecondary,
              height: 1.4,
            ),
          ),
          if (temBadgeData) ...[
            const SizedBox(height: 10.0),
            BadgeDataAtualizacao(
              dataAtualizacaoFormatada: servico.dataAtualizacaoFormatada,
              rotuloAtualizacao: servico.rotuloAtualizacao,
              publicadaEm: servico.publicadaEm,
            ),
          ],
          const SizedBox(height: 12.0),
          Text(
            servico.explicacaoBreve,
            style: const TextStyle(
              fontSize: 18.0,
              color: AppTheme.textDark,
              height: 1.5,
            ),
          ),
          if (servico.motivoRecomendacao.trim().isNotEmpty) ...[
            const SizedBox(height: 14.0),
            Container(
              padding: const EdgeInsets.all(14.0),
              decoration: const BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(6.0),
                  bottomRight: Radius.circular(6.0),
                ),
                border: Border(
                  left: BorderSide(color: AppTheme.primaryTeal, width: 4.0),
                ),
              ),
              child: Text.rich(
                TextSpan(
                  style: const TextStyle(
                    fontSize: 16.0,
                    color: AppTheme.textDark,
                    height: 1.45,
                  ),
                  children: [
                    const TextSpan(
                      text: 'Por que foi sugerido: ',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                    TextSpan(text: servico.motivoRecomendacao),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16.0),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56.0),
            child: TextButton(
              onPressed: () => widget.onSelecionarServico(servico),
              style: TextButton.styleFrom(
                minimumSize: const Size(48.0, 56.0),
                backgroundColor: AppTheme.primarySoft,
                foregroundColor: AppTheme.primaryDark,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 14.0,
                ),
                textStyle: const TextStyle(
                  fontSize: 17.0,
                  fontWeight: FontWeight.w600,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6.0),
                ),
              ),
              child: Text(
                'Ver detalhes do serviço',
                semanticsLabel: 'Ver detalhes do serviço: ${servico.nome}',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
