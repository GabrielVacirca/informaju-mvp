/**
 * Cliente de API para comunicação com o backend Spring Boot.
 */

const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || '/api/v1';

export async function fetchHealth() {
  const response = await fetch(`${API_BASE_URL}/health`);
  if (!response.ok) {
    throw new Error(`Falha na verificação de saúde: ${response.statusText}`);
  }
  return response.json();
}
