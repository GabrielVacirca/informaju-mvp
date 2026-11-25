import 'package:flutter/material.dart';
import '../../../core/services/url_validador.dart';
import '../../../core/theme.dart';
import '../../../data/datasources/catalogo_api_client.dart';
import '../../../data/models/orientacao_linguagem_simples.dart';

/// Painel sob demanda de Orientação em Linguagem Simples na tela de detalhes (Onda 5 / MVP-12).
/// Consome `POST /api/v1/servicos/{servicoId}/linguagem-simples`, distinguindo visualmente a
/// explicação simplificada da fonte oficial e oferecendo links reais para as fontes publicadas.
class OrientacaoLinguagemSimplesCard extends StatefulWidget {
  final String servicoId;
  final String servicoNome;
  final CatalogoApiClient apiClient;
  final void Function(String url)? onAbrirLink;

  const OrientacaoLinguagemSimplesCard({
    super.key,
    required this.servicoId,
    required this.servicoNome,
    required this.apiClient,
    this.onAbrirLink,
  });

  @override
  State<OrientacaoLinguagemSimplesCard> createState() =>
      _OrientacaoLinguagemSimplesCardState();
}

class _OrientacaoLinguagemSimplesCardState
    extends State<OrientacaoLinguagemSimplesCard> {
  static const String _avisoTransparenciaPadrao =
      'Esta explicação simplificada foi preparada a partir das informações oficiais cadastradas no InformAju. Ela não substitui a fonte oficial nem garante direito ao serviço.';

  OrientacaoLinguagemSimples? _orientacao;
  bool _carregando = false;
  bool _visivel = false;
  String? _erro;

  @override
  void didUpdateWidget(covariant OrientacaoLinguagemSimplesCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.servicoId != widget.servicoId) {
      _orientacao = null;
      _carregando = false;
      _visivel = false;
      _erro = null;
    }
  }

  Future<void> _acionarOuExibir() async {
    if (_carregando) return;
    if (_orientacao != null) {
      setState(() {
        _visivel = true;
        _erro = null;
      });
      return;
    }
    await _carregarOrientacao();
  }

  Future<void> _carregarOrientacao() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      final resposta = await widget.apiClient.obterOrientacaoLinguagemSimples(
        widget.servicoId,
      );
      if (!mounted) return;
      setState(() {
        _orientacao = resposta;
        _carregando = false;
        _visivel = true;
      });
    } on CatalogoApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _erro = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _erro =
            'Não foi possível preparar a explicação simplificada no momento. Tente novamente em alguns instantes.';
      });
    }
  }

  void _ocultar() {
    setState(() {
      _visivel = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!_visivel && !_carregando) _buildBotaoAcionador(),
        if (_carregando) _buildCarregando(),
        if (!_carregando && _erro != null) ...[
          const SizedBox(height: 12.0),
          _buildErro(),
        ],
        if (_visivel && _orientacao != null) _buildPainel(_orientacao!),
      ],
    );
  }

  Widget _buildBotaoAcionador() {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56.0),
      child: OutlinedButton.icon(
        onPressed: _acionarOuExibir,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48.0, 56.0),
          backgroundColor: AppTheme.primarySoft,
          foregroundColor: AppTheme.primaryDark,
          padding: const EdgeInsets.symmetric(
            horizontal: 18.0,
            vertical: 14.0,
          ),
          side: const BorderSide(
            color: AppTheme.orientacaoBorder,
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
        ),
        icon: const ExcludeSemantics(
          child: Icon(
            Icons.menu_book_outlined,
            size: 22.0,
            color: AppTheme.primaryDark,
          ),
        ),
        label: Text(
          'Explicar em linguagem mais simples',
          semanticsLabel:
              'Explicar em linguagem mais simples sobre ${widget.servicoNome}',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 18.0,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryDark,
          ),
        ),
      ),
    );
  }

  Widget _buildCarregando() {
    return Semantics(
      liveRegion: true,
      child: Container(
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
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 24.0,
              height: 24.0,
              child: CircularProgressIndicator(
                strokeWidth: 3.0,
                color: AppTheme.primaryDark,
              ),
            ),
            SizedBox(width: 14.0),
            Expanded(
              child: Text(
                'Preparando explicação mais simples...',
                style: TextStyle(
                  fontSize: 17.0,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryDark,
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
            Text(
              _erro!,
              style: const TextStyle(
                fontSize: 17.0,
                color: AppTheme.textDark,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 14.0),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56.0),
              child: ElevatedButton.icon(
                onPressed: _carregarOrientacao,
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

  Widget _buildPainel(OrientacaoLinguagemSimples orientacao) {
    final aviso = orientacao.avisoTransparencia.trim().isNotEmpty
        ? orientacao.avisoTransparencia.trim()
        : _avisoTransparenciaPadrao;

    final rotuloOrigem = orientacao.isFallbackEstruturado
        ? 'Resumo estruturado a partir dos dados oficiais cadastrados'
        : 'Simplificada com apoio de inteligência artificial a partir da fonte oficial';

    return Container(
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
                    Icons.menu_book_outlined,
                    color: AppTheme.primaryDark,
                    size: 24.0,
                  ),
                ),
              ),
              const SizedBox(width: 10.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: const Text(
                        'Orientação em linguagem simples',
                        style: TextStyle(
                          fontSize: 22.0,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryDark,
                          height: 1.3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      rotuloOrigem,
                      style: const TextStyle(
                        fontSize: 15.0,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16.0),
          _buildSubtitulo('Em resumo'),
          const SizedBox(height: 6.0),
          Text(
            orientacao.resumoSimples,
            style: const TextStyle(
              fontSize: 18.0,
              color: AppTheme.textDark,
              height: 1.55,
            ),
          ),
          if (orientacao.paraQuemServe.trim().isNotEmpty) ...[
            const SizedBox(height: 16.0),
            _buildSubtitulo('Para quem serve'),
            const SizedBox(height: 6.0),
            Text(
              orientacao.paraQuemServe,
              style: const TextStyle(
                fontSize: 18.0,
                color: AppTheme.textDark,
                height: 1.55,
              ),
            ),
          ],
          if (orientacao.passosPrincipais.isNotEmpty) ...[
            const SizedBox(height: 16.0),
            _buildSubtitulo('O que fazer (passos principais)'),
            const SizedBox(height: 8.0),
            for (var i = 0; i < orientacao.passosPrincipais.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Text(
                  '${i + 1}. ${orientacao.passosPrincipais[i]}',
                  style: const TextStyle(
                    fontSize: 18.0,
                    color: AppTheme.textDark,
                    height: 1.5,
                  ),
                ),
              ),
          ],
          if (orientacao.documentosPrincipais.isNotEmpty) ...[
            const SizedBox(height: 12.0),
            _buildSubtitulo('Documentos principais'),
            const SizedBox(height: 8.0),
            for (final doc in orientacao.documentosPrincipais)
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ExcludeSemantics(
                      child: Padding(
                        padding: EdgeInsets.only(top: 6.0),
                        child: Icon(
                          Icons.circle,
                          size: 8.0,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10.0),
                    Expanded(
                      child: Text(
                        doc,
                        style: const TextStyle(
                          fontSize: 18.0,
                          color: AppTheme.textDark,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
          if (orientacao.pontosDeAtencao.isNotEmpty) ...[
            const SizedBox(height: 14.0),
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: AppTheme.warningSurface,
                borderRadius: BorderRadius.circular(8.0),
                border: Border.all(
                  color: AppTheme.warningBorder,
                  width: 1.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: const Text(
                      'Pontos de atenção e limites',
                      style: TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                        height: 1.35,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  for (final ponto in orientacao.pontosDeAtencao)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6.0),
                      child: Text(
                        ponto,
                        style: const TextStyle(
                          fontSize: 17.0,
                          color: AppTheme.textDark,
                          height: 1.5,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (orientacao.fontesOficiais.isNotEmpty) ...[
            const SizedBox(height: 16.0),
            _buildSubtitulo('Fontes oficiais desta orientação'),
            const SizedBox(height: 8.0),
            for (final fonte in orientacao.fontesOficiais)
              _buildCardFonteOficial(fonte),
          ],
          const SizedBox(height: 14.0),
          Container(
            padding: const EdgeInsets.all(14.0),
            decoration: BoxDecoration(
              color: AppTheme.paper,
              borderRadius: BorderRadius.circular(6.0),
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
          const SizedBox(height: 16.0),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56.0),
            child: OutlinedButton.icon(
              onPressed: _ocultar,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(48.0, 56.0),
                backgroundColor: AppTheme.paper,
                foregroundColor: AppTheme.primaryDark,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 12.0,
                ),
                side: const BorderSide(
                  color: AppTheme.primaryDark,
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
              icon: const ExcludeSemantics(
                child: Icon(Icons.expand_less_rounded, size: 22.0),
              ),
              label: const Text('Ocultar explicação simples'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtitulo(String texto) {
    return Semantics(
      header: true,
      child: Text(
        texto,
        style: const TextStyle(
          fontSize: 18.0,
          fontWeight: FontWeight.bold,
          color: AppTheme.primaryDark,
          height: 1.35,
        ),
      ),
    );
  }

  Widget _buildCardFonteOficial(FonteOficialSimples fonte) {
    final uriValida = UrlValidador.validarHttpHttps(fonte.urlOficial);

    return Container(
      margin: const EdgeInsets.only(bottom: 10.0),
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: AppTheme.paper,
        borderRadius: BorderRadius.circular(6.0),
        border: Border.all(color: AppTheme.divider, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            fonte.titulo,
            style: const TextStyle(
              fontSize: 17.0,
              fontWeight: FontWeight.w600,
              color: AppTheme.textDark,
              height: 1.4,
            ),
          ),
          if (fonte.orgaoNome.trim().isNotEmpty) ...[
            const SizedBox(height: 4.0),
            Text(
              fonte.orgaoNome,
              style: const TextStyle(
                fontSize: 15.0,
                color: AppTheme.textSecondary,
                height: 1.4,
              ),
            ),
          ],
          if (uriValida != null) ...[
            const SizedBox(height: 10.0),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56.0),
              child: OutlinedButton.icon(
                onPressed: () =>
                    widget.onAbrirLink?.call(uriValida.toString()),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48.0, 56.0),
                  backgroundColor: AppTheme.paper,
                  foregroundColor: AppTheme.primaryDark,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 12.0,
                  ),
                  side: const BorderSide(
                    color: AppTheme.primaryTeal,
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
                icon: const ExcludeSemantics(
                  child: Icon(Icons.open_in_new, size: 18.0),
                ),
                label: Text(
                  'Consultar ${fonte.titulo}',
                  semanticsLabel:
                      'Consultar ${fonte.titulo} (abre no navegador)',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
