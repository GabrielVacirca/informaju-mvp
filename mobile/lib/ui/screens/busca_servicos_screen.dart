import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../data/datasources/catalogo_api_client.dart';
import '../../data/models/categoria_resumo.dart';
import '../../data/models/necessidade_busca.dart';
import '../../data/models/resultado_busca.dart';
import '../../data/models/servico_resumo.dart';
import '../widgets/busca/lista_categorias_widget.dart';
import '../widgets/busca/painel_busca_necessidade.dart';
import '../widgets/cabecalho_acesso.dart';
import '../widgets/campo_busca.dart';
import '../widgets/card_servico.dart';
import '../widgets/feedback_busca.dart';
import '../widgets/paginacao_busca.dart';
import 'detalhes_servico_screen.dart';

enum _EstadoTela { inicial, carregando, resultados, semResultados, erro }

/// Modos de busca disponíveis na tela inicial (Onda 1 + Onda 4 MVP-11).
enum ModoBusca { palavraChave, necessidade }

/// Tela principal de busca de serviços públicos no mobile (Onda 1 + Onda 4)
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

  ModoBusca _modoBusca = ModoBusca.palavraChave;
  _EstadoTela _estado = _EstadoTela.inicial;
  String _termoAtual = '';
  int _paginaAtual = 1;
  ResultadoBusca? _resultadoAtual;
  String? _mensagemErro;

  String _relatoNecessidade = '';
  NecessidadeBuscaResponse? _resultadoNecessidade;

  List<CategoriaResumo> _categorias = const [];
  CategoriaResumo? _categoriaSelecionada;
  int _requisicaoBuscaId = 0;

  @override
  void initState() {
    super.initState();
    _apiClient = widget.apiClient ?? CatalogoApiClient();
    _carregarCategorias();
  }

  Future<void> _carregarCategorias() async {
    try {
      final lista = await _apiClient.listarCategorias();
      if (!mounted || lista.isEmpty) return;
      setState(() {
        _categorias = lista;
      });
    } catch (_) {
      // Falha silenciosa: a busca textual e por necessidade continuam funcionando mesmo sem categorias carregadas
    }
  }

  void _selecionarCategoria(CategoriaResumo categoria) {
    if (_categoriaSelecionada?.slug == categoria.slug) {
      _limparCategoria();
      return;
    }
    setState(() {
      _categoriaSelecionada = categoria;
    });
    _buscar(_termoAtual, 1);
  }

  void _limparCategoria() {
    _requisicaoBuscaId++;
    setState(() {
      _categoriaSelecionada = null;
    });
    if (_termoAtual.trim().isNotEmpty) {
      _buscar(_termoAtual, 1);
    } else {
      setState(() {
        _estado = _EstadoTela.inicial;
        _resultadoAtual = null;
        _paginaAtual = 1;
        _mensagemErro = null;
      });
    }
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
    final requisicaoId = ++_requisicaoBuscaId;
    final termoNormalizado = termo.trim();
    setState(() {
      _estado = _EstadoTela.carregando;
      _termoAtual = termoNormalizado;
      _paginaAtual = pagina;
      _mensagemErro = null;
    });

    try {
      final resultado = await _apiClient.buscarServicos(
        termo: termoNormalizado,
        categoria: _categoriaSelecionada?.slug,
        pagina: pagina,
        tamanhoPagina: 20,
      );

      if (!mounted || requisicaoId != _requisicaoBuscaId) return;

      setState(() {
        _resultadoAtual = resultado;
        if (resultado.data.isEmpty ||
            resultado.meta.situacao == 'SEM_CORRESPONDENCIA') {
          _estado = _EstadoTela.semResultados;
        } else {
          _estado = _EstadoTela.resultados;
        }
      });
    } on CatalogoApiException catch (e) {
      if (!mounted || requisicaoId != _requisicaoBuscaId) return;
      setState(() {
        _estado = _EstadoTela.erro;
        _mensagemErro = e.message;
      });
    } catch (_) {
      if (!mounted || requisicaoId != _requisicaoBuscaId) return;
      setState(() {
        _estado = _EstadoTela.erro;
        _mensagemErro =
            'Não foi possível carregar as informações agora. Por favor, tente novamente.';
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

  void _exibirDetalhesRecomendado(ServicoRecomendado servico) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetalhesServicoScreen(
          servicoId: servico.id,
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
        child: SingleChildScrollView(
          key: const PageStorageKey<String>('busca_servicos_scroll'),
          controller: _scrollController,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CabecalhoAcesso(),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 24.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: const Text(
                        'Encontre serviços públicos em Aracaju',
                        style: TextStyle(
                          fontSize: 28.0,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                          height: 1.2,
                        ),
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14.0,
                        vertical: 10.0,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.neutralSurface,
                        borderRadius: BorderRadius.circular(6.0),
                        border: Border.all(color: AppTheme.divider, width: 1.0),
                      ),
                      child: const Row(
                        children: [
                          ExcludeSemantics(
                            child: Icon(
                              Icons.check_circle_outline_rounded,
                              color: AppTheme.primaryTeal,
                              size: 22,
                            ),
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
                    const SizedBox(height: 20.0),
                    _buildSeletorModoBusca(),
                    const SizedBox(height: 20.0),
                    if (_modoBusca == ModoBusca.palavraChave) ...[
                      CampoBusca(
                        termoInicial: _termoAtual,
                        permiteBuscaVazia: _categoriaSelecionada != null,
                        onChanged: (valor) {
                          _termoAtual = valor.trim();
                        },
                        onBuscar: (termo) => _buscar(termo, 1),
                      ),
                      if (_categorias.isNotEmpty) ...[
                        const SizedBox(height: 20.0),
                        ListaCategoriasWidget(
                          categorias: _categorias,
                          categoriaSelecionadaSlug: _categoriaSelecionada?.slug,
                          onSelecionarCategoria: _selecionarCategoria,
                          onLimparCategoria: _limparCategoria,
                        ),
                      ],
                      const SizedBox(height: 24.0),
                      _buildSecaoResultados(),
                    ] else
                      PainelBuscaNecessidade(
                        apiClient: _apiClient,
                        relatoInicial: _relatoNecessidade,
                        resultadoInicial: _resultadoNecessidade,
                        onEstadoAlterado: (relato, resultado) {
                          _relatoNecessidade = relato;
                          _resultadoNecessidade = resultado;
                        },
                        onSelecionarServico: _exibirDetalhesRecomendado,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSeletorModoBusca() {
    return Semantics(
      container: true,
      label: 'Escolha como prefere pesquisar',
      child: Wrap(
        spacing: 10.0,
        runSpacing: 10.0,
        children: [
          _buildBotaoModo(
            modo: ModoBusca.palavraChave,
            rotulo: 'Pesquisar por palavra-chave',
            icone: Icons.search_rounded,
          ),
          _buildBotaoModo(
            modo: ModoBusca.necessidade,
            rotulo: 'Explicar minha necessidade',
            icone: Icons.chat_bubble_outline_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildBotaoModo({
    required ModoBusca modo,
    required String rotulo,
    required IconData icone,
  }) {
    final selecionado = _modoBusca == modo;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56.0),
      child: OutlinedButton(
        onPressed: () {
          if (_modoBusca != modo) {
            setState(() {
              _modoBusca = modo;
            });
          }
        },
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48.0, 56.0),
          padding: const EdgeInsets.symmetric(
            horizontal: 16.0,
            vertical: 12.0,
          ),
          backgroundColor: selecionado ? AppTheme.primaryDark : AppTheme.paper,
          foregroundColor: selecionado ? AppTheme.paper : AppTheme.primaryDark,
          side: BorderSide(
            color: selecionado ? AppTheme.primaryDark : AppTheme.fieldBorder,
            width: 1.5,
          ),
          textStyle: const TextStyle(
            fontSize: 16.0,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6.0),
          ),
        ),
        child: Semantics(
          selected: selecionado,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(child: Icon(icone, size: 20.0)),
              const SizedBox(width: 8.0),
              Flexible(child: Text(rotulo)),
            ],
          ),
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
        final rotuloBusca = _termoAtual.trim().isNotEmpty
            ? _termoAtual
            : (_categoriaSelecionada?.nome ?? '');
        return FeedbackBusca.semResultados(termo: rotuloBusca);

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
              _formatarResumoResultados(total),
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
              separatorBuilder: (_, _) => const SizedBox(height: 16.0),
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

  String _formatarResumoResultados(int total) {
    final prefixo = total == 1
        ? '1 serviço encontrado'
        : '$total serviços encontrados';
    final temTermo = _termoAtual.trim().isNotEmpty;
    final categoria = _categoriaSelecionada;

    if (temTermo && categoria != null) {
      return '$prefixo para "$_termoAtual" em "${categoria.nome}":';
    }
    if (!temTermo && categoria != null) {
      return '$prefixo em "${categoria.nome}":';
    }
    return '$prefixo para "$_termoAtual":';
  }
}
