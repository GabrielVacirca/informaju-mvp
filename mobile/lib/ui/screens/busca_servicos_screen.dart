import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../data/datasources/catalogo_api_client.dart';
import '../../data/models/resultado_busca.dart';
import '../../data/models/servico_resumo.dart';
import '../widgets/cabecalho_acesso.dart';
import '../widgets/campo_busca.dart';
import '../widgets/card_servico.dart';
import '../widgets/feedback_busca.dart';
import '../widgets/paginacao_busca.dart';
import 'detalhes_servico_screen.dart';

enum _EstadoTela { inicial, carregando, resultados, semResultados, erro }

/// Tela principal de busca de serviços públicos no mobile (Issue #9 - Onda 1)
class BuscaServicosScreen extends StatefulWidget {
  final CatalogoApiClient? apiClient;

  const BuscaServicosScreen({
    super.key,
    this.apiClient,
  });

  @override
  State<BuscaServicosScreen> createState() => _BuscaServicosScreenState();
}

class _BuscaServicosScreenState extends State<BuscaServicosScreen> {
  late final CatalogoApiClient _apiClient;
  final ScrollController _scrollController = ScrollController();
  _EstadoTela _estado = _EstadoTela.inicial;
  String _termoAtual = '';
  int _paginaAtual = 1;
  ResultadoBusca? _resultadoAtual;
  String? _mensagemErro;

  @override
  void initState() {
    super.initState();
    _apiClient = widget.apiClient ?? CatalogoApiClient();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    if (widget.apiClient == null) {
      _apiClient.dispose();
    }
    super.dispose();
  }

  Future<void> _buscar(String termo, int pagina) async {
    setState(() {
      _estado = _EstadoTela.carregando;
      _termoAtual = termo;
      _paginaAtual = pagina;
      _mensagemErro = null;
    });

    try {
      final resultado = await _apiClient.buscarServicos(
        termo: termo,
        pagina: pagina,
        tamanhoPagina: 20,
      );

      if (!mounted) return;

      setState(() {
        _resultadoAtual = resultado;
        if (resultado.data.isEmpty || resultado.meta.situacao == 'SEM_CORRESPONDENCIA') {
          _estado = _EstadoTela.semResultados;
        } else {
          _estado = _EstadoTela.resultados;
        }
      });
    } on CatalogoApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _estado = _EstadoTela.erro;
        _mensagemErro = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _estado = _EstadoTela.erro;
        _mensagemErro = 'Não foi possível carregar as informações agora. Por favor, tente novamente.';
      });
    }
  }

  void _exibirDetalhes(ServicoResumo servico) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetalhesServicoScreen(
          servicoId: servico.servicoId,
          servicoResumo: servico,
          apiClient: _apiClient,
        ),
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
                key: const PageStorageKey<String>('busca_servicos_scroll'),
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Encontre serviços públicos em Aracaju',
                      style: TextStyle(
                        fontSize: 28.0,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    const Text(
                      'Busque pelo nome do serviço ou pelo que você precisa. Informações verificadas direto dos órgãos oficiais.',
                      style: TextStyle(
                        fontSize: 18.0,
                        color: AppTheme.textSecondary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 14.0),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
                      decoration: BoxDecoration(
                        color: AppTheme.neutralSurface,
                        borderRadius: BorderRadius.circular(6.0),
                        border: Border.all(color: AppTheme.divider, width: 1.0),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.check_circle_outline_rounded,
                            color: AppTheme.primaryTeal,
                            size: 22,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Consulta pública e gratuita. Não precisa de cadastro.',
                              style: TextStyle(
                                fontSize: 16.0,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24.0),
                    CampoBusca(
                      termoInicial: _termoAtual,
                      onBuscar: (termo) => _buscar(termo, 1),
                    ),
                    const SizedBox(height: 24.0),
                    _buildSecaoResultados(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecaoResultados() {
    switch (_estado) {
      case _EstadoTela.inicial:
        return const SizedBox.shrink();

      case _EstadoTela.carregando:
        return const FeedbackBusca.carregando();

      case _EstadoTela.semResultados:
        return FeedbackBusca.semResultados(termo: _termoAtual);

      case _EstadoTela.erro:
        return FeedbackBusca.erro(
          onTentarNovamente: () => _buscar(_termoAtual, _paginaAtual),
          mensagem: _mensagemErro,
        );

      case _EstadoTela.resultados:
        final lista = _resultadoAtual?.data ?? [];
        final total = _resultadoAtual?.meta.totalItens ?? 0;
        final totalPaginas = _resultadoAtual?.meta.totalPaginas ?? 1;
        final hasProxima = _resultadoAtual?.meta.hasProxima ?? false;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              total == 1
                  ? '1 serviço encontrado para "$_termoAtual":'
                  : '$total serviços encontrados para "$_termoAtual":',
              style: const TextStyle(
                fontSize: 18.0,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryDark,
              ),
            ),
            const SizedBox(height: 16.0),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: lista.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16.0),
              itemBuilder: (context, index) {
                final servico = lista[index];
                return CardServico(
                  servico: servico,
                  onVerDetalhes: () => _exibirDetalhes(servico),
                );
              },
            ),
            if (totalPaginas > 1) ...[
              const SizedBox(height: 16.0),
              PaginacaoBusca(
                paginaAtual: _paginaAtual,
                totalPaginas: totalPaginas,
                hasProxima: hasProxima,
                onMudarPagina: (novaPagina) => _buscar(_termoAtual, novaPagina),
              ),
            ],
          ],
        );
    }
  }
}
