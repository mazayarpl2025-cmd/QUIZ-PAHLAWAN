import { supabase } from './supabase.js';
import { $ } from './utils.js';

export async function loadAnalytics() {
  const grid = $('analytics-grid');
  const errorEl = $('analytics-error');
  if (grid) grid.innerHTML = '<p>Memuat analytics…</p>';
  if (errorEl) errorEl.hidden = true;

  try {
    // Get total users
    const { count: totalUsers, error: usersError } = await supabase
      .from('users')
      .select('*', { count: 'exact', head: true });

    // Get total quizzes
    const { count: totalQuizzes, error: quizzesError } = await supabase
      .from('quizzes')
      .select('*', { count: 'exact', head: true });

    // Get total questions
    const { count: totalQuestions, error: questionsError } = await supabase
      .from('quiz_questions')
      .select('*', { count: 'exact', head: true });

    // Get quiz attempts and scores
    const { data: attempts, error: attemptsError } = await supabase
      .from('quiz_progress')
      .select('score');

    const totalAttempts = attempts?.length || 0;
    let avgScore = 0;
    if (totalAttempts > 0) {
      const totalScore = attempts.reduce((sum, a) => sum + (a.score || 0), 0);
      avgScore = Math.round(totalScore / totalAttempts);
    }

    // Get category distribution from quizzes
    const { data: quizzes, error: catError } = await supabase
      .from('quizzes')
      .select('category');

    const categoryCounts = { pahlawan: 0, monumen: 0, museum: 0, makam: 0 };
    (quizzes || []).forEach(q => {
      const cat = q.category;
      if (categoryCounts[cat] !== undefined) categoryCounts[cat] += 1;
    });

    if (grid) {
      grid.innerHTML = `
        <div class="stat-card stat-card--blue">
          <div class="stat-card__icon">👥</div>
          <div class="stat-card__value">${totalUsers || 0}</div>
          <div class="stat-card__label">Total Users</div>
        </div>
        <div class="stat-card stat-card--indigo">
          <div class="stat-card__icon">📝</div>
          <div class="stat-card__value">${totalQuizzes || 0}</div>
          <div class="stat-card__label">Total Quizzes</div>
        </div>
        <div class="stat-card stat-card--navy">
          <div class="stat-card__icon">❓</div>
          <div class="stat-card__value">${totalQuestions || 0}</div>
          <div class="stat-card__label">Total Questions</div>
        </div>
        <div class="stat-card stat-card--sky">
          <div class="stat-card__icon">📊</div>
          <div class="stat-card__value">${totalAttempts}</div>
          <div class="stat-card__label">Quiz Attempts</div>
        </div>
        <div class="stat-card stat-card--green">
          <div class="stat-card__icon">⭐</div>
          <div class="stat-card__value">${avgScore}%</div>
          <div class="stat-card__label">Avg Score</div>
        </div>
      `;
    }

    const chips = $('analytics-categories');
    if (chips) {
      chips.innerHTML = Object.entries(categoryCounts)
        .map(
          ([key, count]) =>
            `<span class="chip">${key.charAt(0).toUpperCase() + key.slice(1)}: <strong>${count}</strong></span>`,
        )
        .join('');
    }
  } catch (e) {
    console.error('Analytics error:', e);
    if (grid) grid.innerHTML = '';
    if (errorEl) {
      errorEl.hidden = false;
      errorEl.textContent = `Error: ${e.message}. Pastikan koneksi Supabase berhasil.`;
    }
  }
}

export function initAnalyticsPage() {
  $('analytics-refresh')?.addEventListener('click', () =>
    loadAnalytics().catch((e) => {
      const errorEl = $('analytics-error');
      if (errorEl) {
        errorEl.hidden = false;
        errorEl.textContent = e.message;
      }
    }),
  );
}