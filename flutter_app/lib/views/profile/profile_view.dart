import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class NotificationsView extends StatelessWidget {
  const NotificationsView({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: LinkUpColors.bg,
        appBar: AppBar(title: const Text('Activity')),
        body: Center(child: Text('Notifications', style: TextStyle(color: LinkUpColors.textSecondary))),
      );
}

class ProfileView extends StatelessWidget {
  final String username;
  final bool isOwnProfile;
  const ProfileView({super.key, required this.username, this.isOwnProfile = false});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: LinkUpColors.bg,
        appBar: AppBar(title: Text(username)),
        body: Center(child: Text('Profile: $username', style: TextStyle(color: LinkUpColors.textSecondary))),
      );
}

class CreatePostView extends StatelessWidget {
  const CreatePostView({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: LinkUpColors.bg,
        appBar: AppBar(title: const Text('Create Post')),
        body: Center(child: Text('Create', style: TextStyle(color: LinkUpColors.textSecondary))),
      );
}
