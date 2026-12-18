import { ApiError } from './ApiError.js';
export const USE_MOCK = false;
export const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || 'http://localhost:8080/api';
export const AUTH_STORAGE_KEY = 'queuebite_live_auth';

function getToken() {
  try {
    return JSON.parse(localStorage.getItem(AUTH_STORAGE_KEY))?.accessToken || null;
  } catch {
    return null;
  }
}

async function request(method, path, body) {
  const headers = { 'Content-Type': 'application/json' };
  const token = getToken();
  if (token) headers.Authorization = `Bearer ${token}`;

  let res;
  try {
    res = await fetch(`${API_BASE_URL}${path}`, {
      method,
      headers,
      body: body === undefined ? undefined : JSON.stringify(body),
    });
  } catch {
    throw new ApiError(
      `Cannot reach the server at ${API_BASE_URL}. Check that the backend is running on port 8080.`,
      'NETWORK_ERROR'
    );
  }

  const text = await res.text();
  let data = null;
  if (text) {
    try { data = JSON.parse(text); } catch { data = null; }
  }

  if (!res.ok) {
    if (res.status === 401 && token) {
      window.dispatchEvent(new Event('queuebite:unauthorized'));
    }
    throw new ApiError(
      data?.message || `Request failed (HTTP ${res.status})`,
      data?.code || `HTTP_${res.status}`,
      res.status
    );
  }
  return data;
}

const realApi = {
  // auth
  register: (b) => request('POST', '/auth/register', b),
  login: (b) => request('POST', '/auth/login', b),
  // menu
  getMenu: () => request('GET', '/menu'),
  adminCreateFood: (f) => request('POST', '/admin/menu', f),
  adminUpdateFood: (id, f) => request('PUT', `/admin/menu/${id}`, f),
  adminDeleteFood: (id) => request('DELETE', `/admin/menu/${id}`),
  // cart
  getCart: () => request('GET', '/cart'),
  addCartItem: (foodId, quantity) => request('POST', '/cart/items', { foodId, quantity }),
  updateCartItem: (foodId, quantity) => request('PUT', `/cart/items/${foodId}`, { quantity }),
  removeCartItem: (foodId) => request('DELETE', `/cart/items/${foodId}`),
  // orders
  createOrder: (b) => request('POST', '/orders', b),
  confirmOrder: (id) => request('POST', `/orders/${id}/confirm`),
  cancelOrder: (id) => request('POST', `/orders/${id}/cancel`),
  demoConfirmPayment: (id) => request('POST', `/orders/${id}/payment/demo-confirm`),
  getOrder: (id) => request('GET', `/orders/${id}`),
  getHistory: () => request('GET', '/orders/history'),
  getActiveOrders: () => request('GET', '/orders/active'),
  // admin
  adminGetOrders: () => request('GET', '/admin/orders'),
  adminApproveCash: (id) => request('POST', `/admin/orders/${id}/approve-cash`),
  adminSetStatus: (id, status) => request('PATCH', `/admin/orders/${id}/status`, { status }),
  adminCompleteOrder: (id) => request('POST', `/admin/orders/${id}/complete`),
  adminDashboard: () => request('GET', '/admin/dashboard'),
  // shared
  getQueue: () => request('GET', '/queue'),
  getNotifications: () => request('GET', '/notifications'),
};

export const api = realApi;
