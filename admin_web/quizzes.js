import { supabase } from './supabase.js';
import { ASSET_OPTIONS, defaultLevelsMap } from './builtin-catalog.js';
import { $, escapeHtml, toast, confirmDialog } from './utils.js';

let allPackages = [];
let currentPackage = null;
let currentQuizList = [];
let editingQuizId = null;
let editingLevels = defaultLevelsMap();

const LEVEL_KEYS = ['1', '2', '3'];
const QUESTIONS_COUNT = 5;
const LEVEL_LABELS = { '1': 'Materi Utama', '2': 'Pendalaman', '3': 'Tantangan' };
const LEVEL_ICONS = { '1': 'school', '2': 'military_tech', '3': 'workspace_premium' };

const ASSET_TO_URL = {
  'assets/hamidrusdi.png': 'https://lh3.googleusercontent.com/aida-public/AB6AXuC9VbRg7bWMYBFZ9H9Fqt6OnGTH57npEXvqUFuXl4jE2PnwGZxSqG1ShpNSNBVL8fSdPVZAkiYbqZnKzhY2qTBFfTA37npxCRVeLZyUt_tXl5MOE_e1GBV_pldti8QAhPt3h4q7qaYWABWAX-7B9-1zE6XA9FFhb5Xgakk-WEm7cKf8_-hXMg5dFVbiJ-38gGWWGeaR6m2rbKWxwYFvsxLWGY1NoGQtyWC7gyrQZIxqwUyXsSWTZMLFLT1VfAtUSFDh3DuoxGxba8Rc',
  'assets/khmasjur.png': 'https://lh3.googleusercontent.com/aida-public/AB6AXuAgUT8CuAK8kiR-u_KxExKL5AkgKlSNnMPHoHpUCFXsAcIe5a_hWf5t64J7s7tybjR5odOEYtkC8tlXv27oFo8OXJpI67OXMWCvLTlmupVWNUB8Ew4Qdic3U154LgrIm5ZWO8cYOP1gSTSi1AGw4OjsTKgOiMZl08g9c3K7VjkWj9cKjDl4loPf4TY6_4OBgfGqqzKD5I8oCmUozc8M6u8xgExV2eYELo5cuGCIZ0UuG7mNw1_mo2-hELkndQ6Lt_YY09f88EqBwI_z',
  'assets/abdulmananwijaya.png': 'https://lh3.googleusercontent.com/aida-public/AB6AXuCervpAH0jBYtexTufyByCBeLL0TnZfZmgXa64YavfBuLa7zwOPOmnxdhgymm6a0MHDkylmzwN8Gjv5SXdUsq9_M8LHykXYWnNE0yf0dYOloEvi7jpwhIbLxkRngJYk8RhrTlr1T-QalneotP9_IACweUI0Uo81vv5HMFeC_eaANxtQZWAeYx_K-iuaJX1KJQY77F89XKRuhDDhaDL55wFJIrETTMSqYtWpRB4VxCa_HlRMCls7ktprfkB4ubf02HOYol-jKmUr6fyz',
  'assets/abdulgani.png': 'https://lh3.googleusercontent.com/aida-public/AB6AXuBnZNTRxlp5YVGroojDTPyjle45xKtlyrozM6MywTdLmYP5ScwEPSohqT2YM86h6QGJf3s6ppid63fP5_FgtXZFmWvNWBVwqOS3OrohqKdudY1QxnbbOXRywsat9tHkA6Q3idWjHo-fnae0bzcuBKSxT4N6GIBsV9T8kUhe0YuOI0SGkQX7Rq4cfUZZWNEJX6pG1BD50xc5ay78tjHC1UL1lcCqy9DZikWf5U533g_wAvSWb20TA-JCUvuhtiWFCEiCVZbYAVCqKLnv',
};

function resolveImageUrl(imageAsset) {
  if (!imageAsset) return '';
  if (imageAsset.startsWith('http')) return imageAsset;
  return ASSET_TO_URL[imageAsset] || '';
}

function parsePackageDoc(pkg) {
  return {
    id: pkg.id,
    title: pkg.title ?? '',
    description: pkg.description ?? '',
    imageAsset: pkg.image_asset ?? pkg.image_url ?? '',
    category: pkg.category ?? 'pahlawan',
    isActive: pkg.is_active !== false,
    sortOrder: Number(pkg.sort_order ?? 0),
    showOnHomepage: pkg.show_on_homepage !== false,
  };
}

