import { useCart } from '../context/CartContext.jsx';
import { useToast } from '../context/ToastContext.jsx';
import { CATEGORY_LABEL, clock, formatPrep, inr, isReadyMade } from '../utils/format.js';
import FoodPhoto from './FoodPhoto.jsx';

export default function FoodCard({ food, estWaitMin }) {
  const { add, setQty, qtyOf, busyId } = useCart();
  const toast = useToast();
  const qty = qtyOf(food.id);
  const soldOut = !food.available || food.quantity <= 0;
  const ready = isReadyMade(food);
  const busy = busyId === food.id;
  const low = !soldOut && food.quantity <= 5;

  const act = async (fn) => {
    try { await fn(); } catch (e) { toast.error(e.message); }
  };

  return (
    <article className={`food-card cat-${food.category} ${soldOut ? 'sold-out' : ''}`}>
      <div className="food-art">
        <FoodPhoto food={food} />
        <em className="chip">{CATEGORY_LABEL[food.category]}</em>
      </div>
      <div className="food-body">
        <div className="food-top">
          <h3>{food.name}</h3>
          <span className="food-price">{inr(food.price)}</span>
        </div>

        {soldOut ? (
          <p className="restock">
            Out of stock{food.restockAt ? `. Expected back around ${clock(food.restockAt)}.` : '. No restock time set yet.'}
          </p>
        ) : (
          <>
            <div className="food-tags">
              {ready
                ? <span className="tag tag-ready">Ready to grab</span>
                : <span className="tag tag-cook">Prep {formatPrep(food.preparationTimeMinutes)}</span>}
              {!ready && <span className="tag tag-wait">Est. wait ~{formatPrep(estWaitMin ?? food.preparationTimeMinutes)}</span>}
              <span className={`tag ${low ? 'tag-low' : 'tag-stock'}`}>{low ? `Only ${food.quantity} left` : `${food.quantity} left`}</span>
            </div>
            {qty === 0 ? (
              <button className="btn btn-primary btn-block" disabled={busy} onClick={() => act(() => add(food.id, 1))}>
                Add to cart
              </button>
            ) : (
              <div className="stepper" aria-label={`Quantity of ${food.name}`}>
                <button disabled={busy} onClick={() => act(() => setQty(food.id, qty - 1))} aria-label="Decrease">−</button>
                <span>{qty}</span>
                <button disabled={busy || qty >= food.quantity} onClick={() => act(() => setQty(food.id, qty + 1))} aria-label="Increase">+</button>
              </div>
            )}
          </>
        )}
      </div>
    </article>
  );
}
