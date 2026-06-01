export function $(id) {
  return document.getElementById(id);
}

export function escapeHtml(text) {
  const div = document.createElement('div');
  div.textContent = text ?? '';
  return div.innerHTML;
}

export function toast(message, type = 'info') {
  const el = $('toast');
  if (!el) return;
  const txt = $('toast-text');
  if (txt) txt.textContent = message;
  el.className = `fixed bottom-8 right-8 bg-tertiary text-white px-6 py-3 rounded-xl shadow-2xl transition-all duration-300 flex items-center gap-3 z-[60] toast toast--${type} toast--visible`;
  clearTimeout(toast._timer);
  toast._timer = setTimeout(() => {
    el.classList.remove('toast--visible');
  }, 3500);
}

export function confirmDialog(title, message) {
  return new Promise((resolve) => {
    const overlay = $('confirm-overlay');
    $('confirm-title').textContent = title;
    $('confirm-message').textContent = message;
    overlay.classList.remove('hidden');
    overlay.classList.add('flex');

    const cleanup = (result) => {
      overlay.classList.add('hidden');
      overlay.classList.remove('flex');
      $('confirm-ok').onclick = null;
      $('confirm-cancel').onclick = null;
      resolve(result);
    };

    $('confirm-ok').onclick = () => cleanup(true);
    $('confirm-cancel').onclick = () => cleanup(false);
  });
}

export function formatDate(value) {
  if (!value) return '';
  let date;
  if (value.toDate) date = value.toDate();
  else if (typeof value === 'string') date = new Date(value);
  else return '';
  if (Number.isNaN(date.getTime())) return '';
  const pad = (n) => String(n).padStart(2, '0');
  return `${date.getDate()}/${date.getMonth() + 1}/${date.getFullYear()} ${pad(date.getHours())}:${pad(date.getMinutes())}`;
}

export function asInt(value) {
  if (typeof value === 'number') return Math.round(value);
  if (typeof value === 'string') return parseInt(value, 10) || 0;
  return 0;
}