function parseQuizDoc(quiz) {
  return {
    id: quiz.id,
    packageId: quiz.package_id ?? '',
    title: quiz.title ?? '',
    description: quiz.description ?? '',
    imageAsset: quiz.image_asset ?? quiz.image_url ?? '',
    isActive: quiz.is_active !== false,
    sortOrder: Number(quiz.sort_order ?? 0),
    levels: quiz.levels || defaultLevelsMap(),
  };
}

function emptyQuestion() {
  return { text: '', options: ['', '', '', ''], correctIndex: 0, explanation: null };
}

function normalizeQuestion(q) {
  const options = Array.isArray(q?.options) ? q.options : [];
  return {
    text: q?.text ?? '',
    options: [0, 1, 2, 3].map(i => String(options[i] ?? '')),
    correctIndex: Math.max(0, Math.min(3, parseInt(q?.correctIndex, 10) || 0)),
    explanation: q?.explanation ?? null,
  };
}

function normalizeLevel(key, lvl) {
  const isLocked = key !== '1';
  const questions = Array.from({ length: QUESTIONS_COUNT }, (_, i) =>
    normalizeQuestion(lvl?.questions?.[i] ?? emptyQuestion())
  );
  return {
    materi: lvl?.materi ?? '',
    questions,
    requiredScore: lvl?.requiredScore ?? 100,
    isLocked: lvl?.isLocked ?? isLocked,
  };
}

function normalizeEditingLevels() {
  for (const k of LEVEL_KEYS) {
    editingLevels[k] = normalizeLevel(k, editingLevels[k]);
  }
}

function countFilledQuestions(lvl) {
  return (lvl?.questions ?? []).filter(q => q?.text?.trim()).length;
}

function hideAllViews() {
  ['view-packages', 'view-quiz-list', 'view-editor', 'page-users', 'page-analytics']
    .forEach(id => $(id)?.classList.add('hidden'));
}

function setPageTitle(title, breadcrumb = '') {
  const titleEl = $('page-title');
  const bcEl = $('page-breadcrumb');
  if (titleEl) titleEl.textContent = title;
  if (bcEl) {
    bcEl.textContent = breadcrumb;
    bcEl.classList.toggle('hidden', !breadcrumb);
  }
}

export async function loadPackages() {
  hideAllViews();
  $('view-packages')?.classList.remove('hidden');
  setPageTitle('Quiz Dashboard');
  const grid = $('packages-grid');
  if (grid) grid.innerHTML = '<p>Memuat paket…</p>';

  try {
    const { data, error } = await supabase
      .from('packages')
      .select('*')
      .order('sort_order', { ascending: true });

    if (error) throw error;
    allPackages = (data || []).map(p => parsePackageDoc(p));

    const badge = $('pkg-total-badge');
    if (badge) badge.textContent = `${allPackages.length} PAKET`;

    if (!grid) return;
    if (allPackages.length === 0) {
      grid.innerHTML = '<p>Belum ada paket. Buat yang pertama!</p>';
      return;
    }
    grid.innerHTML = allPackages.map(pkg => renderPackageCard(pkg)).join('');
    attachPackageCardEvents(grid);
  } catch (e) {
    toast(`Gagal memuat paket: ${e.message}`, 'error');
  }
}

