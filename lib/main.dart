import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/playlist_provider.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PlaytimeApp());
}

class PlaytimeApp extends StatelessWidget {
  const PlaytimeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PlaylistProvider(),
      child: MaterialApp(
        title: 'Playtime',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const HomeScreen(),
      ),
    );
  }
}
