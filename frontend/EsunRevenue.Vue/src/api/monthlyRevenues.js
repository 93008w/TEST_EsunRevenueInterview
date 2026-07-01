export async function fetchMonthlyRevenues(companyCode) {
  const apiBaseUrl = (import.meta.env.VITE_API_BASE_URL || '').replace(/\/$/, '');
  const query = companyCode ? `?companyCode=${encodeURIComponent(companyCode)}` : '';
  const response = await fetch(`${apiBaseUrl}/api/monthly-revenues${query}`);

  if (!response.ok) {
    throw new Error(`查詢失敗，HTTP ${response.status}`);
  }

  return response.json();
}
