import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state/app_state.dart';
import 'screens/main_tab_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const QQApp());
}

class QQApp extends StatelessWidget {
  const QQApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(),
      child: MaterialApp(
        title: 'QQ Prototype',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const MainTabScreen(),
      ),
    );
  }
}
