// admin/js/theme-customizer.js
// Admin Dashboard Theme Customizer

const THEME_STORAGE_KEY = 'admin_dashboard_theme';
let currentTheme = null;

// Predefined themes (mirip dengan theme_model.dart di Flutter)
const PREDEFINED_THEMES = {
  default_blue: {
    id: 'default_blue',
    name: 'Default Blue',
    colors: {
      primary: '#4f46e5',
      primaryHover: '#4338ca',
      secondary: '#818cf8',
      sidebar: '#111827',
      bg: '#f8fafc',
      surface: '#ffffff',
      text: '#0f172a',
      muted: '#64748b',
      border: '#e2e8f0',
      success: '#10b981',
      danger: '#ef4444',
      warning: '#f59e0b',
    },
  },
  deep_purple: {
    id: 'deep_purple',
    name: 'Deep Purple',
    colors: {
      primary: '#7c3aed',
      primaryHover: '#6d28d9',
      secondary: '#a78bfa',
      sidebar: '#1e1b4b',
      bg: '#f5f3ff',
      surface: '#ffffff',
      text: '#1e1b4b',
      muted: '#6b7280',
      border: '#ddd6fe',
      success: '#059669',
      danger: '#dc2626',
      warning: '#d97706',
    },
  },
  ocean_breeze: {
    id: 'ocean_breeze',
    name: 'Ocean Breeze',
    colors: {
      primary: '#0284c7',
      primaryHover: '#0369a1',
      secondary: '#38bdf8',
      sidebar: '#0c4a6e',
      bg: '#f0f9ff',
      surface: '#ffffff',
      text: '#0c4a6e',
      muted: '#475569',
      border: '#bae6fd',
      success: '#10b981',
      danger: '#ef4444',
      warning: '#f59e0b',
    },
  },
  forest_green: {
    id: 'forest_green',
    name: 'Forest Green',
    colors: {
      primary: '#059669',
      primaryHover: '#047857',
      secondary: '#34d399',
      sidebar: '#064e3b',
      bg: '#ecfdf5',
      surface: '#ffffff',
      text: '#064e3b',
      muted: '#4b5563',
      border: '#a7f3d0',
      success: '#10b981',
      danger: '#ef4444',
      warning: '#f59e0b',
    },
  },
  sunset_orange: {
    id: 'sunset_orange',
    name: 'Sunset Orange',
    colors: {
      primary: '#ea580c',
      primaryHover: '#c2410c',
      secondary: '#fb923c',
      sidebar: '#7c2d12',
      bg: '#fff7ed',
      surface: '#ffffff',
      text: '#7c2d12',
      muted: '#78716c',
      border: '#fed7aa',
      success: '#10b981',
      danger: '#ef4444',
      warning: '#f59e0b',
    },
  },
  rose_pink: {
    id: 'rose_pink',
    name: 'Rose Pink',
    colors: {
      primary: '#e11d48',
      primaryHover: '#be123c',
      secondary: '#fb7185',
      sidebar: '#4c0519',
      bg: '#fff1f2',
      surface: '#ffffff',
      text: '#4c0519',
      muted: '#9ca3af',
      border: '#fecdd3',
      success: '#10b981',
      danger: '#ef4444',
      warning: '#f59e0b',
    },
  },
  midnight_dark: {
    id: 'midnight_dark',
    name: 'Midnight Dark',
    colors: {
      primary: '#6366f1',
      primaryHover: '#4f46e5',
      secondary: '#818cf8',
      sidebar: '#0f172a',
      bg: '#0f172a',
      surface: '#1e293b',
      text: '#f1f5f9',
      muted: '#94a3b8',
      border: '#334155',
      success: '#10b981',
      danger: '#ef4444',
      warning: '#f59e0b',
    },
    isDark: true,
  },
  cyber_punk: {
    id: 'cyber_punk',
    name: 'Cyber Punk',
    colors: {
      primary: '#00ff88',
      primaryHover: '#00cc6a',
      secondary: '#00b4d8',
      sidebar: '#0a0a0a',
      bg: '#0a0a0a',
      surface: '#1a1a1a',
      text: '#00ff88',
      muted: '#6b7280',
      border: '#2a2a2a',
      success: '#00ff88',
      danger: '#ff0055',
      warning: '#ffaa00',
    },
    isDark: true,
  },
  coffee_warm: {
    id: 'coffee_warm',
    name: 'Coffee Warm',
    colors: {
      primary: '#b45309',
      primaryHover: '#92400e',
      secondary: '#f59e0b',
      sidebar: '#451a03',
      bg: '#fffbeb',
      surface: '#ffffff',
      text: '#451a03',
      muted: '#78716c',
      border: '#fed7aa',
      success: '#10b981',
      danger: '#ef4444',
      warning: '#f59e0b',
    },
  },
  galaxy: {
    id: 'galaxy',
    name: 'Galaxy',
    colors: {
      primary: '#8b5cf6',
      primaryHover: '#7c3aed',
      secondary: '#ec4899',
      sidebar: '#1e1b4b',
      bg: '#0f172a',
      surface: '#1e1e2f',
      text: '#e2e8f0',
      muted: '#94a3b8',
      border: '#334155',
      success: '#10b981',
      danger: '#ef4444',
      warning: '#f59e0b',
    },
    isDark: true,
  },
};

