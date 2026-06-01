import 'package:flutter/material.dart';
import 'services/avatar_service.dart';

class ProfileAvatarService {
  static String get currentUserAvatarUrl {
    return AvatarService.currentAvatarUrl.value;
  }

  static Future<String> avatarUrlFor(String name, [String? uid]) async {
    if (uid != null && uid.isNotEmpty) {
      return await AvatarService.getAvatarForUser(uid, name);
    }
    return AvatarService.getAvatarUrlSync(name);
  }
}

class ProfileAvatar extends StatelessWidget {
  final double radius;
  final String imageUrl;
  final Color fallbackColor;
  final String? name;

  const ProfileAvatar({
    super.key,
    required this.radius,
    required this.imageUrl,
    required this.fallbackColor,
    this.name,
  });

  @override
  Widget build(BuildContext context) {
    // If imageUrl is empty, use initials
    if (imageUrl.isEmpty) {
      final initial = name != null && name!.isNotEmpty ? name![0].toUpperCase() : '?';
      return CircleAvatar(
        radius: radius,
        backgroundColor: fallbackColor,
        child: Text(
          initial,
          style: TextStyle(
            fontSize: radius * 0.8,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      );
    }
    
    return CircleAvatar(
      radius: radius,
      backgroundColor: fallbackColor,
      backgroundImage: NetworkImage(imageUrl),
      onBackgroundImageError: (_, __) {
        // Fallback to initials if image fails to load
      },
    );
  }
}