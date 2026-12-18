export const inr = (n) => `₹${Number(n ?? 0).toLocaleString('en-IN', { maximumFractionDigits: 2 })}`;

export const clock = (iso) =>
  iso ? new Date(iso).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }) : '-';

export const dateTime = (iso) =>
  iso ? new Date(iso).toLocaleString([], { day: 'numeric', month: 'short', hour: '2-digit', minute: '2-digit' }) : '-';

export function mmss(ms) {
  const s = Math.max(0, Math.ceil(ms / 1000));
  return `${String(Math.floor(s / 60)).padStart(2, '0')}:${String(s % 60).padStart(2, '0')}`;
}

export function toLocalInput(iso) {
  if (!iso) return '';
  const d = new Date(iso);
  const p = (n) => String(n).padStart(2, '0');
  return `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())}T${p(d.getHours())}:${p(d.getMinutes())}`;
}

export const STATUS_LABEL = {
  PENDING_CONFIRMATION: 'Confirm your order',
  PAYMENT_PENDING: 'Awaiting payment',
  PLACED: 'Placed',
  PROCESSING: 'Preparing',
  READY: 'Ready for pickup',
  COMPLETED: 'Completed',
  CANCELLED: 'Cancelled',
  EXPIRED: 'Expired',
};

export const CATEGORIES = ['SNACKS', 'COOKING', 'MEALS'];
export const CATEGORY_LABEL = { SNACKS: 'Snacks', COOKING: 'Cooking', MEALS: 'Meals' };

// An item with 0 preparation time is ready-made: no prep time and no waiting time are shown.
export const isReadyMade = (f) => Number(f.preparationTimeMinutes) === 0;

// preparationTimeMinutes can be fractional (the DB stores seconds). Under a minute -> seconds.
export function formatPrep(min) {
  const m = Number(min) || 0;
  if (m < 1) return `${Math.round(m * 60)} sec`;
  return `${Math.round(m * 10) / 10} min`;
}

export const foodSlug = (name) => name.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');

export const CATEGORY_NOTE = {
  SNACKS: 'Grab-and-go snacks and drinks.',
  COOKING: 'Cooked fresh after you order.',
  MEALS: 'Served hot at the counter.',
};
