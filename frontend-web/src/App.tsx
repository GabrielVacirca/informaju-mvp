import React, { useState, useEffect, useRef } from 'react';
import { Header } from './components/Header';
import { SearchBar } from './components/SearchBar';
import { SearchFeedback, type StatusBusca } from './components/SearchFeedback';
import { ServiceList } from './components/ServiceList';
import { Footer } from './components/Footer';
import { DetalheServicoPage } from './pages/DetalheServicoPage';
import { buscarServicos } from './services/servicoService';
import type { ApiRespostaBusca } from './types/service';

export const App: React.FC = () => {
  const [termoAtivo, setTermoAtivo] = useState<string>('');
  const [paginaAtual, setPaginaAtual] = useState<number>(1);
  const [status, setStatus] = useState<StatusBusca>('INICIAL');
  const [resultado, setResultado] = useState<ApiRespostaBusca | null>(null);
  const [anuncioAcessivel, setAnuncioAcessivel] = useState<string>('');
  const [servicoIdAtivo, setServicoIdAtivo] = useState<string | null>(null);

  const ultimoCardFocadoRef = useRef<string | null>(null);

  useEffect(() => {
    if (status === 'RESULTADOS' && !servicoIdAtivo) {
      if (ultimoCardFocadoRef.current) {
        const cardBtn = document.getElementById(`btn-detalhes-${ultimoCardFocadoRef.current}`);
        if (cardBtn) {
          cardBtn.focus();
          return;
        }
      }
      const resultsHeading = document.getElementById('ir-results-title');
      resultsHeading?.focus();
    }
  }, [status, resultado, servicoIdAtivo]);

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
    setServicoIdAtivo(servicoId);
  };

  const handleBackToSearch = () => {
    setServicoIdAtivo(null);
  };

  return (
    <div className="min-h-screen flex flex-col bg-[#F7FAF9] text-[#1F2933]">
      <Header />

      <main
        className="flex-1 min-h-[420px] max-w-4xl mx-auto px-4 sm:px-7 py-9 w-full"
        id="conteudo-principal"
      >
        {servicoIdAtivo ? (
          <DetalheServicoPage
            servicoId={servicoIdAtivo}
            onBack={handleBackToSearch}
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

            <div className="sr-only" role="status" aria-live="polite" aria-atomic="true">
              {anuncioAcessivel}
            </div>
          </>
        )}
      </main>

      <Footer />
    </div>
  );
};

export default App;
