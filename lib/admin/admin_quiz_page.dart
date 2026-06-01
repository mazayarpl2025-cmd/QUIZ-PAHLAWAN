import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../quiz_data_service.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';

class AdminQuizPage extends StatefulWidget {
  const AdminQuizPage({super.key});

  @override
  State<AdminQuizPage> createState() => _AdminQuizPageState();
}

class _AdminQuizPageState extends State<AdminQuizPage> {

  String? _expandedQuizId;
  String? _expandedLevelKey;
  bool _checkingAdmin = true;
  bool _isAdmin = false;
  bool _migrating = false;

  final List<String> _categories = const [
    'pahlawan',
    'monumen',
    'museum',
    'makam'
  ];
  
  var _migrateStaticDataToFirestore;

  @override
  void initState() {
    super.initState();
    _checkAdmin();
  }

  Future<void> _checkAdmin() async {
    final isAdmin = await AuthService.checkAdminStatus();
    if (!mounted) return;
    setState(() {
      _isAdmin = isAdmin;
      _checkingAdmin = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_checkingAdmin) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!_isAdmin) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Kelola Quiz'),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: const Center(
          child: Text('Akses ditolak. Hanya admin yang bisa mengelola quiz.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Kelola Quiz'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showCreateQuizDialog,
            tooltip: 'Tambah Quiz',
          ),
          IconButton(
            icon: const Icon(Icons.cloud_upload),
            onPressed: _migrating ? null : _migrateStaticDataToFirestore,
            tooltip: 'Migrasi quiz_data_service.dart',
          ),
        ],
      ),
      body: Stack(
        children: [
          widget,
          if (_migrating)
            Container(
              color: Colors.black.withOpacity(0.2),
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  List<Widget> _buildLevelsList(String quizId, Map<String, dynamic> quizData) {
    final levels =
        Map<String, dynamic>.from((quizData['levels'] as Map?) ?? {});
    if (levels.isEmpty) {
      return [
        Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                Icon(Icons.warning_amber,
                    size: 48, color: Colors.grey.shade400),
                const SizedBox(height: 8),
                Text(
                  'Belum ada level. Tambah level baru.',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ),
      ];
    }

    final sortedKeys = levels.keys.toList()
      ..sort((a, b) {
        final ai = int.tryParse(a);
        final bi = int.tryParse(b);
        if (ai == null || bi == null) return a.compareTo(b);
        return ai.compareTo(bi);
      });

    return sortedKeys.map((levelKey) {
      final levelData =
          Map<String, dynamic>.from((levels[levelKey] as Map?) ?? {});
      final isExpanded = _expandedLevelKey == '$quizId-$levelKey';
      final questions = (levelData['questions'] as List?) ?? [];
      final title = (levelData['title'] ?? '').toString();

      return Card(
        margin: const EdgeInsets.only(bottom: 12),
        color: Theme.of(context).cardColor.withOpacity(0.5),
        child: Column(
          children: [
            ListTile(
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: Text(
                  levelKey,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              title: Text(
                title.isNotEmpty ? title : 'Level $levelKey',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                '${questions.length} soal • ${(levelData['materi'] ?? '').toString().length} karakter materi',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, size: 18, color: Colors.blue),
                    onPressed: () =>
                        _showEditLevelDialog(quizId, levelKey, levelData),
                  ),
                  IconButton(
                    icon: Icon(
                        isExpanded ? Icons.expand_less : Icons.expand_more,
                        size: 18),
                    onPressed: () {
                      setState(() {
                        _expandedLevelKey =
                            isExpanded ? null : '$quizId-$levelKey';
                      });
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                    onPressed: () => _deleteLevel(quizId, levelKey, questions as List<Map<String, dynamic>>),
                  ),
                ],
              ),
            ),
            if (isExpanded) ...[
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Materi Level $levelKey',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              TextButton.icon(
                                onPressed: () =>
                                    _editMateri(quizId, levelKey, levelData),
                                icon: const Icon(Icons.edit, size: 16),
                                label: const Text('Edit'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            (levelData['materi'] ?? '').toString().isNotEmpty
                                ? (levelData['materi'] ?? '').toString()
                                : 'Belum ada materi. Klik Edit untuk menambahkan materi.',
                            style: TextStyle(
                              fontSize: 13,
                              color: (levelData['materi'] ?? '')
                                      .toString()
                                      .isNotEmpty
                                  ? Colors.black87
                                  : Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Soal (${questions.length}/5)',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        ElevatedButton.icon(
                          onPressed: () =>
                              _showCreateQuestionDialog(quizId, levelKey),
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('Tambah Soal'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ..._buildQuestionsList(quizId, levelKey, questions),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    }).toList();
  }

  List<Widget> _buildQuestionsList(
    String quizId,
    String levelKey,
    List<dynamic> questions,
  ) {
    if (questions.isEmpty) {
      return [
        Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Belum ada soal. Klik "Tambah Soal" untuk menambahkan.',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
        ),
      ];
    }

    return List.generate(questions.length, (index) {
      final q = Map<String, dynamic>.from((questions[index] as Map?) ?? {});
      final options = (q['options'] as List?) ?? const [];
      final correctIndex = (q['correctIndex'] as int?) ?? 0;

      return Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: Colors.blue.shade100,
            child: Text('${index + 1}',
                style: const TextStyle(color: Colors.blue)),
          ),
          title: Text(
            (q['text'] ?? '').toString(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
          subtitle: Text(
            options.isNotEmpty &&
                    correctIndex >= 0 &&
                    correctIndex < options.length
                ? 'Jawaban: ${options[correctIndex]}'
                : 'Jawaban: -',
            style: const TextStyle(fontSize: 11, color: Colors.green),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit, size: 18, color: Colors.blue),
                onPressed: () => _showEditQuestionDialog(
                  quizId,
                  levelKey,
                  index,
                  q,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                onPressed: () =>
                    _deleteQuestion(quizId, levelKey, index, questions, q),
              ),
            ],
          ),
        ),
      );
    });
  }

  void _showCreateQuizDialog() {
    final titleCtrl = TextEditingController();
    final heroCtrl = TextEditingController();
    final imageCtrl = TextEditingController();
    String category = _categories.first;

    Get.dialog(
      AlertDialog(
        title: const Text('Tambah Quiz Baru'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Judul Quiz'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: heroCtrl,
                decoration:
                    const InputDecoration(labelText: 'Nama Pahlawan/Monumen'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: category,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: _categories
                    .map((c) => DropdownMenuItem(
                        value: c, child: Text(c.toUpperCase())))
                    .toList(),
                onChanged: (v) => category = v ?? _categories.first,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: imageCtrl,
                decoration:
                    const InputDecoration(labelText: 'Image URL (opsional)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final now = DateTime.now();
              final quizId = _slugify(titleCtrl.text);
              var _firestore;
              final docRef = quizId.isNotEmpty
                  ? _firestore.collection('quizzes').doc(quizId)
                  : _firestore.collection('quizzes').doc();
              final existing = await docRef.get();
              if (existing.exists) {
                NotificationService.showError(
                    'ID quiz sudah ada. Ubah judul quiz.');
                return;
              }

              var Timestamp;
              await docRef.set({
                'title': titleCtrl.text,
                'heroName': heroCtrl.text,
                'category': category,
                'imageUrl': imageCtrl.text,
                'isActive': true,
                'createdAt': Timestamp.fromDate(now),
                'updatedAt': Timestamp.fromDate(now),
                'levels': {
                  '1': {
                    'title': '',
                    'materi': '',
                    'isLocked': false,
                    'requiredScore': 0,
                    'questions': [],
                  },
                  '2': {
                    'title': '',
                    'materi': '',
                    'isLocked': true,
                    'requiredScore': 100,
                    'questions': [],
                  },
                  '3': {
                    'title': '',
                    'materi': '',
                    'isLocked': true,
                    'requiredScore': 100,
                    'questions': [],
                  },
                },
              });
              Get.back();
              NotificationService.showSuccess('Quiz berhasil dibuat');
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _showEditQuizDialog(String quizId, Map<String, dynamic> quizData) {
    final titleCtrl =
        TextEditingController(text: (quizData['title'] ?? '').toString());
    final heroCtrl =
        TextEditingController(text: (quizData['heroName'] ?? '').toString());
    final imageCtrl =
        TextEditingController(text: (quizData['imageUrl'] ?? '').toString());
    String category = (quizData['category'] ?? _categories.first).toString();
    if (!_categories.contains(category)) category = _categories.first;

    Get.dialog(
      AlertDialog(
        title: const Text('Edit Quiz'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Judul Quiz'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: heroCtrl,
                decoration:
                    const InputDecoration(labelText: 'Nama Pahlawan/Monumen'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: category,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: _categories
                    .map((c) => DropdownMenuItem(
                        value: c, child: Text(c.toUpperCase())))
                    .toList(),
                onChanged: (v) => category = v ?? _categories.first,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: imageCtrl,
                decoration:
                    const InputDecoration(labelText: 'Image URL (opsional)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              var FieldValue;
              var _firestore;
              await _firestore.collection('quizzes').doc(quizId).update({
                'title': titleCtrl.text,
                'heroName': heroCtrl.text,
                'category': category,
                'imageUrl': imageCtrl.text,
                'updatedAt': FieldValue.serverTimestamp(),
              });
              Get.back();
              NotificationService.showSuccess('Quiz berhasil diupdate');
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _showCreateLevelDialog(String quizId) {
    final titleCtrl = TextEditingController();
    final materiCtrl = TextEditingController();
    final requiredScoreCtrl = TextEditingController(text: '0');
    String levelNumber = '1';
    bool isLocked = false;
    int requiredScore = 0;

    Get.dialog(
      StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text('Tambah Level Baru'),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: levelNumber,
                    decoration: const InputDecoration(labelText: 'Level'),
                    items: ['1', '2', '3']
                        .map((l) =>
                            DropdownMenuItem(value: l, child: Text('Level $l')))
                        .toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      setStateDialog(() {
                        levelNumber = v;
                        if (levelNumber == '1') {
                          isLocked = false;
                          requiredScore = 0;
                        } else {
                          isLocked = true;
                          requiredScore = 100;
                        }
                        requiredScoreCtrl.text = requiredScore.toString();
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Judul Level'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: materiCtrl,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      labelText: 'Materi Pembelajaran',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Terkunci'),
                    value: isLocked,
                    onChanged: levelNumber == '1'
                        ? null
                        : (v) => setStateDialog(() => isLocked = v),
                  ),
                  TextField(
                    decoration:
                        const InputDecoration(labelText: 'Required Score'),
                    keyboardType: TextInputType.number,
                    controller: requiredScoreCtrl,
                    onChanged: (v) =>
                        requiredScore = int.tryParse(v) ?? requiredScore,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Get.back(), child: const Text('Batal')),
              ElevatedButton(
                onPressed: () async {
                  var FieldValue;
                  var _firestore;
                  await _firestore.collection('quizzes').doc(quizId).update({
                    'levels.$levelNumber': {
                      'title': titleCtrl.text,
                      'materi': materiCtrl.text,
                      'isLocked': isLocked,
                      'requiredScore': requiredScore,
                      'questions': [],
                    },
                    'updatedAt': FieldValue.serverTimestamp(),
                  });
                  Get.back();
                  NotificationService.showSuccess('Level berhasil ditambahkan');
                },
                child: const Text('Simpan'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showEditLevelDialog(
      String quizId, String levelKey, Map<String, dynamic> levelData) {
    final titleCtrl =
        TextEditingController(text: (levelData['title'] ?? '').toString());
    final requiredScoreCtrl = TextEditingController(
      text: ((levelData['requiredScore'] ?? 0) as num).toInt().toString(),
    );
    bool isLocked = (levelData['isLocked'] ?? false) == true;

    Get.dialog(
      StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: Text('Edit Level $levelKey'),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Judul Level'),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Terkunci'),
                    value: isLocked,
                    onChanged: levelKey == '1'
                        ? null
                        : (v) => setStateDialog(() => isLocked = v),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: requiredScoreCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Required Score'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Get.back(), child: const Text('Batal')),
              ElevatedButton(
                onPressed: () async {
                  var FieldValue;
                  var _firestore;
                  await _firestore.collection('quizzes').doc(quizId).update({
                    'levels.$levelKey.title': titleCtrl.text,
                    'levels.$levelKey.isLocked': isLocked,
                    'levels.$levelKey.requiredScore':
                        int.tryParse(requiredScoreCtrl.text) ?? 0,
                    'updatedAt': FieldValue.serverTimestamp(),
                  });
                  Get.back();
                  NotificationService.showSuccess('Level berhasil diupdate');
                },
                child: const Text('Simpan'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _editMateri(
      String quizId, String levelKey, Map<String, dynamic> levelData) {
    final materiCtrl =
        TextEditingController(text: (levelData['materi'] ?? '').toString());

    Get.dialog(
      AlertDialog(
        title: Text('Edit Materi Level $levelKey'),
        content: SizedBox(
          width: 520,
          child: TextField(
            controller: materiCtrl,
            maxLines: 10,
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              var FieldValue;
              var _firestore;
              await _firestore.collection('quizzes').doc(quizId).update({
                'levels.$levelKey.materi': materiCtrl.text,
                'updatedAt': FieldValue.serverTimestamp(),
              });
              Get.back();
              NotificationService.showSuccess('Materi berhasil diupdate');
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _showCreateQuestionDialog(String quizId, String levelKey) {
    final questionCtrl = TextEditingController();
    final option1Ctrl = TextEditingController();
    final option2Ctrl = TextEditingController();
    final option3Ctrl = TextEditingController();
    final option4Ctrl = TextEditingController();
    final explanationCtrl = TextEditingController();
    int correctIndex = 0;

    Get.dialog(
      StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: Text('Tambah Soal - Level $levelKey'),
            content: SizedBox(
              width: 520,
              height: 560,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: questionCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Pertanyaan',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                        controller: option1Ctrl,
                        decoration: const InputDecoration(labelText: 'Opsi A')),
                    const SizedBox(height: 8),
                    TextField(
                        controller: option2Ctrl,
                        decoration: const InputDecoration(labelText: 'Opsi B')),
                    const SizedBox(height: 8),
                    TextField(
                        controller: option3Ctrl,
                        decoration: const InputDecoration(labelText: 'Opsi C')),
                    const SizedBox(height: 8),
                    TextField(
                        controller: option4Ctrl,
                        decoration: const InputDecoration(labelText: 'Opsi D')),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      value: correctIndex,
                      decoration:
                          const InputDecoration(labelText: 'Jawaban Benar'),
                      items: const [
                        DropdownMenuItem(value: 0, child: Text('A')),
                        DropdownMenuItem(value: 1, child: Text('B')),
                        DropdownMenuItem(value: 2, child: Text('C')),
                        DropdownMenuItem(value: 3, child: Text('D')),
                      ],
                      onChanged: (v) =>
                          setStateDialog(() => correctIndex = v ?? 0),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: explanationCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Penjelasan (opsional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Get.back(), child: const Text('Batal')),
              ElevatedButton(
                onPressed: () async {
                  var _firestore;
                  final quizRef = _firestore.collection('quizzes').doc(quizId);
                  final doc = await quizRef.get();
                  final data = doc.data() ?? {};
                  final levels =
                      Map<String, dynamic>.from((data['levels'] as Map?) ?? {});
                  final existingLevel = Map<String, dynamic>.from(
                      (levels[levelKey] as Map?) ?? {});
                  final questions = List<dynamic>.from(
                      (existingLevel['questions'] as List?) ?? const []);

                  questions.add({
                    'text': questionCtrl.text,
                    'options': [
                      option1Ctrl.text,
                      option2Ctrl.text,
                      option3Ctrl.text,
                      option4Ctrl.text,
                    ],
                    'correctIndex': correctIndex,
                    'explanation': explanationCtrl.text,
                  });

                  var FieldValue;
                  await quizRef.update({
                    'levels.$levelKey.questions': questions,
                    'updatedAt': FieldValue.serverTimestamp(),
                  });
                  Get.back();
                  NotificationService.showSuccess('Soal berhasil ditambahkan');
                },
                child: const Text('Simpan'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showEditQuestionDialog(
    String quizId,
    String levelKey,
    int questionIndex,
    Map<String, dynamic> question,
  ) {
    final questionCtrl =
        TextEditingController(text: (question['text'] ?? '').toString());
    final options = (question['options'] as List?) ?? const [];
    final option1Ctrl = TextEditingController(
        text: options.isNotEmpty ? options[0].toString() : '');
    final option2Ctrl = TextEditingController(
        text: options.length > 1 ? options[1].toString() : '');
    final option3Ctrl = TextEditingController(
        text: options.length > 2 ? options[2].toString() : '');
    final option4Ctrl = TextEditingController(
        text: options.length > 3 ? options[3].toString() : '');
    final explanationCtrl =
        TextEditingController(text: (question['explanation'] ?? '').toString());
    int correctIndex = (question['correctIndex'] as int?) ?? 0;

    Get.dialog(
      StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: Text('Edit Soal ${questionIndex + 1} - Level $levelKey'),
            content: SizedBox(
              width: 520,
              height: 560,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: questionCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Pertanyaan',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                        controller: option1Ctrl,
                        decoration: const InputDecoration(labelText: 'Opsi A')),
                    const SizedBox(height: 8),
                    TextField(
                        controller: option2Ctrl,
                        decoration: const InputDecoration(labelText: 'Opsi B')),
                    const SizedBox(height: 8),
                    TextField(
                        controller: option3Ctrl,
                        decoration: const InputDecoration(labelText: 'Opsi C')),
                    const SizedBox(height: 8),
                    TextField(
                        controller: option4Ctrl,
                        decoration: const InputDecoration(labelText: 'Opsi D')),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      value: correctIndex,
                      decoration:
                          const InputDecoration(labelText: 'Jawaban Benar'),
                      items: const [
                        DropdownMenuItem(value: 0, child: Text('A')),
                        DropdownMenuItem(value: 1, child: Text('B')),
                        DropdownMenuItem(value: 2, child: Text('C')),
                        DropdownMenuItem(value: 3, child: Text('D')),
                      ],
                      onChanged: (v) =>
                          setStateDialog(() => correctIndex = v ?? 0),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: explanationCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Penjelasan (opsional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Get.back(), child: const Text('Batal')),
              ElevatedButton(
                onPressed: () async {
                  var _firestore;
                  final quizRef = _firestore.collection('quizzes').doc(quizId);
                  final doc = await quizRef.get();
                  final data = doc.data() ?? {};
                  final levels =
                      Map<String, dynamic>.from((data['levels'] as Map?) ?? {});
                  final existingLevel = Map<String, dynamic>.from(
                      (levels[levelKey] as Map?) ?? {});
                  final questions = List<dynamic>.from(
                      (existingLevel['questions'] as List?) ?? const []);

                  if (questionIndex < 0 || questionIndex >= questions.length) {
                    NotificationService.showError('Soal tidak ditemukan');
                    return;
                  }

                  questions[questionIndex] = {
                    'text': questionCtrl.text,
                    'options': [
                      option1Ctrl.text,
                      option2Ctrl.text,
                      option3Ctrl.text,
                      option4Ctrl.text,
                    ],
                    'correctIndex': correctIndex,
                    'explanation': explanationCtrl.text,
                  };

                  var FieldValue;
                  await quizRef.update({
                    'levels.$levelKey.questions': questions,
                    'updatedAt': FieldValue.serverTimestamp(),
                  });
                  Get.back();
                  NotificationService.showSuccess('Soal berhasil diupdate');
                },
                child: const Text('Simpan'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _deleteQuiz(String quizId, String title) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Hapus Quiz'),
        content: Text(
            'Yakin ingin menghapus "$title"? Semua level dan soal akan terhapus.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
    if (confirm != true) return;

    try {
      var _firestore;
      await _firestore.collection('quizzes').doc(quizId).delete();
      NotificationService.showSuccess('Quiz berhasil dihapus');
      if (!mounted) return;
      setState(() {
        if (_expandedQuizId == quizId) _expandedQuizId = null;
        _expandedLevelKey = null;
      });
    } catch (e) {
      NotificationService.showError('Gagal menghapus quiz: $e');
    }
  }

  Future<void> _deleteLevel(String quizId, String levelKey, dynamic FieldValue) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Hapus Level'),
        content: Text(
          'Yakin ingin menghapus Level $levelKey? Semua soal dalam level ini akan terhapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
    if (confirm != true) return;

    try {
      var _firestore;
      await _firestore.collection('quizzes').doc(quizId).update({
        'levels.$levelKey': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      NotificationService.showSuccess('Level berhasil dihapus');
      if (!mounted) return;
      setState(() {
        if (_expandedLevelKey == '$quizId-$levelKey') _expandedLevelKey = null;
      });
    } catch (e) {
      NotificationService.showError('Gagal menghapus level: $e');
    }
  }

  Future<void> _deleteQuestion(
    String quizId,
    String levelKey,
    int questionIndex,
    List<dynamic> questions,
    dynamic FieldValue,
  ) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Hapus Soal'),
        content: Text('Yakin ingin menghapus soal ${questionIndex + 1}?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
    if (confirm != true) return;

    try {
      var _firestore;
      final quizRef = _firestore.collection('quizzes').doc(quizId);
      final doc = await quizRef.get();
      final data = doc.data() ?? {};
      final levels = Map<String, dynamic>.from((data['levels'] as Map?) ?? {});
      final level = Map<String, dynamic>.from((levels[levelKey] as Map?) ?? {});
      final currentQuestions =
          List<dynamic>.from((level['questions'] as List?) ?? const []);

      if (questionIndex < 0 || questionIndex >= currentQuestions.length) {
        NotificationService.showError('Soal tidak ditemukan');
        return;
      }

      currentQuestions.removeAt(questionIndex);
      await quizRef.update({
        'levels.$levelKey.questions': currentQuestions,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      NotificationService.showSuccess('Soal berhasil dihapus');
    } catch (e) {
      NotificationService.showError('Gagal menghapus soal: $e');
    }
  }

  Future<void> _migrateStaticDataToFrestore(dynamic Timestamp) async {
    setState(() => _migrating = true);

    try {
      final now = DateTime.now();
      int createdCount = 0;
      int skippedCount = 0;

      final quizzes = <Map<String, String>>[
        {
          'id': 'pahlawan_hamid_rusdi',
          'title': 'Pahlawan Hamid Rusdi',
          'heroName': 'Hamid Rusdi',
          'category': 'pahlawan',
        },
        {
          'id': 'pahlawan_kh_masjkur',
          'title': 'Pahlawan K.H. Masjkur',
          'heroName': 'K.H. Masjkur',
          'category': 'pahlawan',
        },
        {
          'id': 'pahlawan_abdul_manan_wijaya',
          'title': 'Pahlawan Abdul Manan Wijaya',
          'heroName': 'Abdul Manan Wijaya',
          'category': 'pahlawan',
        },
        {
          'id': 'pahlawan_abdul_gani',
          'title': 'Pahlawan Abdul Gani',
          'heroName': 'Abdul Gani',
          'category': 'pahlawan',
        },
        {
          'id': 'museum_malang',
          'title': 'Museum Kota Malang',
          'heroName': 'Museum Malang',
          'category': 'museum',
        },
        {
          'id': 'makam_pahlawan_malang',
          'title': 'Makam Pahlawan Malang',
          'heroName': 'Makam Pahlawan',
          'category': 'makam',
        },
        {
          'id': 'monumen_patung_hamid_rusdi',
          'title': 'Monumen Hamid Rusdi',
          'heroName': 'Patung Hamid Rusdi',
          'category': 'monumen',
        },
        {
          'id': 'monumen_tugu_malang',
          'title': 'Monumen Tugu Malang',
          'heroName': 'Tugu Malang',
          'category': 'monumen',
        },
        {
          'id': 'monumen_pesawat_mig21',
          'title': 'Monumen Pesawat Mig-21',
          'heroName': 'Pesawat Mig-21',
          'category': 'monumen',
        },
        {
          'id': 'monumen_juang45',
          'title': 'Monumen Juang 45',
          'heroName': 'Monumen Juang 45',
          'category': 'monumen',
        },
      ];

      for (final q in quizzes) {
        final quizId = q['id'] ?? '';
        if (quizId.isEmpty) continue;
        var _firestore;
        final docRef = _firestore.collection('quizzes').doc(quizId);
        final existing = await docRef.get();
        if (existing.exists) {
          skippedCount++;
          continue;
        }

        final levels = <String, dynamic>{};
        for (final levelKey in const ['1', '2', '3']) {
          final levelNumber = int.parse(levelKey);
          final questions =
              await QuizDataService.getQuestionsForLevel(quizId, levelNumber);
          levels[levelKey] = {
            'title': _defaultLevelTitle(q['category'] ?? '', levelNumber),
            'materi': '',
            'isLocked': levelNumber != 1,
            'requiredScore': levelNumber == 1 ? 0 : 100,
            'questions': questions
                .map((qq) => ({
                      'text': qq.text,
                      'options': qq.options,
                      'correctIndex': qq.correctIndex,
                      'explanation': qq.explanation ?? '',
                    }))
                .toList(),
          };
        }

        await docRef.set({
          'title': q['title'] ?? '',
          'heroName': q['heroName'] ?? '',
          'category': q['category'] ?? 'pahlawan',
          'imageUrl': '',
          'isActive': true,
          'createdAt': Timestamp.fromDate(now),
          'updatedAt': Timestamp.fromDate(now),
          'levels': levels,
        });
        createdCount++;
      }

      NotificationService.showSuccess(
        'Migrasi selesai. Ditambahkan: $createdCount, dilewati (sudah ada): $skippedCount',
      );
    } catch (e) {
      NotificationService.showError('Migrasi gagal: $e');
    } finally {
      if (mounted) setState(() => _migrating = false);
    }
  }

  String _defaultLevelTitle(String category, int levelNumber) {
    if (levelNumber == 1) return 'Materi Utama';
    if (category == 'pahlawan' && levelNumber == 2)
      return 'Taktik & Perjuangan';
    if (category == 'pahlawan' && levelNumber == 3)
      return 'Warisan & Penghormatan';
    if (levelNumber == 2) return 'Materi Lanjutan';
    return 'Materi Mendalam';
  }

  int _epochForSort(dynamic value) {
    if (value is Timestamp) return value.toDate().millisecondsSinceEpoch;
    if (value is DateTime) return value.millisecondsSinceEpoch;
    final dt = DateTime.tryParse((value ?? '').toString());
    if (dt != null) return dt.millisecondsSinceEpoch;
    return 0;
  }

  String _slugify(String input) {
    final v = input
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s_-]'), '')
        .replaceAll(RegExp(r'\s+'), '_')
        .replaceAll(RegExp(r'_+'), '_');
    return v;
  }
}

extension on Timestamp {
  toDate() {}
}

class Timestamp {
}

class QuerySnapshot {
}