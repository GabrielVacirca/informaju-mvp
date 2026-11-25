import React, { useState, useEffect, useRef } from 'react';
import { Search, MessageSquareText } from 'lucide-react';
import { Header } from './components/Header';
import { SearchBar } from './components/SearchBar';
import { SearchFeedback, type StatusBusca } from './components/SearchFeedback';
import { ServiceList } from './components/ServiceList';
import { Footer } from './components/Footer';
import { BuscaNecessidadePanel } from './components/busca/BuscaNecessidadePanel';
import { ListaCategorias } from './components/busca/ListaCategorias';
import { DetalheServicoPage } from './pages/DetalheServicoPage';
import { FonteProvider } from './context/FonteContext';
import { buscarServicos } from './services/servicoService';
import type { ApiRespostaBusca, NecessidadeBuscaResponse } from './types/service';

export type TipoRota = 'BUSCA' | 'DETALHES' | 'ROTA_INVALIDA';

export type ModoBusca = 'PALAVRA_CHAVE' | 'NECESSIDADE';

export interface RotaAtiva {
  tipo: TipoRota;
  servicoId?: string;
}

const REGEX_ID_SERVICO = /^[a-zA-Z0-9_-]{1,128}$/;

/**
 * Extrai e valida a rota a partir do pathname da URL, ignorando query parameters externos.
 */
export function extrairRota(pathname: string): RotaAtiva {
  if (!pathname || pathname === '/' || pathname === '') {
    return { tipo: 'BUSCA' };
  }

  // Normaliza barra final redundante (ex.: /servicos/srv-1/)
  const pathNormalizado = pathname.length > 1 ? pathname.replace(/\/+$/, '') : pathname;

  if (pathNormalizado.startsWith('/servicos')) {
    const resto = pathNormalizado.slice('/servicos'.length);

    if (!resto || resto === '/') {
      return { tipo: 'ROTA_INVALIDA' };
    }

    if (resto.startsWith('/')) {
      const candidatoId = resto.slice(1);

      // Decodificação segura contra URI malformada (ex.: /servicos/%E0%A4%A)
      let idDecodificado: string;
      try {
        idDecodificado = decodeURIComponent(candidatoId);
      } catch {
        return { tipo: 'ROTA_INVALIDA' };
      }

      // Validação do padrão seguro do ID de serviço
      if (!REGEX_ID_SERVICO.test(idDecodificado)) {
        return { tipo: 'ROTA_INVALIDA' };
      }

      return { tipo: 'DETALHES', servicoId: idDecodificado };
    }

    return { tipo: 'ROTA_INVALIDA' };
  }

  return { tipo: 'ROTA_INVALIDA' };
}

