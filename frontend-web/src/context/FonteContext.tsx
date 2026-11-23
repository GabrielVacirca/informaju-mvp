import React, { createContext, useContext, useState, useEffect, useCallback, useMemo } from 'react';

export type EscalaFonte = 'padrao' | 'media' | 'grande';

export const ESCALA_FONTE_STORAGE_KEY = 'informaju_escala_fonte';

export interface ConfigEscalaFonte {
  nivel: EscalaFonte;
  fator: number;
  percentual: number;
  rotulo: string;
}

export const ESCALAS_FONTE: Record<EscalaFonte, ConfigEscalaFonte> = {
  padrao: {
    nivel: 'padrao',
    fator: 1,
    percentual: 100,
    rotulo: 'Padrão (100%)',
  },
  media: {
    nivel: 'media',
    fator: 1.15,
    percentual: 115,
    rotulo: 'Médio (115%)',
  },
  grande: {
    nivel: 'grande',
    fator: 1.3,
    percentual: 130,
    rotulo: 'Grande (130%)',
  },
};

const ORDEM_ESCALAS: EscalaFonte[] = ['padrao', 'media', 'grande'];

function ehEscalaValida(valor: unknown): valor is EscalaFonte {
  return valor === 'padrao' || valor === 'media' || valor === 'grande';
}

function lerEscalaInicial(): EscalaFonte {
  if (typeof window === 'undefined') {
    return 'padrao';
  }
  try {
    const salvo = window.localStorage.getItem(ESCALA_FONTE_STORAGE_KEY);
    if (ehEscalaValida(salvo)) {
      return salvo;
    }
  } catch {
    // Navegação privada ou localStorage bloqueado — opera em memória com 'padrao'
  }
  return 'padrao';
}

function aplicarEscalaNoDocumento(escala: EscalaFonte): void {
  if (typeof document === 'undefined') {
    return;
  }
  const config = ESCALAS_FONTE[escala];
  document.documentElement.style.fontSize = `${config.percentual}%`;
  document.documentElement.style.setProperty('--escala-fonte', String(config.fator));
  document.documentElement.setAttribute('data-escala-fonte', escala);
}

export interface FonteContextValue {
  escala: EscalaFonte;
  configEscala: ConfigEscalaFonte;
  podeDiminuir: boolean;
  podeAumentar: boolean;
  diminuirFonte: () => void;
  aumentarFonte: () => void;
  redefinirFonte: () => void;
  definirEscala: (novaEscala: EscalaFonte) => void;
}

const FonteContext = createContext<FonteContextValue | null>(null);

export const FonteProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const [escala, setEscala] = useState<EscalaFonte>(() => {
    const inicial = lerEscalaInicial();
    aplicarEscalaNoDocumento(inicial);
    return inicial;
  });

  useEffect(() => {
    aplicarEscalaNoDocumento(escala);
    if (typeof window !== 'undefined') {
      try {
        window.localStorage.setItem(ESCALA_FONTE_STORAGE_KEY, escala);
      } catch {
        // Ignora erro de escrita caso storage esteja indisponível
      }
    }
  }, [escala]);

  const diminuirFonte = useCallback(() => {
    setEscala((atual) => {
      const idx = ORDEM_ESCALAS.indexOf(atual);
      return idx > 0 ? ORDEM_ESCALAS[idx - 1] : atual;
    });
  }, []);

  const aumentarFonte = useCallback(() => {
    setEscala((atual) => {
      const idx = ORDEM_ESCALAS.indexOf(atual);
      return idx < ORDEM_ESCALAS.length - 1 ? ORDEM_ESCALAS[idx + 1] : atual;
    });
  }, []);

  const redefinirFonte = useCallback(() => {
    setEscala('padrao');
  }, []);

  const definirEscala = useCallback((novaEscala: EscalaFonte) => {
    if (ehEscalaValida(novaEscala)) {
      setEscala(novaEscala);
    }
  }, []);

  const value = useMemo<FonteContextValue>(() => {
    const idx = ORDEM_ESCALAS.indexOf(escala);
    return {
      escala,
      configEscala: ESCALAS_FONTE[escala],
      podeDiminuir: idx > 0,
      podeAumentar: idx < ORDEM_ESCALAS.length - 1,
      diminuirFonte,
      aumentarFonte,
      redefinirFonte,
      definirEscala,
    };
  }, [escala, diminuirFonte, aumentarFonte, redefinirFonte, definirEscala]);

  return <FonteContext.Provider value={value}>{children}</FonteContext.Provider>;
};

export function useFonte(): FonteContextValue {
  const ctx = useContext(FonteContext);
  if (!ctx) {
    throw new Error('useFonte deve ser utilizado dentro de um FonteProvider');
  }
  return ctx;
}
