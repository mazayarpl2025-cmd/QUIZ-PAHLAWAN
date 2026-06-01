import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/quiz_admin_service.dart';

class AdminQuizManagementPage extends StatefulWidget {
  const AdminQuizManagementPage({super.key});

  @override
  State<AdminQuizManagementPage> createState() => _AdminQuizManagementPageState();
}

class _AdminQuizManagementPageState extends State<AdminQuizManagementPage> {
  List<Map<String, dynamic>> _quizzes = [];
  bool _isLoading = true;
  String? _expandedQuizId;

  @override
  void initState() {
    super.initState();
    _loadQuizzes();
  }

  Future<void> _loadQuizzes() async {
    setState(() => _isLoading = true);
    _quizzes = await QuizAdminService.getAllQuizzes();
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Quiz Management'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showQuizDialog(),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadQuizzes,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _quizzes.length,
              itemBuilder: (context, index) {
                final quiz = _quizzes[index];
                final isExpanded = _expandedQuizId == quiz['id'];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    children: [
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.deepPurple,
                          child: Text(
                            quiz['title'][0],
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        title: Text(
                          quiz['title'],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text('${quiz['category']} • ${quiz['quiz_levels']?.length ?? 0} Levels'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _showQuizDialog(quiz: quiz),
                            ),
                            IconButton(
                              icon: Icon(
                                isExpanded ? Icons.expand_less : Icons.expand_more,
                              ),
                              onPressed: () {
                                setState(() {
                                  _expandedQuizId = isExpanded ? null : quiz['id'];
                                });
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteQuiz(quiz['id']),
                            ),
                          ],
                        ),
                      ),
                      if (isExpanded)
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              // Levels Section
                              _buildLevelsSection(quiz),
                              const Divider(),
                              // Add Level Button
                              ElevatedButton.icon(
                                onPressed: () => _showLevelDialog(quiz['id']),
                                icon: const Icon(Icons.add),
                                label: const Text('Tambah Level'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildLevelsSection(Map<String, dynamic> quiz) {
    final levels = quiz['quiz_levels'] as List? ?? [];
    if (levels.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('Belum ada level. Tambah level baru.'),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Levels',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...levels.map((level) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ExpansionTile(
                title: Text(
                  'Level ${level['level_number']}: ${level['title']}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(level['description'] ?? 'Tidak ada deskripsi'),
                children: [
                  // Questions section
                  _buildQuestionsSection(quiz['id'], level['level_number']),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: ElevatedButton.icon(
                      onPressed: () => _showQuestionDialog(
                        quiz['id'],
                        level['level_number'],
                      ),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Tambah Soal'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                      ),
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildQuestionsSection(String quizId, int levelNumber) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: QuizAdminService.getQuestions(quizId, levelNumber),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final questions = snapshot.data!;
        if (questions.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Belum ada soal. Tambah soal baru.'),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: questions.length,
          itemBuilder: (context, index) {
            final q = questions[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: ListTile(
                leading: CircleAvatar(
                  child: Text('${index + 1}'),
                ),
                title: Text(
                  q['question_text'],
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  'Jawaban: ${q['options'][q['correct_index']]}',
                  style: const TextStyle(color: Colors.green),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, size: 18),
                      onPressed: () => _showQuestionDialog(
                        quizId,
                        levelNumber,
                        question: q,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                      onPressed: () => _deleteQuestion(q['id']),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showQuizDialog({Map<String, dynamic>? quiz}) async {
    final isEditing = quiz != null;
    final titleController = TextEditingController(text: quiz?['title']);
    final categoryController = TextEditingController(text: quiz?['category']);
    final heroNameController = TextEditingController(text: quiz?['hero_name']);
    final imageUrlController = TextEditingController(text: quiz?['image_url']);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? 'Edit Quiz' : 'Tambah Quiz Baru'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul Quiz',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: categoryController,
                decoration: const InputDecoration(
                  labelText: 'Kategori (pahlawan/monumen/museum/makam)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: heroNameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Pahlawan/Monumen',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: imageUrlController,
                decoration: const InputDecoration(
                  labelText: 'URL Gambar',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final quizData = {
                'id': isEditing ? quiz['id'] : titleController.text.toLowerCase().replaceAll(' ', '_'),
                'title': titleController.text,
                'category': categoryController.text,
                'hero_name': heroNameController.text,
                'image_url': imageUrlController.text,
              };
              if (isEditing) {
                await QuizAdminService.updateQuiz(quiz['id'], quizData);
              } else {
                await QuizAdminService.createQuiz(quizData);
              }
              Navigator.pop(context);
              _loadQuizzes();
            },
            child: Text(isEditing ? 'Update' : 'Simpan'),
          ),
        ],
      ),
    );
  }

  void _showLevelDialog(String quizId, {Map<String, dynamic>? level}) async {
    final isEditing = level != null;
    final levelNumberController = TextEditingController(
      text: level?['level_number']?.toString() ?? '',
    );
    final titleController = TextEditingController(text: level?['title']);
    final descriptionController = TextEditingController(text: level?['description']);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? 'Edit Level' : 'Tambah Level Baru'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: levelNumberController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Level Number (1, 2, 3)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul Level',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi/Materi',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final levelData = {
                'quiz_id': quizId,
                'level_number': int.parse(levelNumberController.text),
                'title': titleController.text,
                'description': descriptionController.text,
              };
              if (isEditing) {
                await QuizAdminService.updateLevel(level['id'], levelData);
              } else {
                await QuizAdminService.createLevel(levelData);
              }
              Navigator.pop(context);
              _loadQuizzes();
            },
            child: Text(isEditing ? 'Update' : 'Simpan'),
          ),
        ],
      ),
    );
  }

  void _showQuestionDialog(
    String quizId,
    int levelNumber, {
    Map<String, dynamic>? question,
  }) async {
    final isEditing = question != null;
    final questionController = TextEditingController(text: question?['question_text']);
final options = question?['options'] as List? ?? [];

final option1Controller = TextEditingController(
  text: options.isNotEmpty ? options[0] : ''
);
final option2Controller = TextEditingController(
  text: options.length > 1 ? options[1] : ''
);
final option3Controller = TextEditingController(
  text: options.length > 2 ? options[2] : ''
);
final option4Controller = TextEditingController(
  text: options.length > 3 ? options[3] : ''
);

    int correctIndex = question?['correct_index'] ?? 0;
    final explanationController = TextEditingController(text: question?['explanation']);

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: Text(isEditing ? 'Edit Soal' : 'Tambah Soal Baru'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: questionController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Pertanyaan',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: option1Controller,
                    decoration: const InputDecoration(
                      labelText: 'Opsi A',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: option2Controller,
                    decoration: const InputDecoration(
                      labelText: 'Opsi B',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: option3Controller,
                    decoration: const InputDecoration(
                      labelText: 'Opsi C',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: option4Controller,
                    decoration: const InputDecoration(
                      labelText: 'Opsi D',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: correctIndex,
                    decoration: const InputDecoration(
                      labelText: 'Jawaban Benar',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 0, child: Text('A')),
                      DropdownMenuItem(value: 1, child: Text('B')),
                      DropdownMenuItem(value: 2, child: Text('C')),
                      DropdownMenuItem(value: 3, child: Text('D')),
                    ],
                    onChanged: (value) {
                      setStateDialog(() => correctIndex = value ?? 0);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: explanationController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Penjelasan (opsional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final questionData = {
                    'quiz_id': quizId,
                    'level_number': levelNumber,
                    'question_text': questionController.text,
                    'options': [
                      option1Controller.text,
                      option2Controller.text,
                      option3Controller.text,
                      option4Controller.text,
                    ],
                    'correct_index': correctIndex,
                    'explanation': explanationController.text,
                  };
                  if (isEditing) {
                    await QuizAdminService.updateQuestion(question['id'], questionData);
                  } else {
                    await QuizAdminService.createQuestion(questionData);
                  }
                  Navigator.pop(context);
                  _loadQuizzes();
                },
                child: Text(isEditing ? 'Update' : 'Simpan'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _deleteQuiz(String quizId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Quiz'),
        content: const Text('Apakah Anda yakin ingin menghapus quiz ini? Semua level dan soal akan terhapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await QuizAdminService.deleteQuiz(quizId);
      _loadQuizzes();
    }
  }

  void _deleteQuestion(int questionId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Soal'),
        content: const Text('Apakah Anda yakin ingin menghapus soal ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await QuizAdminService.deleteQuestion(questionId);
      _loadQuizzes();
    }
  }
}