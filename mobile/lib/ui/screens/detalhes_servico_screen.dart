import 'package:flutter/material.dart';

import '../../core/services/abridor_link_externo.dart';
import '../../core/services/compartilhador_orientacao.dart';
import '../../core/services/compartilhamento_formatter.dart';
import '../../core/theme.dart';
import '../../data/datasources/catalogo_api_client.dart';
import '../../data/models/detalhe_servico.dart';
import '../../data/models/servico_resumo.dart';
import '../widgets/cabecalho_acesso.dart';
import '../widgets/detalhes/aviso_fonte_banner.dart';
import '../widgets/detalhes/bloco_conteudo.dart';
import '../widgets/detalhes/feedback_detalhes.dart';
import '../widgets/detalhes/orientacao_linguagem_simples_card.dart';
import '../widgets/detalhes/secao_explicacao.dart';
import '../widgets/detalhes/secao_fontes_oficiais.dart';

enum _EstadoDetalhes { carregando, sucesso, naoEncontrado, erro }

/// Tela acessível de Detalhes do Serviço Público (Onda 1 / ADR-021)
class DetalhesServicoScreen extends StatefulWidget {
  final String servicoId;
  final ServicoResumo? servicoResumo;
  final CatalogoApiClient? apiClient;
  final AbridorLinkExterno? abridorLink;
  final CompartilhadorOrientacao? compartilhador;

  const DetalhesServicoScreen({
    super.key,
    required this.servicoId,
    this.servicoResumo,
    this.apiClient,
    this.abridorLink,
    this.compartilhador,
  });

  @override
  State<DetalhesServicoScreen> createState() => _DetalhesServicoScreenState();
}

class _DetalhesServicoScreenState extends State<DetalhesServicoScreen> {
  late final CatalogoApiClient _client;
  late final AbridorLinkExterno _abridorLink;
  late final CompartilhadorOrientacao _compartilhador;
  final FocusNode _focusNodeCompartilhar = FocusNode();
  bool _compartilhando = false;

  _EstadoDetalhes _estado = _EstadoDetalhes.carregando;
  DetalheServico? _detalhe;
  String _mensagemErro = '';

  @override
  void initState() {
    super.initState();
    _client = widget.apiClient ?? CatalogoApiClient();
    _abridorLink = widget.abridorLink ?? const AbridorLinkExternoLauncher();
    _compartilhador = widget.compartilhador ?? const CompartilhadorOrientacaoNativo();
    _carregarDetalhes();
  }

  @override
  void dispose() {
    _focusNodeCompartilhar.dispose();
    if (widget.apiClient == null) {
      _client.dispose();
    }
    super.dispose();
  }

