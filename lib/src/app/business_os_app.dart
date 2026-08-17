import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'main_shell_screen.dart';

class BusinessOsApp extends StatelessWidget {
  const BusinessOsApp({
    super.key,
    this.initialIndex = 0,
  });

  final int initialIndex;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'บิซิเนส OS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: MainShellScreen(initialIndex: initialIndex),
    );
  }
}
