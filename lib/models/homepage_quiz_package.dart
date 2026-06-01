class HomepageQuizPackage {
  final String id;
  final String title;
  final String description;
  final String imagePath;
  final String imageUrl;
  final String category;
  final bool isActive;
  final int sortOrder;
  final int quizCount;
  final int totalLevels;

  HomepageQuizPackage({
    required this.id,
    required this.title,
    required this.description,
    required this.imagePath,
    required this.imageUrl,
    required this.category,
    required this.isActive,
    required this.sortOrder,
    required this.quizCount,
    required this.totalLevels,
  });
}
