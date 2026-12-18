import { useEffect, useRef, useState } from 'react';
import { NavLink, Outlet, useNavigate } from 'react-router-dom';
import { api } from '../api/api.js';
import { useAuth } from '../context/AuthContext.jsx';
import { useCart } from '../context/CartContext.jsx';
import { useToast } from '../context/ToastContext.jsx';
import { usePolling } from '../hooks/usePolling.js';
import { dateTime } from '../utils/format.js';
import { MockBanner } from './ui.jsx';

// Polls /notifications every 3 s and shows each NEW notification as a toast.
// The backend creates the "about 2m30s before pickup" and "order ready" notifications.
function useNotifications() {
  const toast = useToast();
  const seen = useRef(null);
  const { data } = usePolling(() => api.getNotifications(), { interval: 3000 });
  useEffect(() => {
    if (!data) return;
    if (seen.current === null) { seen.current = new Set(data.map((n) => n.id)); return; }
    data.forEach((n) => {
      if (!seen.current.has(n.id)) { seen.current.add(n.id); toast.alert(n.message); }
    });
  }, [data]); // eslint-disable-line react-hooks/exhaustive-deps
  return data || [];
}

export function StudentLayout() {
  const { user, logout } = useAuth();
  const { count } = useCart();
  const nav = useNavigate();
  const notifications = useNotifications();
  const { data: active } = usePolling(() => api.getActiveOrders(), { interval: 3000 });
  const [open, setOpen] = useState(false);
  const activeCount = active?.length || 0;

  return (
    <div className="shell">
      <MockBanner />
      <header className="topbar">
        <NavLink to="/" className="brand">QueueBite</NavLink>
        <nav className="topnav">
          <NavLink to="/" end>Menu</NavLink>
          <NavLink to="/orders">Orders{activeCount > 0 && <i className="pip">{activeCount}</i>}</NavLink>
          <NavLink to="/track">Track order</NavLink>
          <NavLink to="/history">History</NavLink>
          <NavLink to="/cart">Cart{count > 0 && <i className="pip">{count}</i>}</NavLink>
        </nav>
        <div className="topbar-right">
          <div className="bell-wrap">
            <button className="btn btn-ghost btn-sm" onClick={() => setOpen((o) => !o)} aria-expanded={open}>
              Alerts{notifications.length > 0 && <i className="pip pip-orange">{notifications.length}</i>}
            </button>
            {open && (
              <div className="bell-panel">
                {notifications.length === 0 ? <p className="muted">No notifications yet.</p> :
                  notifications.slice().reverse().slice(0, 12).map((n) => (
                    <button key={n.id} className="bell-item" onClick={() => { setOpen(false); nav(`/orders/${n.orderId}`); }}>
                      <span>{n.message}</span><small>{dateTime(n.createdAt)}</small>
                    </button>
                  ))}
              </div>
            )}
          </div>
          <span className="who">{user.name}</span>
          <button className="btn btn-ghost btn-sm" onClick={logout}>Sign out</button>
        </div>
      </header>
      <main className="page"><Outlet /></main>
    </div>
  );
}

export function AdminLayout() {
  const { user, logout } = useAuth();
  return (
    <div className="admin-shell">
      <aside className="sidebar">
        <div className="brand brand-light">QueueBite<small>Admin</small></div>
        <nav>
          <NavLink to="/admin" end>Dashboard</NavLink>
          <NavLink to="/admin/orders">Live orders</NavLink>

          <NavLink to="/admin/menu">Menu and stock</NavLink>
        </nav>
        <div className="sidebar-foot">
          <span>{user.name}</span>
          <button className="btn btn-ghost-light btn-sm" onClick={logout}>Sign out</button>
        </div>
      </aside>
      <div className="admin-main">
        <MockBanner />
        <main className="page"><Outlet /></main>
      </div>
    </div>
  );
}
