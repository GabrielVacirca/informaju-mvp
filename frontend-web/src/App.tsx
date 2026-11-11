import React, { useState, useEffect, useRef } from 'react';
import { Header } from './components/Header';
import { SearchBar } from './components/SearchBar';
import { SearchFeedback, type StatusBusca } from './components/SearchFeedback';
import { ServiceList } from './components/ServiceList';
import { Footer } from './components/Footer';
import { DetalheServicoPage } from './pages/DetalheServicoPage';
import { buscarServicos } from './services/servicoService';
import type { ApiRespostaBusca } from './types/service';

export type TipoRota = 'BUSCA' | 'DETALHES' | 'ROTA_INVALIDA';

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

  const [termoAtivo, setTermoAtivo] = useState<string>('');
  const [paginaAtual, setPaginaAtual] = useState<number>(1);
  const [status, setStatus] = useState<StatusBusca>('INICIAL');
  const [resultado, setResultado] = useState<ApiRespostaBusca | null>(null);
  const [anuncioAcessivel, setAnuncioAcessivel] = useState<string>('');

  const ultimoCardFocadoRef = useRef<string | null>(null);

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
      if (status === 'RESULTADOS') {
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
  }, [rota, status, resultado]);

  const executarBusca = async (termo: string, pagina = 1) => {
    setTermoAtivo(termo);
    setPaginaAtual(pagina);
    setStatus('CARREGANDO');
    setAnuncioAcessivel(`Buscando serviços para ${termo}. Por favor aguarde.`);

    try {
      const resp = await buscarServicos(termo, pagina);
      setResultado(resp);

      if (resp.data.length > 0) {
        setStatus('RESULTADOS');
        const contagem =
          resp.meta.totalItens === 1
            ? '1 serviço encontrado'
            : `${resp.meta.totalItens} serviços encontrados`;
        setAnuncioAcessivel(`${contagem} para ${termo}.`);
      } else {
        if (resp.meta.situacao === 'SEM_CORRESPONDENCIA') {
          setStatus('VAZIO');
          setAnuncioAcessivel(`Não encontramos nenhum serviço para ${termo}.`);
        } else if (resp.meta.totalItens === 0 && !termo) {
          setStatus('CATALOGO_VAZIO');
          setAnuncioAcessivel('Ainda não há serviços publicados no catálogo.');
        } else if (pagina > 1) {
          setStatus('PAGINA_INVALIDA');
          setAnuncioAcessivel('Esta página não tem mais resultados.');
        } else {
          setStatus('VAZIO');
          setAnuncioAcessivel(`Não encontramos nenhum serviço para ${termo}.`);
        }
      }
    } catch {
      setStatus('ERRO');
      setAnuncioAcessivel('Não foi possível buscar os serviços agora. Sua busca foi mantida.');
    }
  };

  const handleSelectService = (servicoId: string) => {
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
        document.getElementById('ir-search-web')?.focus();
      }, 0);
    }
  };

  const handleNavigateHome = () => {
    window.history.pushState({}, '', '/');
    setRota({ tipo: 'BUSCA' });
    setCameFromSearch(false);
    setTimeout(() => {
      document.getElementById('ir-search-web')?.focus();
    }, 0);
  };

  return (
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
            <SearchBar
              onSearch={(t) => executarBusca(t, 1)}
              isLoading={status === 'CARREGANDO'}
              initialTerm={termoAtivo}
            />

            <SearchFeedback
              status={status}
              termo={termoAtivo}
              onRetry={() => executarBusca(termoAtivo, paginaAtual)}
              onGoFirstPage={() => executarBusca(termoAtivo, 1)}
            />

            {status === 'RESULTADOS' && resultado && (
              <ServiceList
                servicos={resultado.data}
                meta={resultado.meta}
                termo={termoAtivo}
                onPageChange={(novaPagina) => executarBusca(termoAtivo, novaPagina)}
                onSelectService={handleSelectService}
              />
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
  );
};

export default App;
