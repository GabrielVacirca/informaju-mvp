import React from 'react';
import logoUrl from '../assets/informaju-horizontal.svg';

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
