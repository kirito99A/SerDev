import 'package:flutter/material.dart';

import '../../../core/widgets/app_custom_loader.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: AppCustomLoader(size: 96)),
    );
  }
}
