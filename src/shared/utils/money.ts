const currencyFormatter = new Intl.NumberFormat('pt-BR', {
  style: 'currency',
  currency: 'BRL',
});

/**
 * Formats an integer amount of cents as Brazilian Real.
 * Monetary values are kept as integer cents throughout the domain layer.
 */
export function formatBRLFromCents(amountCents: number): string {
  if (!Number.isSafeInteger(amountCents)) {
    throw new RangeError('amountCents must be a safe integer.');
  }

  return currencyFormatter.format(amountCents / 100);
}
