import { useMemo, useState } from 'react';
import { api } from '../../api/api.js';
import { Empty, ErrorBox, Spinner } from '../../components/ui.jsx';
import { useToast } from '../../context/ToastContext.jsx';
import { usePolling } from '../../hooks/usePolling.js';
import { CATEGORIES, CATEGORY_LABEL, clock } from '../../utils/format.js';

const COLUMNS = [
  { status: 'PLACED', title: 'Waiting to start' },
  { status: 'PROCESSING', title: 'Preparing' },
  { status: 'READY', title: 'Ready for pickup' },
];

function OrderTicket({ order, catOf, onChanged }) {
  const toast = useToast();

  const [busy, setBusy] = useState(false);
  const run = async (fn, msg) => {
    if (busy) return;
    setBusy(true);
    try { await fn(); toast.success(msg); onChanged(); }
    catch (e) { toast.error(e.message); } finally { setBusy(false); }
  };
  const groups = {};
  order.items.forEach((i) => { (groups[catOf[i.foodId] || 'OTHER'] ||= []).push(i); });

  return (
    <div className="admin-ticket">
      <div className="at-top"><strong>{order.token}</strong><span className="muted">#{order.id}</span></div>
      {Object.entries(groups).map(([cat, items]) => (
        <div key={cat} className="at-group">
          <span className={`chip cat-${cat}`}>{CATEGORY_LABEL[cat] || cat}</span>
          {items.map((i) => <span key={i.foodId}>{i.quantity} × {i.foodName}</span>)}
        </div>
      ))}
      {order.status !== 'READY' && <small className="muted">Pickup about {clock(order.estimatedReadyAt)}</small>}
      {order.status === 'PLACED' && (
        <button className="btn btn-primary btn-sm btn-block" disabled={busy} onClick={() => run(() => api.adminSetStatus(order.id, 'PROCESSING'), `Started ${order.token}`)}>Start preparation</button>
      )}
      {order.status === 'PROCESSING' && (
        <button className="btn btn-primary btn-sm btn-block" disabled={busy} onClick={() => run(() => api.adminSetStatus(order.id, 'READY'), `${order.token} is ready`)}>Mark ready</button>
      )}
      {order.status === 'READY' && (
        <button className="btn btn-primary btn-sm btn-block" disabled={busy}
          onClick={() => {
            const cash = order.paymentMethod === 'CASH';
            if (!window.confirm(cash ? 'Confirm receipt of ₹' + order.totalAmount + ' and supply ' + order.token + '?' : 'Confirm supply of ' + order.token + '?')) return;
            run(() => cash ? api.adminApproveCash(order.id) : api.adminCompleteOrder(order.id), order.token + ' supplied')
          }}>
          {order.paymentMethod === 'CASH' ? 'Cash received & supplied • ₹' + order.totalAmount : 'Supplied'}
        </button>
      )}
    </div>
  );
}

export default function AdminOrders() {
  const { data: orders, error, loading, refresh } = usePolling(() => api.adminGetOrders(), { interval: 3000 });
  const { data: menu } = usePolling(() => api.getMenu(), { interval: 15000 });
  const [cat, setCat] = useState('ALL');
  const catOf = useMemo(() => Object.fromEntries((menu || []).map((f) => [f.id, f.category])), [menu]);

  if (loading && !orders) return <Spinner />;
  const live = (orders || []).filter((o) => ['PLACED', 'PROCESSING', 'READY'].includes(o.status))
    .filter((o) => cat === 'ALL' || o.items.some((i) => catOf[i.foodId] === cat));

  return (
    <>
      <div className="page-head"><div><h1>Live orders</h1><p className="muted">Mixed orders appear under every category they contain.</p></div></div>
      <div className="tabs">
        {['ALL', ...CATEGORIES].map((c) => (
          <button key={c} className={cat === c ? 'tab active' : 'tab'} onClick={() => setCat(c)}>{c === 'ALL' ? 'All' : CATEGORY_LABEL[c]}</button>
        ))}
      </div>
      <ErrorBox error={error} onRetry={refresh} />
      {live.length === 0 && <Empty title="No live orders">Confirmed cash and paid online orders appear here.</Empty>}
      <div className="kanban">
        {COLUMNS.map((col) => {
          const list = live.filter((o) => o.status === col.status).sort((a,b)=>a.queuePosition-b.queuePosition || a.id-b.id);
          return (
            <section key={col.status} className="kan-col">
              <h3>{col.title} <i className="pip">{list.length}</i></h3>
              {list.map((o) => <OrderTicket key={o.id} order={o} catOf={catOf} onChanged={refresh} />)}
            </section>
          );
        })}
      </div>
    </>
  );
}
