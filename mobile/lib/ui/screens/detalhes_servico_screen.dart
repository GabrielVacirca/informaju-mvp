import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/datasources/catalogo_api_client.dart';
import '../../data/models/detalhe_servico.dart';
import '../../data/models/servico_resumo.dart';
import '../widgets/cabecalho_acesso.dart';
import '../widgets/detalhes/aviso_fonte_banner.dart';
import '../widgets/detalhes/bloco_conteudo.dart';
import '../widgets/detalhes/feedback_detalhes.dart';
import '../widgets/detalhes/secao_explicacao.dart';
import '../widgets/detalhes/secao_fontes_oficiais.dart';

enum _EstadoDetalhes { carregando, sucesso, naoEncontrado, erro }

/// Tela acessível de Detalhes do Serviço Público (Onda 1 / ADR-021)
class DetalhesServicoScreen extends StatefulWidget {
  final String servicoId;
  final ServicoResumo? servicoResumo;
  final CatalogoApiClient? apiClient;

  const DetalhesServicoScreen({
    super.key,
    required this.servicoId,
    this.servicoResumo,
    this.apiClient,
  });

  @override
  State<DetalhesServicoScreen> createState() => _DetalhesServicoScreenState();
}

class _DetalhesServicoScreenState extends State<DetalhesServicoScreen> {
  late final CatalogoApiClient _client;
  _EstadoDetalhes _estado = _EstadoDetalhes.carregando;
  DetalheServico? _detalhe;
  String _mensagemErro = '';

  @override
  void initState() {
    super.initState();
    _client = widget.apiClient ?? CatalogoApiClient();
    _carregarDetalhes();
  }

  @override
  void dispose() {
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
        if (e.statusCode == 404) {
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

  void _abrirLink(String url) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Acessando canal oficial no navegador: $url',
          style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppTheme.primaryDark,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            const CabecalhoAcesso(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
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
            ),
          ],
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
            const SizedBox(height: 20.0),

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

            // Bloco de Atendimento / Canais e Locais (renderizado apenas se houver itens)
            if (detalhe.blocoAtendimento != null &&
                detalhe.blocoAtendimento!.itens.isNotEmpty) ...[
              BlocoConteudo(
                bloco: detalhe.blocoAtendimento!,
                referencias: detalhe.referencias,
                onAbrirLink: _abrirLink,
              ),
              const SizedBox(height: 20.0),
            ],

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