export const App: React.FC = () => {
  const [rota, setRota] = useState<RotaAtiva>(() => {
    const rotaInicial = extrairRota(typeof window !== 'undefined' ? window.location.pathname : '/');
    // Normaliza na barra do navegador se havia barra final
    if (
      typeof window !== 'undefined' &&
      window.location.pathname.length > 1 &&
      window.location.pathname.endsWith('/')
    ) {
      window.history.replaceState(
        window.history.state,
        '',
        window.location.pathname.replace(/\/+$/, '')
      );
    }
    return rotaInicial;
  });

  const [cameFromSearch, setCameFromSearch] = useState<boolean>(() => {
    return typeof window !== 'undefined' ? Boolean(window.history.state?.fromSearch) : false;
  });

  const [modoBusca, setModoBusca] = useState<ModoBusca>('PALAVRA_CHAVE');
  const [categoriaAtiva, setCategoriaAtiva] = useState<string | null>(null);
  const [nomeCategoriaAtiva, setNomeCategoriaAtiva] = useState<string | null>(null);
  const [termoAtivo, setTermoAtivo] = useState<string>('');
  const [paginaAtual, setPaginaAtual] = useState<number>(1);
  const [status, setStatus] = useState<StatusBusca>('INICIAL');
  const [resultado, setResultado] = useState<ApiRespostaBusca | null>(null);

  const [relatoNecessidade, setRelatoNecessidade] = useState<string>('');
  const [resultadoNecessidade, setResultadoNecessidade] =
    useState<NecessidadeBuscaResponse | null>(null);

  const [anuncioAcessivel, setAnuncioAcessivel] = useState<string>('');

  const ultimoCardFocadoRef = useRef<string | null>(null);
  const origemFocoRef = useRef<ModoBusca>('PALAVRA_CHAVE');

  // Sincroniza com histórico do navegador (Voltar / Avançar)
  useEffect(() => {
    const handlePopState = () => {
      const novaRota = extrairRota(window.location.pathname);
      setRota(novaRota);
      setCameFromSearch(Boolean(window.history.state?.fromSearch));
    };

    window.addEventListener('popstate', handlePopState);
    return () => window.removeEventListener('popstate', handlePopState);
  }, []);

  // Gerencia o document.title para busca e rotas inválidas
  useEffect(() => {
    if (rota.tipo === 'BUSCA') {
      document.title = 'InformAju - Guia Acessível de Serviços Públicos de Aracaju';
    } else if (rota.tipo === 'ROTA_INVALIDA') {
      document.title = 'Serviço não disponível — InformAju';
    }
  }, [rota]);

  // Condução e restauração de foco ao retornar para a busca
  useEffect(() => {
    if (rota.tipo === 'BUSCA') {
      if (modoBusca === 'NECESSIDADE' && origemFocoRef.current === 'NECESSIDADE') {
        if (ultimoCardFocadoRef.current) {
          const cardBtn = document.getElementById(
            `btn-detalhes-nec-${ultimoCardFocadoRef.current}`
          );
          if (cardBtn) {
            cardBtn.focus();
            ultimoCardFocadoRef.current = null;
            return;
          }
        }
      } else if (status === 'RESULTADOS') {
        if (ultimoCardFocadoRef.current) {
          const cardBtn = document.getElementById(`btn-detalhes-${ultimoCardFocadoRef.current}`);
          if (cardBtn) {
            cardBtn.focus();
            ultimoCardFocadoRef.current = null; // Limpa a referência imediatamente após focar
            return;
          }
        }
        const resultsHeading = document.getElementById('ir-results-title');
        resultsHeading?.focus();
      }
    }
  }, [rota, status, resultado, modoBusca, resultadoNecessidade]);

  const executarBusca = async (
    termo: string,
    pagina = 1,
    categoria: string | null = categoriaAtiva
  ) => {
    setTermoAtivo(termo);
    setPaginaAtual(pagina);
    setStatus('CARREGANDO');
    const msgBusca = termo
      ? `Buscando serviços para ${termo}. Por favor aguarde.`
      : categoria
      ? `Buscando serviços da categoria. Por favor aguarde.`
      : 'Buscando serviços. Por favor aguarde.';
    setAnuncioAcessivel(msgBusca);

    try {
      const resp = await buscarServicos(
        termo,
        pagina,
        20,
        categoria ?? undefined
      );
      setResultado(resp);

      if (resp.data.length > 0) {
        setStatus('RESULTADOS');
        const contagem =
          resp.meta.totalItens === 1
            ? '1 serviço encontrado'
            : `${resp.meta.totalItens} serviços encontrados`;
        const sufixo = termo ? ` para ${termo}.` : '.';
        setAnuncioAcessivel(`${contagem}${sufixo}`);
      } else {
        if (resp.meta.situacao === 'SEM_CORRESPONDENCIA') {
          setStatus('VAZIO');
          setAnuncioAcessivel(
            termo
              ? `Não encontramos nenhum serviço para ${termo}.`
              : 'Não encontramos nenhum serviço para esta categoria.'
          );
        } else if (resp.meta.totalItens === 0 && !termo && !categoria) {
          setStatus('CATALOGO_VAZIO');
          setAnuncioAcessivel('Ainda não há serviços publicados no catálogo.');
        } else if (pagina > 1) {
          setStatus('PAGINA_INVALIDA');
          setAnuncioAcessivel('Esta página não tem mais resultados.');
        } else {
          setStatus('VAZIO');
          setAnuncioAcessivel(
            termo
              ? `Não encontramos nenhum serviço para ${termo}.`
              : 'Não encontramos nenhum serviço para esta categoria.'
          );
        }
      }
    } catch {
      setStatus('ERRO');
      setAnuncioAcessivel('Não foi possível buscar os serviços agora. Sua busca foi mantida.');
    }
  };

  const handleSelectCategoria = (slug: string, nome?: string) => {
    setCategoriaAtiva(slug);
    setNomeCategoriaAtiva(nome ?? slug);
    executarBusca(termoAtivo, 1, slug);
  };

  const handleLimparCategoria = () => {
    setCategoriaAtiva(null);
    setNomeCategoriaAtiva(null);
    if (termoAtivo && termoAtivo.trim()) {
      executarBusca(termoAtivo, 1, null);
    } else {
      setStatus('INICIAL');
      setResultado(null);
      setAnuncioAcessivel('Filtro de categoria removido.');
    }
  };

  const handleSelectService = (servicoId: string) => {
    origemFocoRef.current = 'PALAVRA_CHAVE';
    ultimoCardFocadoRef.current = servicoId;
    setCameFromSearch(true);
    setRota({ tipo: 'DETALHES', servicoId });
    window.history.pushState({ fromSearch: true }, '', `/servicos/${encodeURIComponent(servicoId)}`);
  };

  const handleSelectServiceFromNecessidade = (servicoId: string) => {
    origemFocoRef.current = 'NECESSIDADE';
    ultimoCardFocadoRef.current = servicoId;
    setCameFromSearch(true);
    setRota({ tipo: 'DETALHES', servicoId });
    window.history.pushState({ fromSearch: true }, '', `/servicos/${encodeURIComponent(servicoId)}`);
  };

  const handleBackToSearch = () => {
    window.history.pushState({}, '', '/');
    const eraBusca = cameFromSearch;
    setRota({ tipo: 'BUSCA' });
    setCameFromSearch(false);

    if (!eraBusca) {
      setTimeout(() => {
        const targetId =
          modoBusca === 'NECESSIDADE' ? 'ir-necessidade-input' : 'ir-search-web';
        document.getElementById(targetId)?.focus();
      }, 0);
    }
  };

  const handleNavigateHome = () => {
    window.history.pushState({}, '', '/');
    setRota({ tipo: 'BUSCA' });
    setCameFromSearch(false);
    setCategoriaAtiva(null);
    setNomeCategoriaAtiva(null);
    setTermoAtivo('');
    setStatus('INICIAL');
    setResultado(null);
    setTimeout(() => {
      const targetId =
        modoBusca === 'NECESSIDADE' ? 'ir-necessidade-input' : 'ir-search-web';
      document.getElementById(targetId)?.focus();
    }, 0);
  };

  return (
    <FonteProvider>
      <div className="min-h-screen flex flex-col bg-[#F7FAF9] text-[#1F2933]">
        <Header onNavigateHome={handleNavigateHome} />

        <main
          className="flex-1 min-h-[420px] max-w-4xl mx-auto px-4 sm:px-7 py-9 w-full"
          id="conteudo-principal"
        >
          {rota.tipo === 'DETALHES' && rota.servicoId ? (
            <DetalheServicoPage
              servicoId={rota.servicoId}
              onBack={handleBackToSearch}
              cameFromSearch={cameFromSearch}
              isRotaInvalida={false}
            />
          ) : rota.tipo === 'ROTA_INVALIDA' ? (
            <DetalheServicoPage
              servicoId=""
              onBack={handleBackToSearch}
              cameFromSearch={false}
              isRotaInvalida={true}
            />
          ) : (
            <>
              <div
                role="group"
                aria-label="Escolha como prefere pesquisar"
                className="flex flex-wrap gap-3 mb-7"
              >
                <button
                  type="button"
                  onClick={() => setModoBusca('PALAVRA_CHAVE')}
                  aria-pressed={modoBusca === 'PALAVRA_CHAVE'}
                  className={`min-h-[48px] px-5 py-3 rounded-[6px] font-semibold text-lg inline-flex items-center gap-2 transition-colors focus:outline-none focus:ring-3 focus:ring-[#084F4F] border ${
                    modoBusca === 'PALAVRA_CHAVE'
                      ? 'bg-[#084F4F] text-white border-[#084F4F]'
                      : 'bg-white text-[#084F4F] border-[#7B8985] hover:bg-[#E6F3F1] hover:border-[#084F4F]'
                  }`}
                >
                  <Search className="w-5 h-5 shrink-0" aria-hidden="true" />
                  <span>Pesquisar por palavra-chave</span>
                </button>

                <button
                  type="button"
                  onClick={() => setModoBusca('NECESSIDADE')}
                  aria-pressed={modoBusca === 'NECESSIDADE'}
                  className={`min-h-[48px] px-5 py-3 rounded-[6px] font-semibold text-lg inline-flex items-center gap-2 transition-colors focus:outline-none focus:ring-3 focus:ring-[#084F4F] border ${
                    modoBusca === 'NECESSIDADE'
                      ? 'bg-[#084F4F] text-white border-[#084F4F]'
                      : 'bg-white text-[#084F4F] border-[#7B8985] hover:bg-[#E6F3F1] hover:border-[#084F4F]'
                  }`}
                >
                  <MessageSquareText className="w-5 h-5 shrink-0" aria-hidden="true" />
                  <span>Explicar minha necessidade</span>
                </button>
              </div>

              {modoBusca === 'NECESSIDADE' ? (
                <BuscaNecessidadePanel
                  onSelectService={handleSelectServiceFromNecessidade}
                  relatoInicial={relatoNecessidade}
                  resultadoInicial={resultadoNecessidade}
                  onEstadoChange={(novoRelato, novoResultado) => {
                    setRelatoNecessidade(novoRelato);
                    setResultadoNecessidade(novoResultado);
                  }}
                  onAnuncioAcessivel={setAnuncioAcessivel}
                />
              ) : (
                <>
                  <SearchBar
                    onSearch={(t) => executarBusca(t, 1, categoriaAtiva)}
                    isLoading={status === 'CARREGANDO'}
                    initialTerm={termoAtivo}
                  />

                  <ListaCategorias
                    categoriaAtiva={categoriaAtiva}
                    nomeCategoriaAtiva={nomeCategoriaAtiva}
                    onSelectCategoria={handleSelectCategoria}
                    onLimparCategoria={handleLimparCategoria}
                  />

                  <SearchFeedback
                    status={status}
                    termo={termoAtivo || (nomeCategoriaAtiva ?? undefined)}
                    onRetry={() => executarBusca(termoAtivo, paginaAtual, categoriaAtiva)}
                    onGoFirstPage={() => executarBusca(termoAtivo, 1, categoriaAtiva)}
                  />

                  {status === 'RESULTADOS' && resultado && (
                    <ServiceList
                      servicos={resultado.data}
                      meta={resultado.meta}
                      termo={termoAtivo || (nomeCategoriaAtiva ?? '')}
                      onPageChange={(novaPagina) => executarBusca(termoAtivo, novaPagina, categoriaAtiva)}
                      onSelectService={handleSelectService}
                    />
                  )}
                </>
              )}
            </>
          )}

          {/* Região live global mantida permanentemente montada no DOM fora da condicional de tela */}
          <div className="sr-only" role="status" aria-live="polite" aria-atomic="true">
            {anuncioAcessivel}
          </div>
        </main>

        <Footer />
      </div>
    </FonteProvider>
  );
};

export default App;
