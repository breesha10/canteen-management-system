import { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { api } from '../api/api.js';
import { Empty } from '../components/ui.jsx';
import { useCart } from '../context/CartContext.jsx';
import { useToast } from '../context/ToastContext.jsx';
import { syncClock } from '../utils/clock.js';
import { inr } from '../utils/format.js';

const DEV_LOCATION = import.meta.env.VITE_ALLOW_DEV_LOCATION === 'true';

export default function CartPage() {
  const { cart, setQty, remove, refresh, busyId } = useCart();
  const toast = useToast();
  const nav = useNavigate();
  const [method, setMethod] = useState('ONLINE');
  const [loc, setLoc] = useState(null); // {latitude, longitude, source}
  const [locBusy, setLocBusy] = useState(false);
  const [locError, setLocError] = useState('');
  const [placing, setPlacing] = useState(false);

  const act = async (fn) => { try { await fn(); } catch (e) { toast.error(e.message); } };

  const getLocation = () => {
    setLocError('');
    if (!navigator.geolocation) { setLocError('This browser does not support location.'); return; }
    setLocBusy(true);
    navigator.geolocation.getCurrentPosition(
      (p) => {
        setLoc({ latitude: p.coords.latitude, longitude: p.coords.longitude, source: 'gps' });
        setLocBusy(false);
      },
      (e) => {
        setLocBusy(false);
        setLocError(e.code === 1
          ? 'Location permission was denied. Allow location for this site in your browser, then try again.'
          : 'Could not get your location. Check that GPS or Wi-Fi location is on and try again.');
      },
      { enableHighAccuracy: true, timeout: 10000, maximumAge: 0 }
    );
  };

  const useDevLocation = () => setLoc({ latitude: null, longitude: null, source: 'dev' });

  const place = async () => {
    if (placing || !loc) return;
    setPlacing(true);
    try {
      const order = await api.createOrder({ paymentMethod: method, latitude: loc.latitude, longitude: loc.longitude });
      syncClock(order.createdAt);
      await refresh();
      nav(`/orders/${order.id}`);
    } catch (e) {
      toast.error(e.message);
      refresh();
    } finally { setPlacing(false); }
  };

  if (cart.items.length === 0) {
    return <Empty title="Your cart is empty"><Link to="/">Browse the menu</Link> to add something.</Empty>;
  }

  return (
    <div className="two-col">
      <section>
        <h1>Your cart</h1>
        <ul className="cart-list">
          {cart.items.map((it) => (
            <li key={it.foodId} className="cart-row">
              <div>
                <strong>{it.foodName}</strong>
                <span className="muted">{inr(it.unitPrice)} each</span>
              </div>
              <div className="stepper stepper-sm">
                <button disabled={busyId === it.foodId} onClick={() => act(() => setQty(it.foodId, it.quantity - 1))} aria-label="Decrease">−</button>
                <span>{it.quantity}</span>
                <button disabled={busyId === it.foodId} onClick={() => act(() => setQty(it.foodId, it.quantity + 1))} aria-label="Increase">+</button>
              </div>
              <strong className="line-total">{inr(it.unitPrice * it.quantity)}</strong>
              <button className="link-btn" disabled={busyId === it.foodId} onClick={() => act(() => remove(it.foodId))}>Remove</button>
            </li>
          ))}
        </ul>
      </section>

      <aside className="panel">
        <h2>Checkout</h2>
        <div className="sum-row"><span>Subtotal</span><span>{inr(cart.totalAmount)}</span></div>
        <div className="sum-row sum-total"><span>Total</span><span>{inr(cart.totalAmount)}</span></div>

        <h3>Payment</h3>
        <div className="radio-cards">
          <label className={method === 'ONLINE' ? 'sel' : ''}>
            <input type="radio" name="pm" checked={method === 'ONLINE'} onChange={() => setMethod('ONLINE')} />
            <span><strong>Online (UPI)</strong><small>Simulated for this demo. No real money moves.</small></span>
          </label>
          <label className={method === 'CASH' ? 'sel' : ''}>
            <input type="radio" name="pm" checked={method === 'CASH'} onChange={() => setMethod('CASH')} />
            <span><strong>Cash</strong><small>Pay cash when you collect your food.</small></span>
          </label>
        </div>

        <h3>Location check</h3>
        <p className="muted">You must be within 100 m of the canteen to order. The server makes the final check.</p>
        {loc ? (
          <div className={`loc-ok ${loc.source === 'dev' ? 'loc-dev' : ''}`}>
            {loc.source === 'dev'
              ? 'DEV ONLY: using a simulated canteen location, not your real position.'
              : 'Location captured from your device.'}
            <button className="link-btn" onClick={() => setLoc(null)}>Change</button>
          </div>
        ) : (
          <>
            <button className="btn btn-ghost btn-block" onClick={getLocation} disabled={locBusy}>
              {locBusy ? 'Finding you…' : 'Share my location'}
            </button>
            {locError && <p className="field-error">{locError}</p>}
            {DEV_LOCATION && (
              <button className="btn btn-dev btn-block" onClick={useDevLocation}>
                Development only: simulate being at the canteen
              </button>
            )}
          </>
        )}

        <button className="btn btn-primary btn-block btn-lg" disabled={!loc || placing} onClick={place}>
          {placing ? 'Placing order…' : `Place order · ${inr(cart.totalAmount)}`}
        </button>
        <p className="muted center small">After placing, you have 25 seconds to confirm.</p>
      </aside>
    </div>
  );
}
