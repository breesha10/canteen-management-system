import { useState } from 'react';
import { api } from '../../api/api.js';
import { Empty, ErrorBox, Spinner } from '../../components/ui.jsx';
import { useToast } from '../../context/ToastContext.jsx';
import { usePolling } from '../../hooks/usePolling.js';
import { CATEGORIES, CATEGORY_LABEL, clock, formatPrep, inr, isReadyMade, toLocalInput } from '../../utils/format.js';
import FoodPhoto from '../../components/FoodPhoto.jsx';

const BLANK = { name: '', category: 'SNACKS', price: '', quantity: '', preparationTimeMinutes: '', available: true, restockAt: '' };

function FoodForm({ initial, onClose, onSaved }) {
  const toast = useToast();
  const editing = Boolean(initial?.id);
  const [f, setF] = useState(initial ? { ...initial, restockAt: toLocalInput(initial.restockAt) } : BLANK);
  const [busy, setBusy] = useState(false);
  const [err, setErr] = useState('');
  const set = (k) => (e) => setF({ ...f, [k]: e.target.type === 'checkbox' ? e.target.checked : e.target.value });

  const submit = async (e) => {
    e.preventDefault();
    if (busy) return;
    setBusy(true); setErr('');
    const body = {
      name: f.name.trim(), category: f.category,
      price: Number(f.price), quantity: Number(f.quantity),
      preparationTimeMinutes: Number(f.preparationTimeMinutes),
      available: Number(f.quantity) > 0 ? f.available : false,
      restockAt: f.restockAt ? new Date(f.restockAt).toISOString() : null,
    };
    try {
      if (editing) await api.adminUpdateFood(initial.id, body); else await api.adminCreateFood(body);
      toast.success(editing ? 'Item updated' : 'Item added');
      onSaved();
    } catch (e2) { setErr(e2.message); } finally { setBusy(false); }
  };

  return (
    <div className="modal-back" onClick={onClose}>
      <form className="modal" onClick={(e) => e.stopPropagation()} onSubmit={submit}>
        <h2>{editing ? `Edit ${initial.name}` : 'Add menu item'}</h2>
        <label>Name<input required value={f.name} onChange={set('name')} /></label>
        <div className="grid-2">
          <label>Category
            <select value={f.category} onChange={set('category')}>{CATEGORIES.map((c) => <option key={c} value={c}>{CATEGORY_LABEL[c]}</option>)}</select>
          </label>
          <label>Price (₹)<input required type="number" min="0.01" step="0.01" value={f.price} onChange={set('price')} /></label>
          <label>Quantity<input required type="number" min="0" step="1" value={f.quantity} onChange={set('quantity')} /></label>
          <label>Prep time (minutes)<input required type="number" min="1" max="180" step="1" value={f.preparationTimeMinutes} onChange={set('preparationTimeMinutes')} /></label>
        </div>
        <label className="check"><input type="checkbox" checked={f.available} onChange={set('available')} /> Available to order</label>
        <label>Expected restock time (for sold-out items)
          <input type="datetime-local" value={f.restockAt} onChange={set('restockAt')} />
        </label>
        {err && <div className="error-box" role="alert">{err}</div>}
        <div className="btn-row">
          <button className="btn btn-primary" disabled={busy}>{busy ? 'Saving…' : 'Save item'}</button>
          <button type="button" className="btn btn-ghost" onClick={onClose}>Cancel</button>
        </div>
      </form>
    </div>
  );
}

export default function AdminMenu() {
  const toast = useToast();
  const { data: menu, error, loading, refresh } = usePolling(() => api.getMenu(), { interval: 3000 });
  const [editing, setEditing] = useState(null); // null | 'new' | food
  const [busyId, setBusyId] = useState(null);
  const [cat, setCat] = useState('ALL');

  const del = async (f) => {
    if (busyId || !window.confirm(`Delete ${f.name}? This cannot be undone.`)) return;
    setBusyId(f.id);
    try { await api.adminDeleteFood(f.id); toast.success(`${f.name} deleted`); refresh(); }
    catch (e) { toast.error(e.message); } finally { setBusyId(null); }
  };

  if (loading && !menu) return <Spinner />;
  return (
    <>
      <div className="page-head">
        <div><h1>Menu and stock</h1><p className="muted">Changes show on student screens within a few seconds.</p></div>
        <button className="btn btn-primary" onClick={() => setEditing('new')}>Add item</button>
      </div>
      <div className="tabs">
        {['ALL', ...CATEGORIES].map((c) => (
          <button key={c} className={cat === c ? 'tab active' : 'tab'} onClick={() => setCat(c)}>
            {c === 'ALL' ? 'All' : CATEGORY_LABEL[c]} <small>{(menu || []).filter((f) => c === 'ALL' || f.category === c).length}</small>
          </button>
        ))}
      </div>
      <ErrorBox error={error} onRetry={refresh} />
      {menu && menu.length === 0 && <Empty title="The menu is empty">Add your first item.</Empty>}
      <div className="table-wrap">
        <table className="table">
          <thead><tr><th>Item</th><th>Category</th><th>Price</th><th>Stock</th><th>Prep</th><th>Status</th><th /></tr></thead>
          <tbody>
            {(menu || []).filter((f) => cat === 'ALL' || f.category === cat).map((f) => {
              const out = !f.available || f.quantity <= 0;
              return (
                <tr key={f.id}>
                  <td><span className="name-cell"><FoodPhoto food={f} className="thumb" /><strong>{f.name}</strong></span></td>
                  <td><span className={`chip cat-${f.category}`}>{CATEGORY_LABEL[f.category]}</span></td>
                  <td>{inr(f.price)}</td>
                  <td>{f.quantity}</td>
                  <td>{isReadyMade(f) ? <span className="tag tag-ready">Ready-made</span> : formatPrep(f.preparationTimeMinutes)}</td>
                  <td>{out ? <span className="badge badge-CANCELLED">Out{f.restockAt ? ` · back ${clock(f.restockAt)}` : ''}</span> : <span className="badge badge-READY">Available</span>}</td>
                  <td className="row-actions">
                    <button className="link-btn" onClick={() => setEditing(f)}>Edit</button>
                    <button className="link-btn danger" disabled={busyId === f.id} onClick={() => del(f)}>Delete</button>
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>
      {editing && (
        <FoodForm initial={editing === 'new' ? null : editing} onClose={() => setEditing(null)}
          onSaved={() => { setEditing(null); refresh(); }} />
      )}
    </>
  );
}
