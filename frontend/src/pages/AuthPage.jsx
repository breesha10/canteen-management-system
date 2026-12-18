import { useState } from 'react';
import { Link, NavLink, useNavigate } from 'react-router-dom';
import { USE_MOCK } from '../api/api.js';
import { MockBanner } from '../components/ui.jsx';
import { useAuth } from '../context/AuthContext.jsx';
import { useToast } from '../context/ToastContext.jsx';

const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;

function validateEmail(raw) {
  const v = raw.trim();
  if (!v) return 'Enter your email address.';
  if (/\s/.test(v)) return 'Email cannot contain spaces.';
  if (!v.includes('@')) return 'Email must include "@", like name@college.edu.';
  if (v.split('@').length > 2) return 'Email can have only one "@".';
  const [local, domain] = v.split('@');
  if (!local) return 'Add the part before "@", like name@college.edu.';
  if (!domain) return 'Add the part after "@", like name@college.edu.';
  if (!domain.includes('.') || domain.startsWith('.') || domain.endsWith('.')) return 'The part after "@" needs a dot, like college.edu.';
  if (!EMAIL_RE.test(v)) return 'Enter a valid email like name@college.edu.';
  return '';
}
const validateName = (v) => {
  const t = v.trim();
  if (!t) return 'Enter your full name.';
  if (t.length < 2) return 'Name must be at least 2 characters.';
  if (!/^[A-Za-z][A-Za-z .'-]*$/.test(t)) return 'Name can only have letters and spaces.';
  return '';
};
const validatePassword = (v, strict) => {
  if (!v) return 'Enter your password.';
  if (strict && v.length < 8) return 'Password must be at least 8 characters.';
  return '';
};

function Field({ label, error, children }) {
  return (
    <label className={error ? 'field has-error' : 'field'}>
      {label}
      {children}
      {error && <span className="field-msg" role="alert">{error}</span>}
    </label>
  );
}

export default function AuthPage({ role = 'STUDENT', mode = 'login' }) {
  const isAdmin = role === 'ADMIN';
  const isRegister = mode === 'register' && !isAdmin;
  const { login, register } = useAuth();
  const toast = useToast();
  const nav = useNavigate();
  const [form, setForm] = useState({ name: '', email: '', password: '', confirm: '' });
  const [touched, setTouched] = useState({});
  const [submitted, setSubmitted] = useState(false);
  const [showPw, setShowPw] = useState(false);
  const [busy, setBusy] = useState(false);
  const [banner, setBanner] = useState('');
  const [serverEmailErr, setServerEmailErr] = useState('');

  const errors = {
    name: isRegister ? validateName(form.name) : '',
    email: validateEmail(form.email),
    password: validatePassword(form.password, isRegister),
    confirm: isRegister ? (!form.confirm ? 'Re-enter your password.' : form.confirm !== form.password ? 'Passwords do not match.' : '') : '',
  };
  const shown = (k) => ((touched[k] || submitted) && errors[k]) || (k === 'email' ? serverEmailErr : '');
  const bind = (k) => ({
    value: form[k],
    onChange: (e) => { setForm({ ...form, [k]: e.target.value }); setBanner(''); if (k === 'email') setServerEmailErr(''); },
    onBlur: () => setTouched((t) => ({ ...t, [k]: true })),
    'aria-invalid': Boolean(shown(k)),
  });

  const submit = async (e) => {
    e.preventDefault();
    if (busy) return;
    setSubmitted(true); setBanner('');
    if (Object.values(errors).some(Boolean)) return;
    setBusy(true);
    try {
      if (isRegister) {
        await register(form.name.trim(), form.email.trim(), form.password);
        toast.success('Account created. Signing you in…');
      }
      const u = await login(form.email.trim(), form.password, role);
      nav(u.role === 'ADMIN' ? '/admin' : '/', { replace: true });
    } catch (err) {
      if (err.code === 'EMAIL_EXISTS') setServerEmailErr('This email is already registered. Sign in instead.');
      else if (err.code === 'INVALID_CREDENTIALS' || err.status === 401) setBanner('Incorrect email or password. Check both and try again.');
      else setBanner(err.message);
    } finally { setBusy(false); }
  };

  const demo = isAdmin ? ['admin@queuebite.demo', 'admin123', 'Admin'] : ['student@queuebite.demo', 'student123', 'Student'];

  return (
    <div className={`auth-wrap ${isAdmin ? 'auth-admin' : ''}`}>
      <MockBanner />
      <div className="auth-grid">
        <section className="auth-hero">
          {isAdmin ? (
            <>
              <h1>Run the canteen<br />queue.</h1>
              <p>Approve cash payments, move orders from preparing to ready, and keep stock up to date.</p>
              <ul className="hero-steps"><li>Verify payments</li><li>Update orders</li><li>Manage menu</li></ul>
            </>
          ) : (
            <>
              <h1>Order now.<br />Walk in when it's ready.</h1>
              <p>Pre-order from the canteen, watch your place in the queue, and get a nudge about 2 minutes 30 seconds before your food is up.</p>
              <ul className="hero-steps"><li>Choose your food</li><li>Get a token</li><li>Collect with your token</li></ul>
            </>
          )}
        </section>

        <form className="auth-card" onSubmit={submit} noValidate>
          <div className="role-tabs" role="tablist" aria-label="Sign in as">
            <NavLink to="/login" end className={!isAdmin ? 'active' : ''}>Student</NavLink>
            <NavLink to="/admin/login" className={isAdmin ? 'active' : ''}>Canteen admin</NavLink>
          </div>
          <h2>{isAdmin ? 'Admin sign in' : isRegister ? 'Create your student account' : 'Student sign in'}</h2>

          {isRegister && (
            <Field label="Full name" error={shown('name')}>
              <input {...bind('name')} autoComplete="name" placeholder="Your name" />
            </Field>
          )}
          <Field label="Email" error={shown('email')}>
            <input {...bind('email')} type="text" inputMode="email" autoComplete="email" placeholder="name@college.edu" />
          </Field>
          <Field label="Password" error={shown('password')}>
            <span className="pw-wrap">
              <input {...bind('password')} type={showPw ? 'text' : 'password'} autoComplete={isRegister ? 'new-password' : 'current-password'} placeholder={isRegister ? 'At least 8 characters' : 'Your password'} />
              <button type="button" className="pw-toggle" onClick={() => setShowPw((s) => !s)}>{showPw ? 'Hide' : 'Show'}</button>
            </span>
          </Field>
          {isRegister && (
            <Field label="Confirm password" error={shown('confirm')}>
              <input {...bind('confirm')} type={showPw ? 'text' : 'password'} autoComplete="new-password" />
            </Field>
          )}

          {banner && <div className="error-box" role="alert">{banner}</div>}
          <button className="btn btn-primary btn-block btn-lg" disabled={busy}>
            {busy ? 'Please wait…' : isAdmin ? 'Sign in as admin' : isRegister ? 'Create account' : 'Sign in'}
          </button>

          {!isAdmin && (
            <p className="muted center">
              {isRegister ? <>Already registered? <Link to="/login">Sign in</Link></> : <>New here? <Link to="/register">Create a student account</Link></>}
            </p>
          )}
          {isAdmin && <p className="muted center small">Admin accounts are created by the canteen, not through sign up.</p>}

          {USE_MOCK && !isRegister && (
            <div className="demo-box">
              <span>Mock demo account</span>
              <button type="button" className="btn btn-ghost btn-sm"
                onClick={() => { setForm({ ...form, email: demo[0], password: demo[1] }); setBanner(''); }}>
                Fill {demo[2]} login
              </button>
            </div>
          )}
        </form>
      </div>
    </div>
  );
}