function renderPackageCard(pkg) {
  const imgUrl = resolveImageUrl(pkg.imageAsset);
  const statusLabel = pkg.isActive
    ? `<span class="tag-published"><span class="material-symbols-outlined" style="font-size:14px">check_circle</span>TERBIT</span>`
    : `<span class="tag-draft"><span class="material-symbols-outlined" style="font-size:14px">edit_note</span>DRAF</span>`;

  return `
  <div class="pkg-card" data-pkg="${escapeHtml(pkg.id)}">
    <div class="pkg-card__banner">
      ${imgUrl
      ? `<img src="${escapeHtml(imgUrl)}" alt="${escapeHtml(pkg.title)}"/>`
      : `<div style="width:100%;height:100%;display:grid;place-items:center;background:#edeeef"><span class="material-symbols-outlined" style="font-size:56px;opacity:.25;color:#570013">photo</span></div>`
    }
      <div class="pkg-card__banner__overlay"></div>
      <div class="pkg-card__banner__title">${escapeHtml(pkg.title)}</div>
    </div>
    <div class="pkg-card__body">
      <p class="pkg-card__desc">${escapeHtml(pkg.description || 'Tidak ada deskripsi.')}</p>
      <div class="pkg-card__footer">
        <div style="display:flex;gap:10px;align-items:center">
          <span style="font-size:.72rem;font-weight:700;color:var(--muted);text-transform:uppercase;letter-spacing:.04em;background:var(--surface-low);padding:3px 10px;border-radius:999px">${escapeHtml(pkg.category)}</span>
          ${statusLabel}
        </div>
        <div style="display:flex;gap:4px;align-items:center" onclick="event.stopPropagation()">
          <button class="icon-btn icon-btn--primary" title="Edit paket" data-pkg-edit="${escapeHtml(pkg.id)}">
            <span class="material-symbols-outlined" style="font-size:20px">edit</span>
          </button>
          <button class="icon-btn icon-btn--danger" title="Hapus paket" data-pkg-delete="${escapeHtml(pkg.id)}" data-pkg-title="${escapeHtml(pkg.title)}">
            <span class="material-symbols-outlined" style="font-size:20px">delete</span>
          </button>
          <button class="quiz-card__open-btn" data-pkg-open="${escapeHtml(pkg.id)}">
            Buka <span class="material-symbols-outlined" style="font-size:16px">chevron_right</span>
          </button>
        </div>
      </div>
    </div>
  </div>`;
}

function attachPackageCardEvents(grid) {
  grid.querySelectorAll('[data-pkg]').forEach(card => {
    card.addEventListener('click', (e) => {
      if (e.target.closest('[data-pkg-edit],[data-pkg-delete],[data-pkg-open]')) return;
      const id = card.dataset.pkg;
      openQuizList(id);
    });
  });
  grid.querySelectorAll('[data-pkg-open]').forEach(btn => {
    btn.addEventListener('click', () => openQuizList(btn.dataset.pkgOpen));
  });
  grid.querySelectorAll('[data-pkg-edit]').forEach(btn => {
    btn.addEventListener('click', () => openPackageModal(btn.dataset.pkgEdit));
  });
  grid.querySelectorAll('[data-pkg-delete]').forEach(btn => {
    btn.addEventListener('click', () => deletePackage(btn.dataset.pkgDelete, btn.dataset.pkgTitle));
  });
}

export async function openQuizList(packageId) {
  const pkg = allPackages.find(p => p.id === packageId);
  if (!pkg) { toast('Paket tidak ditemukan', 'error'); return; }
  currentPackage = pkg;

  hideAllViews();
  $('view-quiz-list')?.classList.remove('hidden');
  setPageTitle(pkg.title, 'Dashboard › ' + pkg.title);
  $('quiz-list-title').textContent = pkg.title;
  $('quiz-list-desc').textContent = pkg.description || '';

  const grid = $('quiz-list-grid');
  if (grid) grid.innerHTML = '<p>Memuat quiz…</p>';

  try {
    // quizzes.js or packages.html
    const { data, error } = await supabase
      .from('quizzes')
      .select('*')
      .eq('package_id', packageId)
      .order('sort_order', { ascending: true });

    if (error) throw error;
    currentQuizList = (data || []).map(q => parseQuizDoc(q));

    const countEl = $('quiz-list-count');
    if (countEl) countEl.textContent = `${currentQuizList.length} QUIZ`;

    if (!grid) return;
    if (currentQuizList.length === 0) {
      grid.innerHTML = '<p>Belum ada quiz di paket ini.</p>';
      return;
    }
    grid.innerHTML = currentQuizList.map(qz => renderQuizCard(qz)).join('');
    attachQuizCardEvents(grid);
  } catch (e) {
    toast(`Gagal memuat quiz: ${e.message}`, 'error');
  }
}

