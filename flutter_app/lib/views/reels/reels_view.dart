import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class ReelsView extends StatelessWidget {
  const ReelsView({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: Text('Reels', style: TextStyle(color: Colors.white))),
      );
}
