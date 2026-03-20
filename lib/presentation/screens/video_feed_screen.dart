import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/providers/video_feed_provider.dart';
import '../widgets/video_player_widget.dart';

class VideoFeedScreen extends ConsumerStatefulWidget {
  const VideoFeedScreen({super.key});

  @override
  ConsumerState<VideoFeedScreen> createState() => _VideoFeedScreenState();
}

class _VideoFeedScreenState extends ConsumerState<VideoFeedScreen> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final videoFeedAsync = ref.watch(videoFeedProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: videoFeedAsync.when(
        data: (videos) {
          if (videos.isEmpty) {
            return const Center(child: Text("No videos found."));
          }
          return PageView.builder(
            controller: _pageController,
            scrollDirection: Axis.vertical,
            itemCount: videos.length,
            onPageChanged: (index) {
              ref.read(currentVideoIndexProvider.notifier).state = index;
            },
            itemBuilder: (context, index) {
              final video = videos[index];
              final currentIndex = ref.watch(currentVideoIndexProvider);
              final isVisible = (currentIndex == index);
              
              return VideoPlayerWidget(
                videoUrl: video.url, 
                videoId: video.id,
                isVisible: isVisible,
              );
            },
          );
        },
        loading: () => const GhostPlaceholder(),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}

class GhostPlaceholder extends StatefulWidget {
  const GhostPlaceholder({super.key});

  @override
  State<GhostPlaceholder> createState() => _GhostPlaceholderState();
}

class _GhostPlaceholderState extends State<GhostPlaceholder> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
    
    _opacity = Tween<double>(begin: 0.2, end: 0.6).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _opacity,
      builder: (context, child) {
        return Container(
          color: Colors.grey.shade900.withOpacity(_opacity.value),
          child: Center(
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey.shade800.withOpacity(_opacity.value),
              ),
            ),
          ),
        );
      },
    );
  }
}