function renderQuizCard(qz) {
  const imgUrl = resolveImageUrl(qz.imageAsset);
  const status = qz.isActive
    ? `<span class="tag-published"><span class="material-symbols-outlined" style="font-size:14px">check_circle</span>TERBIT</span>`
    : `<span class="tag-draft"><span class="material-symbols-outlined" style="font-size:14px">edit_note</span>DRAF</span>`;

  const l1 = countFilledQuestions(qz.levels['1']);
  const l2 = countFilledQuestions(qz.levels['2']);
  const l3 = countFilledQuestions(qz.levels['3']);

  return `
  <div class="quiz-card">
    <div class="quiz-card__inner">
      <div class="quiz-card__thumb">
        ${imgUrl
      ? `<img src="${escapeHtml(imgUrl)}" alt="${escapeHtml(qz.title)}"/>`
      : `<span class="material-symbols-outlined placeholder-icon">person</span>`
    }
      </div>
      <div class="quiz-card__body">
        <div class="quiz-card__toprow">
          <h4 class="quiz-card__title">${escapeHtml(qz.title)}</h4>
          <span class="material-symbols-outlined" style="font-size:18px;color:var(--muted);cursor:move;flex-shrink:0">drag_indicator</span>
        </div>
        <p class="quiz-card__desc">${escapeHtml(qz.description || 'Tidak ada deskripsi.')}</p>
        <div class="quiz-card__footer">
          <div class="quiz-card__tags">
            <span class="tag-levels"><span class="material-symbols-outlined" style="font-size:14px">layers</span>3 LEVEL</span>
            ${status}
          </div>
          <div class="quiz-card__actions">
            <button class="icon-btn icon-btn--primary" title="Edit" data-quiz-edit="${escapeHtml(qz.id)}">
              <span class="material-symbols-outlined" style="font-size:20px">edit</span>
            </button>
            <button class="icon-btn icon-btn--danger" title="Hapus" data-quiz-delete="${escapeHtml(qz.id)}" data-quiz-title="${escapeHtml(qz.title)}">
              <span class="material-symbols-outlined" style="font-size:20px">delete</span>
            </button>
            <button class="quiz-card__open-btn" data-quiz-open="${escapeHtml(qz.id)}">
              Buka <span class="material-symbols-outlined" style="font-size:16px">chevron_right</span>
            </button>
          </div>
        </div>
        <div style="display:flex;gap:6px;margin-top:8px;flex-wrap:wrap">
          <span style="padding:2px 10px;border-radius:999px;background:var(--surface-low);font-size:.7rem;color:var(--muted);font-weight:600">L1: ${l1}/5</span>
          <span style="padding:2px 10px;border-radius:999px;background:var(--surface-low);font-size:.7rem;color:var(--muted);font-weight:600">L2: ${l2}/5</span>
          <span style="padding:2px 10px;border-radius:999px;background:var(--surface-low);font-size:.7rem;color:var(--muted);font-weight:600">L3: ${l3}/5</span>
        </div>
      </div>
    </div>
  </div>`;
}

function attachQuizCardEvents(grid) {
  grid.querySelectorAll('[data-quiz-open]').forEach(btn =>
    btn.addEventListener('click', () => openQuizEditor(btn.dataset.quizOpen))
  );
  grid.querySelectorAll('[data-quiz-edit]').forEach(btn =>
    btn.addEventListener('click', () => openQuizEditor(btn.dataset.quizEdit))
  );
  grid.querySelectorAll('[data-quiz-delete]').forEach(btn =>
    btn.addEventListener('click', () => deleteQuiz(btn.dataset.quizDelete, btn.dataset.quizTitle))
  );
}

export async function openQuizEditor(quizId = null) {
  editingQuizId = quizId;

  hideAllViews();
  $('view-editor')?.classList.remove('hidden');

  const pkgTitle = currentPackage?.title ?? 'Quiz';
  setPageTitle('Edit Quiz', pkgTitle + ' › Edit Quiz');

  const container = $('editor-container');
  if (!container) return;

  if (!quizId) {
    editingLevels = defaultLevelsMap();
    normalizeEditingLevels();
    renderEditorForm(container, { id: '', title: '', description: '', imageAsset: '' });
    return;
  }

  try {
    const { data, error } = await supabase
      .from('quizzes')
      .select('*')
      .eq('id', quizId)
      .single();

    console.log('Quiz data:', data);   // ← TAMBAH INI
    console.log('Quiz error:', error); // ← TAMBAH INI

    if (error) throw error;

    let qz = data
      ? parseQuizDoc(data)
      : { id: quizId, title: '', description: '', imageAsset: '', levels: defaultLevelsMap() };
    editingLevels = JSON.parse(JSON.stringify(qz.levels || defaultLevelsMap()));
    normalizeEditingLevels();
    renderEditorForm(container, qz);
  } catch (e) {
    toast(e.message, 'error');
  }
}

