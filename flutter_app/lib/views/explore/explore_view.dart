import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class ExploreView extends StatelessWidget {
  const ExploreView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LinkUpColors.bg,
      appBar: AppBar(title: const Text('Explore')),
      body: Center(
        child: Text('Explore', style: TextStyle(color: LinkUpColors.textSecondary)),
      ),
    );
  }
}
