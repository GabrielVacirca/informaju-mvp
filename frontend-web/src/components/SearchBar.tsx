import React, { useState, useRef } from 'react';

export interface SearchBarProps {
  onSearch: (termo: string) => void;
  isLoading?: boolean;
  initialTerm?: string;
}

export const SearchBar: React.FC<SearchBarProps> = ({
  onSearch,
  isLoading = false,
  initialTerm = '',
}) => {
  const [termo, setTermo] = useState<string>(initialTerm);
  const [erroValidacao, setErroValidacao] = useState<string>('');
  const inputRef = useRef<HTMLInputElement>(null);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    const termoLimpo = termo.trim();

    if (!termoLimpo) {
      setErroValidacao('Digite uma palavra para buscar.');
      inputRef.current?.focus();
      return;
    }

    if (termoLimpo.length > 200) {
      setErroValidacao('Use uma busca mais curta, com até 200 caracteres.');
      inputRef.current?.focus();
      return;
    }

    setErroValidacao('');
    onSearch(termoLimpo);
  };

  const handleChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    setTermo(e.target.value);
    if (erroValidacao) {
      setErroValidacao('');
    }
  };

  return (
    <section aria-labelledby="ir-main-title" className="w-full">
      <h1
        id="ir-main-title"
        className="text-3xl sm:text-4xl font-bold text-[#1F2933] leading-tight mb-2 tracking-tight"
      >
        Encontre um serviço público
      </h1>

      <p className="text-lg text-[#1F2933] mb-1">
        Encontre informações sobre serviços em Aracaju.
      </p>

      <p className="text-base text-[#46534F] mb-7">
        Não precisa de cadastro.
      </p>

      <form role="search" noValidate onSubmit={handleSubmit} className="w-full">
        <label
          htmlFor="ir-search-web"
          className="block text-xl font-semibold text-[#1F2933] mb-2"
        >
          Qual serviço você procura?
        </label>

        <div className="flex flex-col sm:flex-row gap-3 items-stretch">
          <input
            ref={inputRef}
            id="ir-search-web"
            name="termo"
            type="search"
            value={termo}
            onChange={handleChange}
            placeholder="Ex.: CRAS…"
            autoComplete="off"
            aria-invalid={Boolean(erroValidacao)}
            aria-describedby="ir-hint-web ir-error-web"
            className="flex-1 min-h-[56px] px-4 py-3 text-xl text-[#1F2933] bg-white border border-[#7B8985] rounded-[6px] focus:outline-none focus:ring-3 focus:ring-[#084F4F]"
          />

          <button
            type="submit"
            disabled={isLoading}
            className="min-h-[56px] min-w-[112px] px-6 py-3 font-semibold text-lg text-white bg-[#0B6B6B] hover:bg-[#084F4F] rounded-[6px] transition-colors flex items-center justify-center disabled:bg-[#F0F3F2] disabled:text-[#46534F] disabled:cursor-wait"
          >
            {isLoading ? 'Buscando…' : 'Buscar'}
          </button>
        </div>

        <p id="ir-hint-web" className="text-base text-[#46534F] mt-2">
          Digite o nome ou uma palavra sobre o serviço.
        </p>

        <p
          id="ir-error-web"
          role="alert"
          aria-live="polite"
          className="text-base font-semibold text-[#FF7A5C] mt-2 min-h-[24px]"
        >
          {erroValidacao}
        </p>
      </form>
    </section>
  );
};

export default SearchBar;
