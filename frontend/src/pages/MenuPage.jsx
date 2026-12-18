import { useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import { api } from '../api/api.js';
import FoodCard from '../components/FoodCard.jsx';
import { Empty, ErrorBox, Spinner } from '../components/ui.jsx';
import { useAuth } from '../context/AuthContext.jsx';
import { useCart } from '../context/CartContext.jsx';
import { usePolling } from '../hooks/usePolling.js';
import { CATEGORIES, CATEGORY_LABEL, CATEGORY_NOTE, inr } from '../utils/format.js';

export default function MenuPage() {
  const { user } = useAuth();
  const { data: menu, error, loading, refresh } = usePolling(() => api.getMenu(), { interval: 3000 });
  const { data: queue } = usePolling(() => api.getQueue(), { interval: 3000 });
  const { cart, count } = useCart();
  const [cat, setCat] = useState('ALL');
  const [q, setQ] = useState('');

  // Indicative only: cooking/meal minutes already queued in the same category + this item's prep time.
  // Snacks are ready-made and have no wait. The order's own estimatedReadyAt is authoritative.
  const backlog = useMemo(() => {
    if (!menu || !queue) return null;
    const byId = Object.fromEntries(menu.map((f) => [f.id, f]));
    const b = { SNACKS: 0, COOKING: 0, MEALS: 0 };
    queue.forEach((o) => o.items.forEach((it) => {
      const f = byId[it.foodId];
      if (f) b[f.category] += it.quantity * f.preparationTimeMinutes;
    }));
    return b;
  }, [menu, queue]);

  const filtered = useMemo(() => (menu || []).filter((f) => f.name.toLowerCase().includes(q.trim().toLowerCase())), [menu, q]);
  const countOf = (c) => filtered.filter((f) => c === 'ALL' || f.category === c).length;
  const sections = CATEGORIES.filter((c) => cat === 'ALL' || cat === c)
    .map((c) => ({ c, items: filtered.filter((f) => f.category === c) })).filter((s) => s.items.length);

  return (
    <>
      <section className="menu-hero">
        <div>
          <h1>Hi {user.name.split(' ')[0]}, what are you having?</h1>
          <p>Order from your seat, skip the queue, and pick up when it's ready.</p>
        </div>
        <input className="search" type="search" placeholder="Search food" value={q} onChange={(e) => setQ(e.target.value)} aria-label="Search food" />
      </section>

      <div className="tabs" role="tablist">
        {['ALL', ...CATEGORIES].map((c) => (
          <button key={c} role="tab" aria-selected={cat === c} className={cat === c ? 'tab active' : 'tab'} onClick={() => setCat(c)}>
            {c === 'ALL' ? 'All' : CATEGORY_LABEL[c]} <small>{countOf(c)}</small>
          </button>
        ))}
      </div>

      {loading && !menu ? <Spinner label="Loading menu…" /> : null}
      <ErrorBox error={error} onRetry={refresh} />
      {menu && sections.length === 0 && <Empty title="Nothing matches">Try another search or category.</Empty>}

      {sections.map(({ c, items }) => (
        <section key={c} className="menu-section">
          <div className="section-head">
            <h2>{CATEGORY_LABEL[c]}</h2>
            <span className="muted">{CATEGORY_NOTE[c]}</span>
          </div>
          <div className="food-grid">
            {items.map((f) => (
              <FoodCard key={f.id} food={f} estWaitMin={backlog ? backlog[f.category] + f.preparationTimeMinutes : undefined} />
            ))}
          </div>
        </section>
      ))}

      {count > 0 && (
        <Link to="/cart" className="cart-bar">
          <span>{count} item{count > 1 ? 's' : ''} in cart</span>
          <strong>{inr(cart.totalAmount)} · View cart</strong>
        </Link>
      )}
    </>
  );
}