  Future<void> _carregarDetalhes() async {
    setState(() {
      _estado = _EstadoDetalhes.carregando;
    });

    try {
      final resultado = await _client.obterDetalhesServico(widget.servicoId);
      if (!mounted) return;
      setState(() {
        _detalhe = resultado;
        _estado = _EstadoDetalhes.sucesso;
      });
    } on CatalogoApiException catch (e) {
      if (!mounted) return;
      setState(() {
        if (e.statusCode == 404 || e.statusCode == 400) {
          _estado = _EstadoDetalhes.naoEncontrado;
        } else {
          _mensagemErro = e.message;
          _estado = _EstadoDetalhes.erro;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _mensagemErro = 'Não foi possível carregar as informações no momento. Tente novamente.';
        _estado = _EstadoDetalhes.erro;
      });
    }
  }

  void _voltar() {
    Navigator.of(context).pop();
  }

  Future<void> _abrirLink(String url) async {
    final sucesso = await _abridorLink.abrir(url);
    if (!sucesso && mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Não foi possível abrir o link oficial no navegador. Tente novamente mais tarde.',
            style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.w600),
          ),
          backgroundColor: AppTheme.primaryDark,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 6),
          action: SnackBarAction(
            label: 'Fechar',
            textColor: Colors.white,
            onPressed: () {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
            },
          ),
        ),
      );
    }
  }

  Future<void> _compartilharOrientacao() async {
    if (_compartilhando || _detalhe == null) return;

    setState(() {
      _compartilhando = true;
    });

    try {
      final texto = CompartilhamentoFormatter.formatar(_detalhe!);

      Rect? sharePositionOrigin;
      final renderBox = context.findRenderObject() as RenderBox?;
      if (renderBox != null && renderBox.hasSize) {
        final size = renderBox.size;
        sharePositionOrigin = renderBox.localToGlobal(Offset.zero) & size;
      }

      final resultado = await _compartilhador.compartilhar(
        texto,
        assunto: 'InformAju: ${_detalhe!.nome}',
        sharePositionOrigin: sharePositionOrigin,
      );

      if (!mounted) return;

      if (resultado.status == StatusCompartilhamento.copiado &&
          resultado.mensagemFeedback != null) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              resultado.mensagemFeedback!,
              style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.w600),
            ),
            backgroundColor: AppTheme.primaryDark,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
          ),
        );
      } else if (resultado.status == StatusCompartilhamento.indisponivel &&
          resultado.mensagemFeedback != null) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              resultado.mensagemFeedback!,
              style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.w600),
            ),
            backgroundColor: AppTheme.alertOutline,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 6),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _compartilhando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CabecalhoAcesso(),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 16.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Botão Voltar no Topo sem seta duplicada e sem altura fixa
                    Align(
                      alignment: Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48.0),
                        child: TextButton.icon(
                          onPressed: _voltar,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12.0,
                              vertical: 12.0,
                            ),
                          ),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: AppTheme.primaryDark,
                          ),
                          label: const Text(
                            'Voltar aos resultados',
                            semanticsLabel: 'Voltar aos resultados da busca',
                            style: TextStyle(
                              fontSize: 16.0,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryDark,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    _buildCorpo(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCorpo() {
    switch (_estado) {
      case _EstadoDetalhes.carregando:
        return const FeedbackDetalhes.carregando();

      case _EstadoDetalhes.naoEncontrado:
        return FeedbackDetalhes.naoEncontrado(onVoltar: _voltar);

      case _EstadoDetalhes.erro:
        return FeedbackDetalhes.erro(
          mensagem: _mensagemErro,
          onTentarNovamente: _carregarDetalhes,
          onVoltar: _voltar,
        );

      case _EstadoDetalhes.sucesso:
        final detalhe = _detalhe!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Aviso de Fonte Oficial Desatualizada (ADR-017)
            if (detalhe.temAvisoFonteDesatualizada &&
                detalhe.referenciasComFalha.isNotEmpty) ...[
              AvisoFonteBanner(
                referenciasAfetadas: detalhe.referenciasComFalha,
                dataPublicadaEm: detalhe.publicadaEm,
              ),
              const SizedBox(height: 20.0),
            ],

            // Seção de Apresentação e Explicação
            SecaoExplicacao(detalhe: detalhe),
            const SizedBox(height: 16.0),

            // Orientação em Linguagem Simples sob demanda (Onda 5 / MVP-12 / CT-O5-10)
            OrientacaoLinguagemSimplesCard(
              servicoId: detalhe.servicoId,
              servicoNome: detalhe.nome,
              apiClient: _client,
              onAbrirLink: _abrirLink,
            ),
            const SizedBox(height: 16.0),

            // Botão in-flow "Compartilhar orientação" (F13 / MVP-06 / CT-O2-07)
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56.0),
              child: ElevatedButton.icon(
                focusNode: _focusNodeCompartilhar,
                onPressed: _compartilhando ? null : _compartilharOrientacao,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryTeal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 16.0,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
                icon: const Icon(
                  Icons.share_outlined,
                  size: 24.0,
                  color: Colors.white,
                ),
                label: Text(
                  _compartilhando
                      ? 'Compartilhando...'
                      : 'Compartilhar orientação',
                  semanticsLabel:
                      'Compartilhar orientação sobre ${detalhe.nome}',
                  style: const TextStyle(
                    fontSize: 18.0,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24.0),

            // Bloco de Documentos / Requisitos (sempre renderizado conforme RN-05)
            BlocoConteudo(
              bloco: detalhe.blocoDocumentosGarantido,
              referencias: detalhe.referencias,
              onAbrirLink: _abrirLink,
            ),
            const SizedBox(height: 20.0),

            // Bloco de Etapas / Passo a Passo (sempre renderizado conforme RN-05)
            BlocoConteudo(
              bloco: detalhe.blocoEtapasGarantido,
              referencias: detalhe.referencias,
              onAbrirLink: _abrirLink,
            ),
            const SizedBox(height: 20.0),

            // Bloco de Atendimento / Canais e Locais (sempre renderizado conforme RN-05)
            BlocoConteudo(
              bloco: detalhe.blocoAtendimentoGarantido,
              referencias: detalhe.referencias,
              onAbrirLink: _abrirLink,
            ),
            const SizedBox(height: 20.0),

            // Fontes Oficiais e Limites da Orientação
            SecaoFontesOficiais(
              referencias: detalhe.referencias,
              limitesOrientacao: detalhe.limitesOrientacao,
              publicadaEm: detalhe.publicadaEm,
              onAbrirLink: _abrirLink,
            ),
            const SizedBox(height: 32.0),
          ],
        );
    }
  }
}
