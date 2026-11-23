// Valores en pesos tal como los escriben los bancos. Bancolombia mezcla
// formatos según el tipo de alerta: `$45.900,00`, `$25000.00`, `$469,000`,
// `$37000`. Regla: un separador seguido de exactamente dos dígitos al final
// son los centavos; cualquier otro punto o coma separa miles.

export function parseAmountCents(text: string): number | null {
  const raw = text.replace(/[$\s]/g, '');
  if (!/^\d[\d.,]*$/.test(raw)) return null;
  const decimals = /[.,](\d{2})$/.exec(raw);
  const whole = decimals ? raw.slice(0, -3) : raw;
  if (!/^\d{1,3}([.,]?\d{3})*$/.test(whole) && !/^\d+$/.test(whole)) {
    return null;
  }
  const pesos = Number(whole.replace(/[.,]/g, ''));
  const cents = decimals ? Number(decimals[1]) : 0;
  const total = pesos * 100 + cents;
  return Number.isSafeInteger(total) && total > 0 ? total : null;
}
