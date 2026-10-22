import React from 'react';

export const Header: React.FC = () => {
  return (
    <header className="bg-blue-800 text-white shadow-md" role="banner">
      <div className="max-w-6xl mx-auto px-4 py-4 flex flex-col sm:flex-row justify-between items-center gap-3">
        <div className="text-center sm:text-left">
          <h1 className="text-2xl sm:text-3xl font-bold tracking-tight">
            InformAju
          </h1>
          <p className="text-blue-100 text-sm sm:text-base mt-1">
            Guia claro e acessível de serviços públicos em Aracaju
          </p>
        </div>

        <nav aria-label="Navegação de acessibilidade e ajuda" className="flex items-center gap-2">
          <span className="text-xs bg-blue-900 text-blue-200 px-3 py-1.5 rounded-full font-medium">
            Público 50+ &bull; Aracaju
          </span>
        </nav>
      </div>
    </header>
  );
};
