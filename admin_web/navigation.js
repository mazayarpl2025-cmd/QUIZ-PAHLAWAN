// navigation.js
// Centralized navigation for all admin pages

export const PAGES = {
    QUIZZES: 'quizzes',
    PACKAGES: 'packages',
    ANALYTICS: 'analytics',
    USERS: 'users'
};

export function navigateTo(page, params = {}) {
    switch(page) {
        case PAGES.QUIZZES:
            window.location.href = 'dashboard.html';
            break;
        case PAGES.PACKAGES:
            window.location.href = 'packages.html';
            break;
        case PAGES.ANALYTICS:
            window.location.href = 'analytics.html';
            break;
        case PAGES.USERS:
            window.location.href = 'dashboard.html?tab=students';
            break;
        default:
            window.location.href = 'dashboard.html';
    }
}

export function goBackToPackages() {
    window.location.href = 'packages.html';
}

export function goToPackageQuizzes(packageId) {
    window.location.href = `dashboard.html?package=${packageId}`;
}