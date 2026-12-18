import { api } from '../../api/api.js';
import { ErrorBox, Spinner, StatusBadge } from '../../components/ui.jsx';
import { useAuth } from '../../context/AuthContext.jsx';
import { usePolling } from '../../hooks/usePolling.js';
import { CATEGORIES, CATEGORY_LABEL, inr } from '../../utils/format.js';

export default function AdminDashboard() {
  const { user } = useAuth();
  const { data: d, error, loading, refresh } = usePolling(() => api.adminDashboard(), { interval: 3000 });
  const { data: orders } = usePolling(() => api.adminGetOrders(), { interval: 3000 });
  const { data: menu } = usePolling(() => api.getMenu(), { interval: 6000 });
  if (loading && !d) return <Spinner />;
  const count = (s) => (orders || []).filter((o) => o.status === s).length;
  const low = (menu || []).filter((f) => f.available && f.quantity > 0 && f.quantity <= 5);
  const out = (menu || []).filter((f) => !f.available || f.quantity <= 0);

  return (
    <>
      <div className="page-head">
        <div><h1>Welcome, {user.name}</h1><p className="muted">Canteen dashboard. Updates every 3 seconds.</p></div>
      </div>
      <ErrorBox error={error} onRetry={refresh} />
      {d && (
        <div className="stat-grid">
          <div className="stat-card"><span>Total orders</span><strong>{d.totalOrders}</strong></div>
          <div className="stat-card"><span>Pending orders</span><strong>{d.pendingOrders}</strong></div>
          <div className="stat-card"><span>Completed</span><strong>{d.completedOrders}</strong></div>
          <div className="stat-card accent"><span>Revenue</span><strong>{inr(d.totalRevenue)}</strong></div>
          <div className="stat-card"><span>Average wait</span><strong>{d.averageWaitingTimeMinutes} min</strong></div>
        </div>
      )}

      <h2>Kitchen right now</h2>
      <div className="stat-grid small">
        {[['PAYMENT_PENDING', 'Awaiting payment'], ['PLACED', 'Waiting to start'], ['PROCESSING', 'Preparing'], ['READY', 'Ready, not collected']].map(([s, label]) => (
          <div key={s} className="stat-card"><span>{label}</span><strong>{count(s)}</strong></div>
        ))}
      </div>

      <div className="dash-cols">
        <section>
          <h2>Menu stock</h2>
          <div className="cat-cards">
            {CATEGORIES.map((c) => {
              const items = (menu || []).filter((f) => f.category === c);
              return (
                <div key={c} className={`cat-card cat-${c}`}>
                  <strong>{CATEGORY_LABEL[c]}</strong>
                  <span>{items.length} items</span>
                  <small>{items.filter((f) => !f.available || f.quantity <= 0).length} out of stock</small>
                </div>
              );
            })}
          </div>
          {low.length > 0 && (
            <div className="alert-list">
              <h3>Running low</h3>
              {low.map((f) => <div key={f.id}><span>{f.name}</span><strong>{f.quantity} left</strong></div>)}
            </div>
          )}
          {out.length > 0 && (
            <div className="alert-list alert-out">
              <h3>Out of stock</h3>
              {out.map((f) => <div key={f.id}><span>{f.name}</span><strong>Restock needed</strong></div>)}
            </div>
          )}
        </section>

        <section>
          <h2>Recent orders</h2>
          <div className="table-wrap">
            <table className="table">
              <thead><tr><th>Order</th><th>Amount</th><th>Status</th></tr></thead>
              <tbody>
                {(orders || []).slice(0, 8).map((o) => (
                  <tr key={o.id}><td><strong>{o.token || `#${o.id}`}</strong></td><td>{inr(o.totalAmount)}</td><td><StatusBadge status={o.status} /></td></tr>
                ))}
                {(orders || []).length === 0 && <tr><td colSpan="3" className="muted">No orders yet.</td></tr>}
              </tbody>
            </table>
          </div>
        </section>
      </div>
    </>
  );
}
