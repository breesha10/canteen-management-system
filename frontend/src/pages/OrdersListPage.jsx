import { Link } from 'react-router-dom';
import { api } from '../api/api.js';
import { Empty, ErrorBox, Spinner, StatusBadge } from '../components/ui.jsx';
import { usePolling } from '../hooks/usePolling.js';
import { clock, dateTime, inr } from '../utils/format.js';

export function ActiveOrdersPage() {
  const { data, error, loading, refresh } = usePolling(() => api.getActiveOrders(), { interval: 3000 });
  if (loading && !data) return <Spinner />;
  return (
    <>
      <h1>Active orders</h1>
      <ErrorBox error={error} onRetry={refresh} />
      {data && data.length === 0 && <Empty title="No active orders"><Link to="/">Order something from the menu.</Link></Empty>}
      <div className="order-cards">
        {(data || []).map((o) => (
          <Link key={o.id} to={`/orders/${o.id}`} className="order-card">
            <div className="order-card-top">
              <strong>{o.token || `Order #${o.id}`}</strong><StatusBadge status={o.status} />
            </div>
            <p>{o.items.map((i) => `${i.quantity} × ${i.foodName}`).join(', ')}</p>
            <div className="order-card-foot">
              <span>{inr(o.totalAmount)}</span>
              {o.queuePosition ? <span>Queue #{o.queuePosition}</span> : null}
              {o.estimatedReadyAt && ['PLACED', 'PROCESSING'].includes(o.status) ? <span>Pickup about {clock(o.estimatedReadyAt)}</span> : null}
            </div>
          </Link>
        ))}
      </div>
    </>
  );
}

export function HistoryPage() {
  const { data, error, loading, refresh } = usePolling(() => api.getHistory(), { interval: 3000 });
  if (loading && !data) return <Spinner />;
  return (
    <>
      <h1>Order history</h1>
      <ErrorBox error={error} onRetry={refresh} />
      {data && data.length === 0 && <Empty title="No completed orders yet">Orders show up here after you collect them.</Empty>}
      <div className="order-cards">
        {(data || []).map((o) => (
          <Link key={o.id} to={`/orders/${o.id}`} className="order-card">
            <div className="order-card-top"><strong>{o.token} · Order #{o.id}</strong><StatusBadge status={o.status} /></div>
            <p>{o.items.map((i) => `${i.quantity} × ${i.foodName}`).join(', ')}</p>
            <div className="order-card-foot"><span>{inr(o.totalAmount)}</span><span>{dateTime(o.createdAt)}</span></div>
          </Link>
        ))}
      </div>
    </>
  );
}