// ─── EDITOR RENDERING ────────────────────────────────────────────────────────

function renderEditorForm(container, qz) {
  const assetOpts = ASSET_OPTIONS.map(a =>
    `<option value="${escapeHtml(a)}"${a === qz.imageAsset ? ' selected' : ''}>${escapeHtml(a)}</option>`
  ).join('');

  container.innerHTML = `
  <section style="background:var(--surface);border:1px solid var(--border);border-radius:14px;padding:24px;position:relative">

    <!-- Quiz meta fields -->
    <div style="display:flex;align-items:flex-start;justify-content:space-between;margin-bottom:28px;gap:16px;flex-wrap:wrap">
      <div style="flex:1;min-width:240px;display:flex;flex-direction:column;gap:14px">
        <div class="field" style="margin:0">
          <label>Nama Quiz</label>
          <input id="editor-quiz-title" placeholder="Nama tokoh / objek" type="text"
            value="${escapeHtml(qz.title)}" style="font-weight:700;color:var(--primary)"/>
        </div>
        <div class="field" style="margin:0">
          <label>Deskripsi</label>
          <input id="editor-quiz-desc" placeholder="Deskripsi singkat" type="text"
            value="${escapeHtml(qz.description || '')}"/>
        </div>
        <div class="field" style="margin:0">
          <label>Gambar (asset)</label>
          <select id="editor-quiz-asset">
            <option value="">— Pilih gambar —</option>
            ${assetOpts}
          </select>
        </div>
      </div>
      <span style="padding:5px 14px;background:var(--secondary-container);color:var(--on-secondary-container);
                   font-size:.72rem;font-weight:800;border-radius:999px;white-space:nowrap;flex-shrink:0;margin-top:4px">
        Level 1–3 · 5 Soal / Level
      </span>
    </div>

    <!-- Tree: levels -->
    <div id="editor-levels-tree"
         style="position:relative;padding-left:20px;border-left:2px solid var(--border);
                display:flex;flex-direction:column;gap:0">
      ${LEVEL_KEYS.map(k => renderLevelBlock(k)).join('')}
    </div>

  </section>`;

  // Populate all inputs from editingLevels
  populateAllInputs();

  // Collapse / expand per level
  LEVEL_KEYS.forEach(k => {
    const toggleBtn = $(`level-toggle-${k}`);
    const body = $(`level-body-${k}`);
    if (!toggleBtn || !body) return;
    toggleBtn.addEventListener('click', () => {
      const isOpen = !body.classList.contains('hidden');
      body.classList.toggle('hidden', isOpen);
      toggleBtn.querySelector('.toggle-icon').textContent = isOpen ? 'expand_more' : 'expand_less';
    });
  });

  // Save button
  const saveBtn = $('btn-editor-save');
  if (saveBtn) saveBtn.onclick = () => saveQuizToSupabase();
}

function renderLevelBlock(k) {
  const isFirst = k === '1';
  const levelData = editingLevels[k];
  return `
  <div style="position:relative;padding-top:0;margin-bottom:0">
    <!-- connector dot -->
    <div style="position:absolute;left:-26px;top:18px;width:10px;height:10px;
                border-radius:50%;background:var(--primary);border:2px solid var(--surface)"></div>

    <!-- Level header toggle -->
    <button id="level-toggle-${k}"
      style="width:100%;display:flex;align-items:center;gap:10px;padding:14px 0 10px;
             background:none;border:none;cursor:pointer;text-align:left">
      <span class="material-symbols-outlined" style="color:var(--secondary);font-size:20px">${LEVEL_ICONS[k]}</span>
      <span style="font-size:.78rem;font-weight:800;color:var(--secondary);
                   text-transform:uppercase;letter-spacing:.08em;flex:1">
        Level ${k} — ${LEVEL_LABELS[k]}
      </span>
      <span class="material-symbols-outlined toggle-icon"
            style="color:var(--muted);font-size:20px">${isFirst ? 'expand_less' : 'expand_more'}</span>
    </button>

    <!-- Level body -->
    <div id="level-body-${k}" class="${isFirst ? '' : 'hidden'}"
         style="margin-left:32px;padding-left:16px;border-left:2px dashed var(--border);
                margin-bottom:24px;display:flex;flex-direction:column;gap:16px">

      <!-- Materi field -->
      <div class="field" style="margin:0">
        <label>Materi Level ${k}</label>
        <textarea id="level-materi-${k}" rows="3"
          placeholder="Tulis materi pembelajaran untuk level ini…"
          style="width:100%;resize:vertical"></textarea>
      </div>

      <!-- Questions tree -->
      <div style="position:relative;padding-left:16px;border-left:2px solid rgba(87,0,19,.12);
                  display:flex;flex-direction:column;gap:12px" id="questions-tree-${k}">
        ${Array.from({ length: QUESTIONS_COUNT }, (_, i) => renderQuestionBlock(k, i)).join('')}
      </div>

    </div>
  </div>`;
}

