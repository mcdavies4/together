export function formatGBP(pence: number) {
  return new Intl.NumberFormat('en-GB', { style: 'currency', currency: 'GBP' }).format(pence / 100);
}
export function toPence(value: string) {
  const n = Number(value);
  if (!Number.isFinite(n) || n <= 0) throw new Error('Enter an amount greater than zero.');
  return Math.round(n * 100);
}
export function initials(name?: string | null) {
  return (name || 'T').split(' ').filter(Boolean).slice(0, 2).map(x => x[0]).join('').toUpperCase();
}
