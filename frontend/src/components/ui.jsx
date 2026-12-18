
import { USE_MOCK } from '../api/api.js';
import { useNow } from '../hooks/useNow.js';
import { STATUS_LABEL, mmss } from '../utils/format.js';

export function MockBanner() {
  if (!USE_MOCK) return null;
  return (
    <div className="mock-banner">
      Mock mode: data is fake and stored in this browser only. Set VITE_USE_MOCK=false to use the real backend.
    </div>
  );
}

export function Spinner({ label = 'Loading…' }) {
  return <div className="state"><span className="spinner" aria-hidden="true" />{label}</div>;
}

export function Empty({ title, children }) {
  return (
    <div className="state empty">
      <strong>{title}</strong>
      {children && <p>{children}</p>}
    </div>
  );
}

export function ErrorBox({ error, onRetry }) {
  if (!error) return null;
  return (
    <div className="error-box" role="alert">
      <span>{error.message}</span>
      {onRetry && <button className="btn btn-ghost btn-sm" onClick={onRetry}>Retry</button>}
    </div>
  );
}

export function StatusBadge({ status }) {
  return <span className={`badge badge-${status}`}>{STATUS_LABEL[status] || status}</span>;
}

export function Countdown({ to, className = '' }) {
  const now = useNow(500);
  if (!to) return <span className={className}>--:--</span>;
  return <span className={`mono ${className}`}>{mmss(new Date(to).getTime() - now)}</span>;
}

const STAGES = [
  { key: 'PLACED', label: 'Placed' },
  { key: 'PROCESSING', label: 'Preparing' },
  { key: 'READY', label: 'Ready' },
  { key: 'COMPLETED', label: 'Completed' },
];

export function ProgressTracker({ status }) {
  const idx = STAGES.findIndex((s) => s.key === status);
  return (
    <ol className="tracker" aria-label="Order progress">
      {STAGES.map((s, i) => (
        <li key={s.key} className={i < idx ? 'done' : i === idx ? 'current' : ''}>
          <span className="tracker-dot">{i < idx ? '✓' : ''}</span>
          <span className="tracker-label">{s.label}</span>
        </li>
      ))}
    </ol>
  );
}

export function TokenCard({ token, status, orderId }) {
  return (
    <div className="ticket">
      <div className="ticket-main">
        <span className="muted">Your token</span>
        <strong className="ticket-token">{token}</strong>
      </div>
      <div className="ticket-stub">
        <span>Order #{orderId}</span>
        <StatusBadge status={status} />
      </div>
    </div>
  );
}
