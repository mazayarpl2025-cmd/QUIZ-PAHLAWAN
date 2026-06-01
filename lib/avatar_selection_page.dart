import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'services/avatar_service.dart';

class AvatarSelectionPage extends StatefulWidget {
  const AvatarSelectionPage({super.key});

  @override
  State<AvatarSelectionPage> createState() => _AvatarSelectionPageState();
}

class _AvatarSelectionPageState extends State<AvatarSelectionPage> {
  String _selectedStyle = 'avataaars';
  String _seed = DateTime.now().millisecondsSinceEpoch.toString();
  bool _isLoading = false;

  final List<Map<String, String>> _avatarStyles = [
    {'name': 'Avataaars', 'value': 'avataaars'},
    {'name': 'Adventurer', 'value': 'adventurer'},
    {'name': 'Big Ears', 'value': 'big-ears'},
    {'name': 'Big Smile', 'value': 'big-smile'},
    {'name': 'Bottts', 'value': 'bottts'},
    {'name': 'Croodles', 'value': 'croodles'},
    {'name': 'Fun Emoji', 'value': 'fun-emoji'},
    {'name': 'Identicon', 'value': 'identicon'},
    {'name': 'Lorelei', 'value': 'lorelei'},
    {'name': 'Micah', 'value': 'micah'},
    {'name': 'Miniavs', 'value': 'miniavs'},
    {'name': 'Notionists', 'value': 'notionists'},
    {'name': 'Open Peeps', 'value': 'open-peeps'},
    {'name': 'Pixel Art', 'value': 'pixel-art'},
    {'name': 'Shapes', 'value': 'shapes'},
  ];

  String get currentAvatarUrl =>
      'https://api.dicebear.com/7.x/$_selectedStyle/png?seed=$_seed';

  void _randomizeSeed() {
    setState(() {
      _seed = DateTime.now().millisecondsSinceEpoch.toString();
    });
  }

  void _randomizeStyle() {
    setState(() {
      final randomIndex =
          DateTime.now().millisecondsSinceEpoch % _avatarStyles.length;
      _selectedStyle = _avatarStyles[randomIndex]['value']!;
      _seed = DateTime.now().millisecondsSinceEpoch.toString();
    });
  }

  Future<void> _saveAvatar() async {
    setState(() => _isLoading = true);
    await AvatarService.saveAvatar(currentAvatarUrl);
    setState(() => _isLoading = false);
    Get.back(result: true);
    Get.snackbar(
      'Success',
      'Profile picture updated!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;
    final subTextColor = theme.textTheme.bodySmall?.color;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Change Profile Picture'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: textColor,
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Avatar Preview
          Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundColor: theme.cardColor,
                  backgroundImage: NetworkImage(currentAvatarUrl),
                  onBackgroundImageError: (_, __) {},
                ),
                const SizedBox(height: 12),
                Text('Preview',
                    style: TextStyle(color: subTextColor, fontSize: 12)),
              ],
            ),
          ),

          // Style Selection Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Avatar Style',
                  style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 16),
                ),
                TextButton.icon(
                  onPressed: _randomizeStyle,
                  icon: const Icon(Icons.shuffle, size: 18),
                  label: const Text('Random Style'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Style List — fixed height increased to 80 to prevent overflow
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _avatarStyles.length,
              itemBuilder: (context, index) {
                final style = _avatarStyles[index];
                final isSelected = _selectedStyle == style['value'];
                final previewUrl =
                    'https://api.dicebear.com/7.x/${style['value']}/png?seed=preview';

                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedStyle = style['value']!);
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? theme.colorScheme.primary.withOpacity(0.15)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: isSelected
                          ? Border.all(
                              color: theme.colorScheme.primary, width: 2)
                          : null,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: theme.cardColor,
                          backgroundImage: NetworkImage(previewUrl),
                          onBackgroundImageError: (_, __) {},
                        ),
                        const SizedBox(height: 4),
                        Text(
                          // Show up to 6 chars to avoid overflow
                          style['name']!.length > 6
                              ? style['name']!.substring(0, 6)
                              : style['name']!,
                          style: TextStyle(
                            fontSize: 10,
                            color: isSelected
                                ? theme.colorScheme.primary
                                : subTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 24),

          // Random Avatar Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _randomizeSeed,
                icon: const Icon(Icons.refresh),
                label: const Text('Random Avatar'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Save Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveAvatar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Save Profile Picture',
                    style: TextStyle(fontSize: 16)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
