import { createContext, useCallback, useContext, useEffect, useState } from 'react';
import { api, AUTH_STORAGE_KEY } from '../api/api.js';
import { ApiError } from '../api/ApiError.js';

const AuthCtx = createContext(null);
export const useAuth = () => useContext(AuthCtx);

function load() {
  try { return JSON.parse(localStorage.getItem(AUTH_STORAGE_KEY)); } catch { return null; }
}

export function AuthProvider({ children }) {
  const [user, setUser] = useState(load);

  const logout = useCallback(() => {
    localStorage.removeItem(AUTH_STORAGE_KEY);
    setUser(null);
  }, []);

  // expectedRole keeps the two sign-in pages separate: a student cannot sign in on the
  // admin page (or the other way round). The session is only saved if the role matches.
  const login = useCallback(async (email, password, expectedRole) => {
    const res = await api.login({ email, password }); // {accessToken, userId, name, role}
    if (expectedRole && res.role !== expectedRole) {
      throw new ApiError(
        expectedRole === 'ADMIN'
          ? 'This is a student account. Use the Student sign in page.'
          : 'This is a canteen admin account. Use the Admin sign in page.',
        'WRONG_ROLE', 403);
    }
    localStorage.setItem(AUTH_STORAGE_KEY, JSON.stringify(res));
    setUser(res);
    return res;
  }, []);

  const register = useCallback((name, email, password) => api.register({ name, email, password }), []);

  useEffect(() => {
    window.addEventListener('queuebite:unauthorized', logout);
    return () => window.removeEventListener('queuebite:unauthorized', logout);
  }, [logout]);

  return <AuthCtx.Provider value={{ user, login, logout, register }}>{children}</AuthCtx.Provider>;
}
