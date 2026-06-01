import { watchAuth, loginWithEmail, logout } from './supabase.js';
import { $, toast } from './utils.js';
import { loadQuizzes, initQuizzesPage, showDashboardView, handleBack } from './quizzes.js';
import { loadUsers, initUsersPage } from './users.js';
import { loadAnalytics, initAnalyticsPage } from './analytics.js';

let activePage = 'dashboard';

function showLogin(errorMessage = '') {
  $('login-screen').hidden = false;
  $('app-shell').classList.add('hidden');
  const err = $('login-error');
  if (errorMessage) {
    err.textContent = errorMessage;
    err.hidden = false;
  } else {
    err.hidden = true;
  }
}

function showApp(user) {
  console.log('Showing app for user:', user?.email);
  $('login-screen').hidden = true;
  $('app-shell').classList.remove('hidden');
  $('admin-email').textContent = user.email ?? 'Admin';
  navigateTo(activePage);
}

function navigateTo(page) {
  activePage = page;

  document.querySelectorAll('.nav-item').forEach((el) => {
    const isActive = el.dataset.page === page;
    el.classList.toggle('border-l-4', isActive);
    el.classList.toggle('border-primary', isActive);
    el.classList.toggle('bg-white/10', isActive);
    el.classList.toggle('text-on-tertiary', isActive);
    el.classList.toggle('font-bold', isActive);
  });

  ['view-packages', 'view-quiz-list', 'view-editor', 'page-users', 'page-analytics']
    .forEach(id => $(id)?.classList.add('hidden'));

  if (page === 'dashboard' || page === 'quizzes') {
    $('page-title').textContent = 'Quiz Dashboard';
    loadQuizzes().catch((e) => toast(e.message, 'error'));
    return;
  }
  if (page === 'users') {
    $('page-users')?.classList.remove('hidden');
    $('page-title').textContent = 'Kelola Siswa';
    loadUsers().catch((e) => toast(e.message, 'error'));
    return;
  }
  if (page === 'analytics') {
    $('page-analytics')?.classList.remove('hidden');
    $('page-title').textContent = 'Analytics';
    loadAnalytics().catch((e) => toast(e.message, 'error'));
  }
}

function initNavigation() {
  document.querySelectorAll('.nav-item').forEach((btn) => {
    btn.addEventListener('click', () => navigateTo(btn.dataset.page));
  });

  $('btn-logout')?.addEventListener('click', async () => {
    await logout();
    toast('Anda telah keluar', 'info');
  });

  $('topbar-back')?.addEventListener('click', () => handleBack());
  $('topbar-exit')?.addEventListener('click', () => showDashboardView());
}

function initLogin() {
  const form = $('login-form');
  if (!form) {
    console.error('Login form not found!');
    return;
  }
  
  form.addEventListener('submit', async (e) => {
    e.preventDefault();
    const email = $('login-email').value;
    const password = $('login-password').value;
    const btn = $('login-submit');
    btn.disabled = true;
    btn.textContent = 'Loading...';
    $('login-error').hidden = true;

    try {
      console.log('Attempting login for:', email);
      await loginWithEmail(email, password);
      console.log('Login successful!');
    } catch (err) {
      console.error('Login error:', err);
      $('login-error').textContent = err.message ?? 'Login gagal';
      $('login-error').hidden = false;
      btn.disabled = false;
      btn.textContent = 'Masuk';
    }
  });
}

// Start the app
watchAuth(
  (user) => showApp(user),
  (message) => showLogin(message ?? ''),
);

// Check for auto-login from URL
import('./supabase.js').then(async (m) => {
  const result = await m.trySignInFromUrl();
  if (result.ok) return;
  if (result.autoVerified && result.email) {
    const emailInput = $('login-email');
    if (emailInput) emailInput.value = result.email;
    const errEl = $('login-error');
    if (errEl) {
      errEl.textContent = 'Identitas terverifikasi! Masukkan password untuk melanjutkan.';
      errEl.style.color = 'green';
      errEl.hidden = false;
    }
    return;
  }
  if (result.error) showLogin(result.error);
});

initLogin();
initNavigation();
initQuizzesPage();
initUsersPage();
initAnalyticsPage();