function renderQuestionBlock(k, qi) {
  const q = editingLevels[k]?.questions?.[qi] ?? emptyQuestion();
  const opts = q.options.length === 4 ? q.options : ['', '', '', ''];
  const correct = q.correctIndex ?? 0;
  const optLetters = ['A', 'B', 'C', 'D'];

  return `
  <div id="q-block-${k}-${qi}"
       style="position:relative;background:var(--surface-low);border-radius:10px;
              padding:14px 16px;border:1px solid var(--border)">
    <!-- connector -->
    <div style="position:absolute;left:-18px;top:20px;width:16px;height:2px;
                background:rgba(87,0,19,.2)"></div>

    <!-- Question header -->
    <div style="display:flex;align-items:center;gap:8px;margin-bottom:10px">
      <span style="font-size:.68rem;font-weight:800;color:var(--primary);
                   background:rgba(87,0,19,.08);padding:2px 8px;border-radius:999px;
                   text-transform:uppercase;letter-spacing:.05em;flex-shrink:0">
        Soal ${qi + 1}
      </span>
      <input id="q-text-${k}-${qi}" type="text"
        placeholder="Tulis pertanyaan di sini…"
        style="flex:1;background:transparent;border:none;border-bottom:1px solid var(--border);
               font-size:.88rem;outline:none;color:var(--text);font-family:inherit;
               padding:2px 4px;min-width:0;font-weight:600"
        value="${escapeHtml(q.text)}">
    </div>

    <!-- Options A–D -->
    <div style="display:flex;flex-direction:column;gap:6px;margin-left:8px">
      ${opts.map((opt, oi) => `
      <div style="display:flex;align-items:center;gap:8px" id="opt-row-${k}-${qi}-${oi}">
        <span style="font-size:.75rem;font-weight:800;width:18px;flex-shrink:0;
                     color:${oi === correct ? 'var(--primary)' : 'var(--muted)'}">
          ${optLetters[oi]}.
        </span>
        <input id="q-opt-${k}-${qi}-${oi}" type="text"
          placeholder="Opsi ${optLetters[oi]}"
          style="flex:1;background:#fff;border:1px solid ${oi === correct ? 'var(--primary)' : 'var(--border)'};
                 border-radius:8px;padding:7px 10px;font-size:.82rem;outline:none;
                 font-family:inherit;transition:border-color .15s"
          value="${escapeHtml(opt)}">
        <button type="button"
          id="opt-btn-${k}-${qi}-${oi}"
          onclick="window._editorToggleCorrect('${k}',${qi},${oi})"
          title="${oi === correct ? 'Jawaban benar' : 'Jadikan jawaban benar'}"
          style="flex-shrink:0;width:28px;height:28px;border-radius:50%;border:none;
                 cursor:pointer;display:flex;align-items:center;justify-content:center;
                 transition:all .15s;
                 background:${oi === correct ? 'var(--primary)' : '#e2e8f0'};
                 color:${oi === correct ? '#fff' : '#94a3b8'}">
          <span class="material-symbols-outlined" style="font-size:16px">
            ${oi === correct ? 'check' : 'radio_button_unchecked'}
          </span>
        </button>
      </div>`).join('')}
    </div>

    <!-- Hidden correct index -->
    <input type="hidden" id="q-correct-${k}-${qi}" value="${correct}">
  </div>`;
}

// ─── POPULATE / READ ─────────────────────────────────────────────────────────

