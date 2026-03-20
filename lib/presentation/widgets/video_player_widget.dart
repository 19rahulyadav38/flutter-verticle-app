import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../screens/video_feed_screen.dart' show GhostPlaceholder;
import 'like_animation_widget.dart';
import 'custom_scrubber_widget.dart';
import 'paywall_overlay.dart';

class VideoPlayerWidget extends StatefulWidget {
  final String videoUrl;
  final String videoId;
  final bool isVisible;

  const VideoPlayerWidget({
    super.key,
    required this.videoUrl,
    required this.videoId,
    required this.isVisible,
  });

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;
  bool _paywallShown = false;
  bool _hasUnlocked = false;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  void _checkPaywall() {
    if (!_hasUnlocked && !_paywallShown && _controller.value.position.inSeconds >= 10) {
      if (mounted) {
        setState(() {
          _paywallShown = true;
          _controller.pause();
        });
      }
    }
  }

  void _initController() {
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl))
      ..addListener(_checkPaywall)
      ..initialize().then((_) {
        if (mounted) {
          setState(() {
            _isInitialized = true;
            _controller.setLooping(true);
            if (widget.isVisible && !_paywallShown) {
              _controller.play();
            }
          });
        }
      });
  }

  @override
  void didUpdateWidget(VideoPlayerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isVisible != oldWidget.isVisible && _isInitialized) {
      if (widget.isVisible) {
        if (!_paywallShown) {
          _controller.play();
        }
      } else {
        _controller.pause();
        // Option to reset playback when invisible
        _controller.seekTo(Duration.zero);
      }
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_checkPaywall);
    _controller.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    if (_paywallShown) return;
    setState(() {
      if (_controller.value.isPlaying) {
        _controller.pause();
      } else {
        _controller.play();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const GhostPlaceholder();
    }

    return Container(
      color: Colors.black,
      child: Stack(
        alignment: Alignment.center,
        children: [
          LikeAnimationWidget(
            onTap: _togglePlayPause,
            child: SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _controller.value.size.width,
                  height: _controller.value.size.height,
                  child: VideoPlayer(_controller),
                ),
              ),
            ),
          ),
          
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: true,
              child: CustomScrubberWidget(controller: _controller),
            ),
          ),

          if (_paywallShown)
            Positioned.fill(
              child: PaywallOverlay(
                onUnlock: () {
                  setState(() {
                    _hasUnlocked = true;
                    _paywallShown = false;
                    _controller.play();
                  });
                },
              ),
            ),
        ],
      ),
    );
  }
}
