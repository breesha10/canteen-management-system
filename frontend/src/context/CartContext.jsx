import { createContext, useCallback, useContext, useEffect, useState } from 'react';
import { api } from '../api/api.js';
import { useAuth } from './AuthContext.jsx';

const CartCtx = createContext(null);
export const useCart = () => useContext(CartCtx);

// The backend owns the cart (doubly linked list + HashMap). We only mirror its responses.
export function CartProvider({ children }) {
  const { user } = useAuth();
  const [cart, setCart] = useState({ items: [], totalAmount: 0 });
  const [busyId, setBusyId] = useState(null);

  const refresh = useCallback(async () => {
    try { setCart(await api.getCart()); } catch { /* shown by pages that need it */ }
  }, []);

  useEffect(() => {
    if (user?.role === 'STUDENT') refresh();
    else setCart({ items: [], totalAmount: 0 });
  }, [user, refresh]);

  // Each action returns the updated cart from the backend. busyId blocks double clicks.
  const run = async (id, fn) => {
    if (busyId !== null) return;
    setBusyId(id);
    try { setCart(await fn()); } finally { setBusyId(null); }
  };

  const value = {
    cart, refresh, busyId,
    count: cart.items.reduce((s, i) => s + i.quantity, 0),
    qtyOf: (foodId) => cart.items.find((i) => i.foodId === foodId)?.quantity || 0,
    add: (foodId, q = 1) => run(foodId, () => api.addCartItem(foodId, q)),
    setQty: (foodId, q) => run(foodId, () => api.updateCartItem(foodId, q)),
    remove: (foodId) => run(foodId, () => api.removeCartItem(foodId)),
  };
  return <CartCtx.Provider value={value}>{children}</CartCtx.Provider>;
}
