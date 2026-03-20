import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'presentation/screens/video_feed_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: MicroDramaApp(),
    ),
  );
}

class MicroDramaApp extends StatelessWidget {
  const MicroDramaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Micro-Drama Platform',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.deepPurple,
        scaffoldBackgroundColor: Colors.black,
        useMaterial3: true,
      ),
      home: const VideoFeedScreen(),
    );
  }
}
