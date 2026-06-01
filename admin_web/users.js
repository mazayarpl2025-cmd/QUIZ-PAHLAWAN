import { supabase } from './supabase.js';
import { $, escapeHtml, toast, confirmDialog } from './utils.js';

let allUsers = [];
let filteredUsers = [];
let currentPage = 0;
const PAGE_SIZE = 15;

function filterUsers(query) {
  const q = query.trim().toLowerCase();
  filteredUsers = q
    ? allUsers.filter(
        (u) =>
          u.name.toLowerCase().includes(q) ||
          u.email.toLowerCase().includes(q),
      )
    : [...allUsers];
  currentPage = 0;
}

function paginatedUsers() {
  const start = currentPage * PAGE_SIZE;
  return filteredUsers.slice(start, start + PAGE_SIZE);
}

function totalPages() {
  return Math.max(1, Math.ceil(filteredUsers.length / PAGE_SIZE));
}

function renderPagination() {
  const info = $('users-page-info');
  const prev = $('users-prev');
  const next = $('users-next');
  if (!info) return;

  const pages = totalPages();
  info.textContent = `Halaman ${currentPage + 1} / ${pages} (${filteredUsers.length} pengguna)`;
  prev.disabled = currentPage <= 0;
  next.disabled = currentPage >= pages - 1;
}

function renderUsersTable() {
  const tbody = $('users-tbody');
  const empty = $('users-empty');
  if (!tbody) return;

  const rows = paginatedUsers();
  if (rows.length === 0) {
    tbody.innerHTML = '';
    if (empty) empty.hidden = false;
    renderPagination();
    return;
  }

  if (empty) empty.hidden = true;
  tbody.innerHTML = rows
    .map((user, i) => {
      const no = currentPage * PAGE_SIZE + i + 1;
      const roleClass = user.role === 'admin' ? 'badge badge--admin' : 'badge';
      return `
        <tr>
          <td>${no}</td>
          <td><strong>${escapeHtml(user.name)}</strong></td>
          <td>${escapeHtml(user.email)}</td>
          <td>${user.lastScore}</td>
          <td>${user.lastLogin}</td>
          <td><span class="${roleClass}">${user.role}</span></td>
          <td>
            <button type="button" class="btn btn--ghost btn--sm" data-reset="${escapeHtml(user.id)}" data-name="${escapeHtml(user.name)}">
              Reset progress
            </button>
          </td>
        </tr>
      `;
    })
    .join('');

  tbody.querySelectorAll('[data-reset]').forEach((btn) => {
    btn.addEventListener('click', async () => {
      const id = btn.dataset.reset;
      const name = btn.dataset.name;
      const ok = await confirmDialog(
        'Reset progress',
        `Yakin ingin mereset progress untuk ${name}?`,
      );
      if (!ok) return;
      try {
        const { error } = await supabase
          .from('users')
          .update({ lastScore: 0 })
          .eq('id', id);

        if (error) throw error;
        toast(`Progress ${name} telah direset`, 'success');
        await loadUsers();
      } catch (e) {
        toast(`Gagal reset: ${e.message}`, 'error');
      }
    });
  });

  renderPagination();
}

export async function loadUsers() {
  try {
    const { data, error } = await supabase
      .from('users')
      .select('id, name, email, lastScore, lastLogin, role, isAdmin')
      .order('name', { ascending: true });

    if (error) throw error;

    allUsers = (data ?? []).map((row) => ({
      id:        row.id,
      name:      row.name ?? row.email?.split('@')[0] ?? 'Unknown',
      email:     row.email ?? '',
      lastScore: row.lastScore ?? 0,
      lastLogin: row.lastLogin
        ? row.lastLogin.slice(0, 10)
        : '-',
      role: row.isAdmin === true ? 'admin' : (row.role ?? 'user'),
    }));

    filterUsers($('users-search')?.value ?? '');
    renderUsersTable();
  } catch (e) {
    toast(`Gagal memuat users: ${e.message}`, 'error');
    console.error('loadUsers error:', e);
  }
}

export function initUsersPage() {
  $('users-search')?.addEventListener('input', (e) => {
    filterUsers(e.target.value);
    renderUsersTable();
  });
  $('users-prev')?.addEventListener('click', () => {
    if (currentPage > 0) {
      currentPage -= 1;
      renderUsersTable();
    }
  });
  $('users-next')?.addEventListener('click', () => {
    if (currentPage < totalPages() - 1) {
      currentPage += 1;
      renderUsersTable();
    }
  });
  $('users-refresh')?.addEventListener('click', () =>
    loadUsers().catch((e) => toast(e.message, 'error')),
  );
}
