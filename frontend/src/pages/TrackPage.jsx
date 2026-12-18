import { Link } from 'react-router-dom';
import { api } from '../api/api.js';
import { Empty, ErrorBox, ProgressTracker, Spinner, StatusBadge, TokenCard } from '../components/ui.jsx';
import { useNow } from '../hooks/useNow.js';
import { usePolling } from '../hooks/usePolling.js';
import { clock, inr, mmss } from '../utils/format.js';

// Student-only live tracking. Shows every active order with the 4 stages:
// 1) Placed  2) Preparing  3) Ready  4) Completed.
// All values (status, queue position, ETA) come from the server; this page only displays them.

const NOTE = {
  PENDING_CONFIRMATION: 'Confirm your order before the timer ends or the items go back on the menu.',
  PAYMENT_PENDING: 'Waiting for your payment. The order joins the queue once it is paid.',
  PLACED: 'You are in the queue. The canteen will start preparing your order soon.',
  PROCESSING: 'The canteen is preparing your order now.',
  READY: 'Your order is ready. Show your token at the counter.',
};

function WaitStats({ order }) {
  const now = useNow(1000);
  const left = order.estimatedReadyAt ? new Date(order.estimatedReadyAt).getTime() - now : null;
  return (
    <div className="wait-grid">
      <div className="stat">
        <span className="muted">Queue position</span>
        <strong>{order.queuePosition ? `#${order.queuePosition}` : '-'}</strong>
      </div>
      <div className="stat">
        <span className="muted">Estimated wait</span>
        <strong className="mono">{left === null ? '--:--' : left > 0 ? mmss(left) : 'Almost'}</strong>
      </div>
      <div className="stat">
        <span className="muted">Estimated pickup</span>
        <strong>{clock(order.estimatedReadyAt)}</strong>
      </div>
    </div>
  );
}

function TrackCard({ order }) {
  const st = order.status;
  const inQueue = ['PLACED', 'PROCESSING', 'READY'].includes(st);
  return (
    <section className="panel track-card">
      {order.token && <TokenCard token={order.token} status={st} orderId={order.id} />}
      {!order.token && (
        <div className="track-head">
          <div>
            <h2>Order #{order.id}</h2>
            <p className="muted">{inr(order.totalAmount)}</p>
          </div>
          <StatusBadge status={st} />
        </div>
      )}

      {inQueue ? <ProgressTracker status={st} /> : (
        <div className="track-wait">
          <p>{NOTE[st]}</p>
          <Link className="btn btn-primary" to={`/orders/${order.id}`}>
            {st === 'PENDING_CONFIRMATION' ? 'Confirm order' : 'Go to payment'}
          </Link>
        </div>
      )}

      {inQueue && <p className={st === 'READY' ? 'ready-banner' : 'muted'}>{NOTE[st]}</p>}
      {(st === 'PLACED' || st === 'PROCESSING') && <WaitStats order={order} />}

      <p className="muted track-items">{order.items.map((i) => `${i.quantity} × ${i.foodName}`).join(', ')}</p>
      <Link to={`/orders/${order.id}`} className="link-btn">View order and token</Link>
    </section>
  );
}

export default function TrackPage() {
  const { data, error, loading, refresh } = usePolling(() => api.getActiveOrders(), { interval: 3000 });
  if (loading && !data) return <Spinner label="Loading your orders…" />;
  const orders = (data || []).slice().sort((a, b) => b.id - a.id);

  return (
    <>
      <div className="page-head">
        <div>
          <h1>Track your order</h1>
          <p className="muted">Updates every 3 seconds. You get an alert about 2 minutes 30 seconds before pickup.</p>
        </div>
      </div>
      <ErrorBox error={error} onRetry={refresh} />
      {data && data.length === 0 && (
        <Empty title="No order to track"><Link to="/">Order something from the menu.</Link></Empty>
      )}
      {orders.map((o) => <TrackCard key={o.id} order={o} />)}
    </>
  );
}