function loadTheme() {
  const saved = localStorage.getItem(THEME_STORAGE_KEY);
  if (saved && PREDEFINED_THEMES[saved]) {
    currentTheme = saved;
    applyTheme(PREDEFINED_THEMES[saved]);
  } else {
    currentTheme = 'default_blue';
    applyTheme(PREDEFINED_THEMES.default_blue);
  }
}

function applyTheme(theme) {
  const root = document.documentElement;
  const colors = theme.colors;

  root.style.setProperty('--primary', colors.primary);
  root.style.setProperty('--primary-hover', colors.primaryHover);
  root.style.setProperty('--secondary', colors.secondary);
  root.style.setProperty('--sidebar', colors.sidebar);
  root.style.setProperty('--bg', colors.bg);
  root.style.setProperty('--surface', colors.surface);
  root.style.setProperty('--text', colors.text);
  root.style.setProperty('--muted', colors.muted);
  root.style.setProperty('--border', colors.border);
  root.style.setProperty('--success', colors.success);
  root.style.setProperty('--danger', colors.danger);
  root.style.setProperty('--warning', colors.warning);

  localStorage.setItem(THEME_STORAGE_KEY, theme.id);
}

function changeTheme(themeId) {
  if (PREDEFINED_THEMES[themeId]) {
    currentTheme = themeId;
    applyTheme(PREDEFINED_THEMES[themeId]);
    showToast(`Tema berhasil diganti menjadi ${PREDEFINED_THEMES[themeId].name}`, 'success');
    updateThemeSelectorUI(themeId);
  }
}

function updateThemeSelectorUI(selectedId) {
  const cards = document.querySelectorAll('.theme-card');
  cards.forEach((card) => {
    const themeId = card.dataset.themeId;
    if (themeId === selectedId) {
      card.classList.add('theme-card--selected');
    } else {
      card.classList.remove('theme-card--selected');
    }
  });
}

function showToast(message, type = 'info') {
  const toast = document.getElementById('toast');
  if (toast) {
    toast.textContent = message;
    toast.className = `toast toast--${type} toast--visible`;
    clearTimeout(toast._timer);
    toast._timer = setTimeout(() => {
      toast.classList.remove('toast--visible');
    }, 3000);
  }
}

function createThemeSelector() {
  if (document.getElementById('theme-selector-panel')) return;

  const panel = document.createElement('div');
  panel.id = 'theme-selector-panel';
  panel.className = 'theme-selector-panel';
  panel.innerHTML = `
    <div class="theme-selector-header">
      <h3>🎨 Ganti Tema Dashboard</h3>
      <button id="close-theme-panel" class="icon-btn" aria-label="Tutup">×</button>
    </div>
    <div class="theme-selector-grid">
      ${Object.entries(PREDEFINED_THEMES)
        .map(
          ([key, theme]) => `
          <div class="theme-card ${currentTheme === key ? 'theme-card--selected' : ''}" data-theme-id="${key}">
            <div class="theme-preview" style="background: ${theme.colors.bg}; border: 2px solid ${theme.colors.primary}">
              <div class="theme-preview-header" style="background: ${theme.colors.primary}"></div>
              <div class="theme-preview-sidebar" style="background: ${theme.colors.sidebar}"></div>
              <div class="theme-preview-content" style="background: ${theme.colors.surface}"></div>
            </div>
            <div class="theme-info">
              <strong>${theme.name}</strong>
              <div class="theme-colors">
                <span class="color-dot" style="background: ${theme.colors.primary}" title="Warna Utama"></span>
                <span class="color-dot" style="background: ${theme.colors.sidebar}" title="Sidebar"></span>
                <span class="color-dot" style="background: ${theme.colors.surface}" title="Kartu"></span>
              </div>
            </div>
          </div>
        `,
        )
        .join('')}
    </div>
    <div class="theme-selector-footer">
      <small>🎨 Tema akan tersimpan secara otomatis</small>
    </div>
  `;

  document.body.appendChild(panel);

  document.getElementById('close-theme-panel')?.addEventListener('click', () => {
    panel.classList.remove('theme-selector-panel--open');
  });

  panel.querySelectorAll('.theme-card').forEach((card) => {
    card.addEventListener('click', () => {
      const themeId = card.dataset.themeId;
      if (themeId) changeTheme(themeId);
    });
  });
}

function toggleThemePanel() {
  const panel = document.getElementById('theme-selector-panel');
  if (panel) {
    panel.classList.toggle('theme-selector-panel--open');
  } else {
    createThemeSelector();
    setTimeout(() => {
      document.getElementById('theme-selector-panel')?.classList.add('theme-selector-panel--open');
    }, 10);
  }
}

function addThemeToggleButton() {
  const topbarActions = document.querySelector('.topbar__actions');
  if (topbarActions && !document.getElementById('theme-toggle-btn')) {
    const themeBtn = document.createElement('button');
    themeBtn.id = 'theme-toggle-btn';
    themeBtn.className = 'btn btn--ghost btn--sm';
    themeBtn.innerHTML = '🎨 Ganti Tema';
    themeBtn.title = 'Ganti tema dashboard';
    themeBtn.addEventListener('click', toggleThemePanel);
    topbarActions.appendChild(themeBtn);
  }
}

function initThemeSystem() {
  loadTheme();
  addThemeToggleButton();
  createThemeSelector();
}

// Initialize when DOM is ready
if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', initThemeSystem);
} else {
  initThemeSystem();
}