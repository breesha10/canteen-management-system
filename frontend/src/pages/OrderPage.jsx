import { useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import { api } from '../api/api.js';
import { Countdown, ErrorBox, ProgressTracker, Spinner, StatusBadge, TokenCard } from '../components/ui.jsx';
import { useToast } from '../context/ToastContext.jsx';
import { useNow } from '../hooks/useNow.js';
import { usePolling } from '../hooks/usePolling.js';
import { clock, inr, mmss } from '../utils/format.js';

function Items({ order }) {
  return (
    <ul className="items-list">
      {order.items.map((i) => (
        <li key={i.foodId}><span>{i.quantity} × {i.foodName}</span><span>{inr(i.quantity * i.unitPrice)}</span></li>
      ))}
      <li className="items-total"><span>Total</span><span>{inr(order.totalAmount)}</span></li>
    </ul>
  );
}

function WaitCard({ order }) {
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
        {left !== null && left <= 0 && <small>Collect at the counter once it is marked ready.</small>}
      </div>
      <div className="stat">
        <span className="muted">Estimated pickup</span>
        <strong>{clock(order.estimatedReadyAt)}</strong>
      </div>
    </div>
  );
}

export default function OrderPage() {
  const { id } = useParams();
  const toast = useToast();
  const [busy, setBusy] = useState(false);
  const { data: order, error, loading, refresh, setData } = usePolling(() => api.getOrder(id), { interval: 3000, deps: [id] });

  const run = async (fn, okMsg) => {
    if (busy) return;
    setBusy(true);
    try {
      const res = await fn();
      if (res && res.id) setData(res); else await refresh();
      if (okMsg) toast.success(okMsg);
    } catch (e) { toast.error(e.message); refresh(); }
    finally { setBusy(false); }
  };

  if (loading && !order) return <Spinner label="Loading order…" />;
  if (error && !order) return <ErrorBox error={error} onRetry={refresh} />;
  if (!order) return null;

  const st = order.status;
  return (
    <div className="order-page">
      <div className="page-head">
        <div>
          <h1>Order #{order.id}</h1>
          <p className="muted">{order.paymentMethod === 'CASH' ? 'Cash payment' : 'Online payment (simulated)'}</p>
        </div>
        <StatusBadge status={st} />
      </div>
      <ErrorBox error={error} onRetry={refresh} />

      {st === 'PENDING_CONFIRMATION' && (
        <section className="panel confirm-panel">
          <h2>Confirm your order</h2>
          <p>Your items are held for you. Confirm before the timer ends or they go back on the menu.</p>
          <div className="big-timer"><Countdown to={order.expiresAt} /></div>
          <Items order={order} />
          <div className="btn-row">
            <button className="btn btn-primary btn-lg" disabled={busy} onClick={() => run(() => api.confirmOrder(order.id), 'Order confirmed')}>
              Confirm order
            </button>
            <button className="btn btn-ghost" disabled={busy} onClick={() => run(() => api.cancelOrder(order.id), 'Order cancelled')}>Cancel</button>
          </div>
        </section>
      )}

      {st === 'PAYMENT_PENDING' && order.paymentMethod === 'ONLINE' && (
        <section className="panel upi-panel">
          <div className="sim-ribbon">SIMULATED UPI PAYMENT · DEMO ONLY · NO REAL MONEY</div>
          <h2>Pay {inr(order.totalAmount)}</h2>
          <p className="muted">This screen imitates a UPI payment for the hackathon demo. Nothing is charged.</p>
          <div className="upi-fake">
            <span>Pay to</span><strong>queuebite@demo-upi</strong>
            <span>Time left to pay</span><strong><Countdown to={order.expiresAt} /></strong>
          </div>
          <div className="btn-row">
            <button className="btn btn-primary btn-lg" disabled={busy} onClick={() => run(() => api.demoConfirmPayment(order.id), 'Simulated payment confirmed')}>
              {busy ? 'Processing…' : `Pay ${inr(order.totalAmount)} (simulated)`}
            </button>
            <button className="btn btn-ghost" disabled={busy} onClick={() => run(() => api.cancelOrder(order.id), 'Order cancelled')}>Cancel order</button>
          </div>
        </section>
      )}

      {['PLACED', 'PROCESSING', 'READY', 'COMPLETED'].includes(st) && (
        <>
          <TokenCard token={order.token} status={st} orderId={order.id} />
          <section className="panel">
            <ProgressTracker status={st} />
            {st === 'READY' && <div className="ready-banner">Your order is ready. Show your token at the counter.</div>}
            {(st === 'PLACED' || st === 'PROCESSING') && <WaitCard order={order} />}
          </section>
          <div className="two-col">
            {st !== 'COMPLETED'
              ? <div className="panel"><h2>{order.paymentMethod === 'CASH' ? 'Pay ' + inr(order.totalAmount) + ' at pickup' : 'Demo payment confirmed'}</h2><p>Show your token at the counter when the order is ready.</p>
              {st === 'PLACED' && order.paymentMethod === 'CASH' && <button className="btn btn-ghost" disabled={busy} onClick={() => run(() => api.cancelOrder(order.id), 'Order cancelled')}>Cancel order</button>}</div>
              : <div className="panel"><h2>Collected</h2><p className="muted">This order is complete. Thanks for using QueueBite.</p></div>}
            <div className="panel"><h2>Items</h2><Items order={order} /></div>
          </div>
        </>
      )}

      {(st === 'EXPIRED' || st === 'CANCELLED') && (
        <section className="panel center">
          <h2>{st === 'EXPIRED' ? 'This order expired' : 'This order was cancelled'}</h2>
          <p className="muted">Your reserved items were released. No payment was taken.</p>
          <Link to="/" className="btn btn-primary">Back to menu</Link>
        </section>
      )}
    </div>
  );
}