function populateAllInputs() {
  for (const k of LEVEL_KEYS) {
    const lvl = editingLevels[k];
    const materiaEl = $(`level-materi-${k}`);
    if (materiaEl) materiaEl.value = lvl?.materi ?? '';

    for (let i = 0; i < QUESTIONS_COUNT; i++) {
      const q = lvl?.questions?.[i] ?? emptyQuestion();
      const textEl = $(`q-text-${k}-${i}`);
      if (textEl) textEl.value = q.text;
      for (let o = 0; o < 4; o++) {
        const optEl = $(`q-opt-${k}-${i}-${o}`);
        if (optEl) optEl.value = q.options[o] ?? '';
      }
      const correctEl = $(`q-correct-${k}-${i}`);
      if (correctEl) correctEl.value = q.correctIndex ?? 0;
    }
  }
}

// Global toggle handler (needs to be window-accessible from inline onclick)
window._editorToggleCorrect = function (k, qi, newCorrect) {
  const hiddenEl = $(`q-correct-${k}-${qi}`);
  if (hiddenEl) hiddenEl.value = newCorrect;

  for (let o = 0; o < 4; o++) {
    const isCorrect = o === newCorrect;
    const btn = $(`opt-btn-${k}-${qi}-${o}`);
    const optInput = $(`q-opt-${k}-${qi}-${o}`);
    const letterSpan = document.querySelector(`#opt-row-${k}-${qi}-${o} span:first-child`);

    if (btn) {
      btn.style.background = isCorrect ? 'var(--primary)' : '#e2e8f0';
      btn.style.color = isCorrect ? '#fff' : '#94a3b8';
      btn.querySelector('span').textContent = isCorrect ? 'check' : 'radio_button_unchecked';
      btn.title = isCorrect ? 'Jawaban benar' : 'Jadikan jawaban benar';
    }
    if (optInput) {
      optInput.style.borderColor = isCorrect ? 'var(--primary)' : 'var(--border)';
    }
    if (letterSpan) {
      letterSpan.style.color = isCorrect ? 'var(--primary)' : 'var(--muted)';
    }
  }
};

function collectEditorData() {
  const levels = {};
  for (const k of LEVEL_KEYS) {
    const materi = ($(`level-materi-${k}`)?.value ?? '').trim();
    const questions = [];

    for (let i = 0; i < QUESTIONS_COUNT; i++) {
      const text = ($(`q-text-${k}-${i}`)?.value ?? '').trim();
      const options = [0, 1, 2, 3].map(o => ($(`q-opt-${k}-${i}-${o}`)?.value ?? '').trim());
      const correctIndex = parseInt($(`q-correct-${k}-${i}`)?.value ?? '0', 10) || 0;
      const existing = editingLevels[k]?.questions?.[i] ?? emptyQuestion();
      questions.push({ text, options, correctIndex, explanation: existing.explanation ?? null });
    }

    const existing = editingLevels[k] ?? normalizeLevel(k, {});
    levels[k] = {
      materi,
      questions,
      requiredScore: existing.requiredScore ?? 100,
      isLocked: existing.isLocked ?? (k !== '1'),
    };
  }
  return levels;
}

// ─── SAVE ────────────────────────────────────────────────────────────────────

async function saveQuizToSupabase() {
  const title = ($('editor-quiz-title')?.value ?? '').trim();
  const description = ($('editor-quiz-desc')?.value ?? '').trim();
  const imageAsset = ($('editor-quiz-asset')?.value ?? '').trim();

  if (!title) { toast('Judul quiz wajib diisi', 'error'); return; }
  if (!currentPackage) { toast('Tidak ada paket aktif', 'error'); return; }

  const levels = collectEditorData();

  const data = {
    package_id: currentPackage.id,
    title,
    description,
    image_asset: imageAsset,
    category: currentPackage.category ?? 'pahlawan',
    is_active: true,
    sort_order: 0,
    levels,
    updated_at: new Date().toISOString(),
  };

  try {
    if (editingQuizId) {
      const { error } = await supabase.from('quizzes').update(data).eq('id', editingQuizId);
      if (error) throw error;
    } else {
      const { error } = await supabase.from('quizzes').insert({ ...data, created_at: new Date().toISOString() });
      if (error) throw error;
    }
    toast('Quiz berhasil disimpan', 'success');
    if (currentPackage) await openQuizList(currentPackage.id);
  } catch (e) {
    toast(`Gagal menyimpan: ${e.message}`, 'error');
  }
}

// ─── DELETE ──────────────────────────────────────────────────────────────────

