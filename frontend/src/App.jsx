import { Navigate, Route, Routes } from 'react-router-dom';
import { AdminLayout, StudentLayout } from './components/Layouts.jsx';
import { useAuth } from './context/AuthContext.jsx';
import AuthPage from './pages/AuthPage.jsx';
import CartPage from './pages/CartPage.jsx';
import MenuPage from './pages/MenuPage.jsx';
import OrderPage from './pages/OrderPage.jsx';
import TrackPage from './pages/TrackPage.jsx';
import { ActiveOrdersPage, HistoryPage } from './pages/OrdersListPage.jsx';
import AdminDashboard from './pages/admin/AdminDashboard.jsx';
import AdminMenu from './pages/admin/AdminMenu.jsx';
import AdminOrders from './pages/admin/AdminOrders.jsx';


function Guard({ role, children }) {
  const { user } = useAuth();
  if (!user) return <Navigate to={role === 'ADMIN' ? '/admin/login' : '/login'} replace />;
  if (user.role !== role) return <Navigate to={user.role === 'ADMIN' ? '/admin' : '/'} replace />;
  return children;
}

function Public({ children }) {
  const { user } = useAuth();
  if (user) return <Navigate to={user.role === 'ADMIN' ? '/admin' : '/'} replace />;
  return children;
}

export default function App() {
  return (
    <Routes>
      <Route path="/login" element={<Public><AuthPage role="STUDENT" mode="login" /></Public>} />
      <Route path="/register" element={<Public><AuthPage role="STUDENT" mode="register" /></Public>} />
      <Route path="/admin/login" element={<Public><AuthPage role="ADMIN" mode="login" /></Public>} />

      <Route element={<Guard role="STUDENT"><StudentLayout /></Guard>}>
        <Route path="/" element={<MenuPage />} />
        <Route path="/cart" element={<CartPage />} />
        <Route path="/orders" element={<ActiveOrdersPage />} />
        <Route path="/track" element={<TrackPage />} />
        <Route path="/orders/:id" element={<OrderPage />} />
        <Route path="/history" element={<HistoryPage />} />
      </Route>

      <Route path="/admin" element={<Guard role="ADMIN"><AdminLayout /></Guard>}>
        <Route index element={<AdminDashboard />} />
        <Route path="orders" element={<AdminOrders />} />
        <Route path="payments" element={<Navigate to="/admin/orders" replace />} />
        <Route path="menu" element={<AdminMenu />} />
      </Route>

      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes>
  );
}
