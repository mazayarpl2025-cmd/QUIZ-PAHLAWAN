/** Paket quiz default — sama dengan kartu di lib/homepage.dart */
export const DEFAULT_HOMEPAGE_PACKAGES = [
  {
    id: 'category_pahlawan',
    title: 'Pahlawan Malang',
    description:
      'Pahami kisah pahlawan untuk meningkatkan literasi sejarah.',
    imageAsset: 'assets/hamidrusdi.png',
    category: 'pahlawan',
    sortOrder: 0,
  },
  {
    id: 'category_monumen',
    title: 'Monumen Kota Malang',
    description:
      'Uji pengetahuanmu tentang Monumen dan sejarah Kota Malang.',
    imageAsset: 'assets/monumen1.png',
    category: 'monumen',
    sortOrder: 1,
  },
  {
    id: 'category_museum',
    title: 'Museum Kota Malang',
    description:
      'Uji pengetahuanmu tentang museum, koleksi, dan sejarahnya di Malang.',
    imageAsset: 'assets/museum.png',
    category: 'museum',
    sortOrder: 2,
  },
  {
    id: 'category_makam',
    title: 'Makam Pahlawan Kota Malang',
    description:
      'Seberapa dalam kamu mengenal pahlawan Malang dan tempat peristirahatan terakhir mereka?',
    imageAsset: 'assets/makampahlawan.png',
    category: 'makam',
    sortOrder: 3,
  },
];

export const CATEGORY_LABELS = {
  pahlawan: 'Pahlawan',
  monumen: 'Monumen',
  museum: 'Museum',
  makam: 'Makam',
};

export const ASSET_OPTIONS = [
  'assets/hamidrusdi.png',
  'assets/khmasjur.png',
  'assets/abdulmananwijaya.png',
  'assets/abdulgani.png',
  'assets/monumenhamidrusdi.png',
  'assets/tugu.png',
  'assets/monumen3.png',
  'assets/MONUMEN45.png',
  'assets/monumen1.png',
  'assets/museum.png',
  'assets/makampahlawan.png',
];

export function defaultLevelsMap() {
  const emptyQuestion = () => ({
    text: '',
    options: ['', '', '', ''],
    correctIndex: 0,
    explanation: null,
  });

  const emptyQuestions5 = () => Array.from({ length: 5 }, () => emptyQuestion());

  return {
    '1': {
      materi: '',
      questions: emptyQuestions5(),
      requiredScore: 100,
      isLocked: false,
    },
    '2': {
      materi: '',
      questions: emptyQuestions5(),
      requiredScore: 100,
      isLocked: true,
    },
    '3': {
      materi: '',
      questions: emptyQuestions5(),
      requiredScore: 100,
      isLocked: true,
    },
  };
}

export function findDefaultPackage(id) {
  return DEFAULT_HOMEPAGE_PACKAGES.find((p) => p.id === id) ?? null;
}
