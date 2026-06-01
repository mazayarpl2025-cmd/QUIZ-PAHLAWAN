import { createClient } from 'https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2/+esm';
import { SUPABASE_CONFIG, ADMIN_EMAILS } from './config.js';

export const supabase = createClient(SUPABASE_CONFIG.url, SUPABASE_CONFIG.anonKey);

let currentAdminUser = null;
let authChangeCallback = null;

export function getCurrentUser() {
  return currentAdminUser;
}

export async function isAdminUser(user) {
  if (!user) return false;
  if (ADMIN_EMAILS.includes(user.email ?? '')) return true;

  try {
    const { data, error } = await supabase
      .from('users')
      .select('role, isAdmin')
      .eq('id', user.id)
      .maybeSingle();

    if (error || !data) return false;
    return data?.role === 'admin' || data?.isAdmin === true;
  } catch {
    return ADMIN_EMAILS.includes(user.email ?? '');
  }
}

export function watchAuth(onLogin, onLogout) {
  authChangeCallback = { onLogin, onLogout };

  // Check initial session
  supabase.auth.getSession().then(async ({ data: { session } }) => {
    const user = session?.user ?? null;
    await handleAuthChange(user, onLogin, onLogout);
  });

  // Listen for changes
  supabase.auth.onAuthStateChange(async (event, session) => {
    const user = session?.user ?? null;
    await handleAuthChange(user, onLogin, onLogout);
  });
}

async function handleAuthChange(user, onLogin, onLogout) {
  if (!user) {
    currentAdminUser = null;
    if (onLogout) onLogout();
    return;
  }

  const admin = await isAdminUser(user);
  if (!admin) {
    await supabase.auth.signOut();
    currentAdminUser = null;
    if (onLogout) onLogout('Akun ini bukan admin. Hubungi administrator.');
    return;
  }

  if (ADMIN_EMAILS.includes(user.email ?? '')) {
    try {
      await supabase
        .from('users')
        .upsert({
          id: user.id,
          isAdmin: true,
          role: 'admin',
          email: user.email,
          name: user.user_metadata?.name || 'Admin',
          updated_at: new Date().toISOString(),
        });
    } catch {
      // non-fatal
    }
  }

  currentAdminUser = user;
  if (onLogin) onLogin(user);
}

export async function loginWithEmail(email, password) {
  const { data, error } = await supabase.auth.signInWithPassword({
    email: email.trim(),
    password: password,
  });

  if (error) throw new Error(error.message);

  const admin = await isAdminUser(data.user);
  if (!admin) {
    await supabase.auth.signOut();
    throw new Error('Akun ini bukan admin.');
  }

  return data.user;
}

export async function logout() {
  await supabase.auth.signOut();
  currentAdminUser = null;
}

export async function trySignInFromUrl() {
  const params = new URLSearchParams(window.location.search);
  const email = params.get('email');

  if (!email) return { ok: false };

  // Clean URL
  const cleanUrl = `${window.location.origin}${window.location.pathname}`;
  window.history.replaceState({}, '', cleanUrl);

  // Check email is admin
  if (!ADMIN_EMAILS.includes(email)) {
    return { ok: false, error: 'Akun ini bukan admin.' };
  }

  // Already logged in?
  if (currentAdminUser?.email === email) {
    return { ok: true };
  }

  return { ok: false, autoVerified: true, email };
}

export async function resetAdminPassword(email) {
  if (!ADMIN_EMAILS.includes(email.trim())) {
    return { success: false, message: 'Email ini bukan akun admin.' };
  }

  const { error } = await supabase.auth.resetPasswordForEmail(email.trim(), {
    redirectTo: `${window.location.origin}${window.location.pathname}`,
  });

  if (error) {
    return { success: false, message: error.message };
  }

  return {
    success: true,
    message: 'Link reset password telah dikirim ke email Anda. Silakan cek inbox atau folder spam.',
  };
}