async function deleteQuiz(id, title) {
  const ok = await confirmDialog('Hapus Quiz', `Yakin ingin menghapus "${title}"?`);
  if (!ok) return;
  try {
    const { error } = await supabase.from('quizzes').delete().eq('id', id);
    if (error) throw error;
    toast('Quiz dihapus', 'success');
    if (currentPackage) await openQuizList(currentPackage.id);
  } catch (e) {
    toast(`Gagal menghapus: ${e.message}`, 'error');
  }
}

async function deletePackage(id, title) {
  const ok = await confirmDialog('Hapus Paket', `Yakin ingin menghapus paket "${title}"?`);
  if (!ok) return;
  try {
    const { error } = await supabase.from('packages').delete().eq('id', id);
    if (error) throw error;
    toast('Paket dihapus', 'success');
    await loadPackages();
  } catch (e) {
    toast(`Gagal menghapus: ${e.message}`, 'error');
  }
}

// ─── PACKAGE MODAL ───────────────────────────────────────────────────────────

let editingPackageId = null;

export function openPackageModal(packageId = null) {
  editingPackageId = packageId;
  const modal = $('pkg-modal-overlay');
  if (!modal) return;

  const pkg = packageId ? allPackages.find(p => p.id === packageId) : null;
  $('pkg-modal-title').textContent = pkg ? 'Edit Paket' : 'Buat Paket Baru';
  $('pkg-modal-name').value = pkg?.title ?? '';
  $('pkg-modal-desc').value = pkg?.description ?? '';
  $('pkg-modal-category').value = pkg?.category ?? 'pahlawan';
  $('pkg-modal-active').checked = pkg?.isActive !== false;

  const sel = $('pkg-modal-asset');
  if (sel) {
    sel.innerHTML = '<option value="">— Pilih gambar —</option>' +
      ASSET_OPTIONS.map(a =>
        `<option value="${escapeHtml(a)}"${a === pkg?.imageAsset ? ' selected' : ''}>${escapeHtml(a)}</option>`
      ).join('');
  }

  modal.classList.remove('hidden');
  modal.classList.add('flex');
}

function closePackageModal() {
  const modal = $('pkg-modal-overlay');
  if (modal) { modal.classList.add('hidden'); modal.classList.remove('flex'); }
}

async function savePackage() {
  const title = ($('pkg-modal-name')?.value ?? '').trim();
  const desc = ($('pkg-modal-desc')?.value ?? '').trim();
  const category = ($('pkg-modal-category')?.value ?? 'pahlawan');
  const asset = ($('pkg-modal-asset')?.value ?? '').trim();
  const isActive = $('pkg-modal-active')?.checked !== false;

  if (!title) { toast('Judul paket wajib diisi', 'error'); return; }

  const data = {
    title, description: desc, category, image_asset: asset, is_active: isActive,
    show_on_homepage: true,
    sort_order: editingPackageId
      ? (allPackages.find(p => p.id === editingPackageId)?.sortOrder ?? 0)
      : allPackages.length,
    updated_at: new Date().toISOString(),
  };

  try {
    if (editingPackageId) {
      const { error } = await supabase.from('packages').update(data).eq('id', editingPackageId);
      if (error) throw error;
    } else {
      const { error } = await supabase.from('packages').insert({ ...data, created_at: new Date().toISOString() });
      if (error) throw error;
    }
    closePackageModal();
    toast('Paket disimpan', 'success');
    await loadPackages();
  } catch (e) {
    toast(`Gagal menyimpan: ${e.message}`, 'error');
  }
}

// ─── NAVIGATION ──────────────────────────────────────────────────────────────

export function handleBack() {
  const editorVisible = !$('view-editor')?.classList.contains('hidden');
  const quizListVisible = !$('view-quiz-list')?.classList.contains('hidden');

  if (editorVisible && currentPackage) {
    openQuizList(currentPackage.id);
    return;
  }
  if (quizListVisible) {
    loadPackages();
    return;
  }
}

export function initQuizzesPage() {
  $('btn-add-quiz')?.addEventListener('click', () => openQuizEditor(null));
  $('btn-add-package')?.addEventListener('click', () => openPackageModal(null));
  $('pkg-modal-close')?.addEventListener('click', closePackageModal);
  $('pkg-modal-cancel')?.addEventListener('click', closePackageModal);
  $('pkg-modal-save')?.addEventListener('click', savePackage);
}

export async function loadQuizzes() {
  return loadPackages();
}

export function showDashboardView() {
  loadPackages();
}

export { openPackageModal };
