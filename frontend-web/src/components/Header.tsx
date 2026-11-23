import React from 'react';
import logoUrl from '../assets/informaju-horizontal.svg';
import { ControleFonte } from './common/ControleFonte';

export interface HeaderProps {
  onNavigateHome?: (e: React.MouseEvent<HTMLAnchorElement>) => void;
}

export const Header: React.FC<HeaderProps> = ({ onNavigateHome }) => {
  const handleClick = (e: React.MouseEvent<HTMLAnchorElement>) => {
    if (onNavigateHome && !e.ctrlKey && !e.metaKey && !e.shiftKey && !e.altKey && e.button === 0) {
      e.preventDefault();
      onNavigateHome(e);
    }
  };

  return (
    <header className="bg-white border-b border-[#D7DEDC] w-full" role="banner">
      <a
        href="#conteudo-principal"
        className="sr-only focus:not-sr-only focus:inline-block focus:m-2 focus:px-4 focus:py-2 focus:bg-[#084F4F] focus:text-white focus:font-semibold focus:rounded-[6px]"
      >
        Ir para o conteúdo principal
      </a>

      <div className="bg-[#F7FAF9] border-b border-[#E2E8F0] w-full">
        <div className="max-w-4xl mx-auto px-4 sm:px-7 py-2.5 flex justify-end items-center flex-wrap">
          <ControleFonte />
        </div>
      </div>

      <div className="max-w-4xl mx-auto px-4 sm:px-7 py-5 flex justify-between items-center flex-wrap gap-3">
        <a
          href="/"
          onClick={handleClick}
          className="inline-block focus:outline-none focus:ring-3 focus:ring-[#084F4F] rounded"
        >
          <img
            src={logoUrl}
            alt="InformAju"
            width="188"
            height="46"
            className="block max-w-full h-auto"
          />
        </a>

        <span className="text-base text-[#46534F] font-normal">
          Aracaju · SE
        </span>
      </div>
    </header>
  );
};

export default Header;
