import React, { useEffect, useState } from 'react';
import { Header } from './components/Header';
import { fetchHealth } from './services/api';

export const App: React.FC = () => {
  const [backendStatus, setBackendStatus] = useState<string>('Verificando conexão...');
  const [isOnline, setIsOnline] = useState<boolean | null>(null);

  useEffect(() => {
    fetchHealth()
      .then((data) => {
        if (data.success && data.data?.status === 'UP') {
          setBackendStatus(`Conectado ao backend (v${data.data.version})`);
          setIsOnline(true);
        } else {
          setBackendStatus('Backend respondeu com aviso');
          setIsOnline(false);
        }
      })
      .catch(() => {
        setBackendStatus('Aguardando inicialização do backend local');
        setIsOnline(false);
      });
  }, []);

  return (
    <div className="min-h-screen flex flex-col bg-gray-50 text-gray-900">
      <Header />

      <main className="flex-1 max-w-4xl mx-auto px-4 py-8 w-full" id="conteudo-principal">
        <section aria-labelledby="titulo-boas-vindas" className="bg-white rounded-xl shadow-sm border border-gray-200 p-6 sm:p-8">
          <h2 id="titulo-boas-vindas" className="text-xl sm:text-2xl font-bold text-gray-900 mb-3">
            Bem-vindo ao InformAju
          </h2>
          <p className="text-base sm:text-lg text-gray-700 leading-relaxed mb-6">
            Este portal reúne informações verificadas sobre serviços essenciais em Aracaju,
            com linguagem direta e passos simples para facilitar o seu dia a dia.
          </p>

          <div
            role="status"
            aria-live="polite"
            className={`inline-flex items-center gap-2 px-4 py-2 rounded-lg text-sm font-medium border ${
              isOnline
                ? 'bg-green-50 text-green-800 border-green-200'
                : 'bg-amber-50 text-amber-800 border-amber-200'
            }`}
          >
            <span
              className={`w-3 h-3 rounded-full ${
                isOnline ? 'bg-green-600' : 'bg-amber-500 animate-pulse'
              }`}
              aria-hidden="true"
            />
            <span>{backendStatus}</span>
          </div>
        </section>
      </main>

      <footer className="bg-gray-100 border-t border-gray-200 py-6 text-center text-sm text-gray-600">
        <p>InformAju &bull; Projeto Acadêmico &bull; Informações oficiais e verificadas</p>
      </footer>
    </div>
  );
};

export default App;
