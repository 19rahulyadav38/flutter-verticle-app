import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class CustomScrubberWidget extends StatefulWidget {
  final VideoPlayerController controller;

  const CustomScrubberWidget({super.key, required this.controller});

  @override
  State<CustomScrubberWidget> createState() => _CustomScrubberWidgetState();
}

class _CustomScrubberWidgetState extends State<CustomScrubberWidget> {
  bool _isDragging = false;
  double _dragProgress = 0.0;
  
  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  void _updateProgress(Offset localPosition, BoxConstraints constraints) {
    if (constraints.maxWidth == 0) return;
    double progress = localPosition.dx / constraints.maxWidth;
    progress = progress.clamp(0.0, 1.0);
    setState(() {
      _dragProgress = progress;
    });
  }

  void _seekToProgress() {
    final duration = widget.controller.value.duration;
    if (duration.inMilliseconds > 0) {
      final newPosition = duration * _dragProgress;
      widget.controller.seekTo(newPosition);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: widget.controller,
      builder: (context, VideoPlayerValue value, child) {
        final duration = value.duration.inMilliseconds;
        final position = value.position.inMilliseconds;
        
        double currentProgress = 0.0;
        if (duration > 0 && !_isDragging) {
          currentProgress = position / duration;
        } else if (_isDragging) {
          currentProgress = _dragProgress;
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            return GestureDetector(
              onHorizontalDragStart: (details) {
                setState(() { _isDragging = true; });
                _updateProgress(details.localPosition, constraints);
              },
              onHorizontalDragUpdate: (details) {
                _updateProgress(details.localPosition, constraints);
              },
              onHorizontalDragEnd: (details) {
                _seekToProgress();
                setState(() { _isDragging = false; });
              },
              onTapDown: (details) {
                setState(() { _isDragging = true; });
                _updateProgress(details.localPosition, constraints);
                _seekToProgress();
                setState(() { _isDragging = false; });
              },
              child: Container(
                height: 40,
                color: Colors.transparent, // Interactive hitbox
                alignment: Alignment.bottomCenter,
                child: CustomPaint(
                  size: Size(constraints.maxWidth, _isDragging ? 12 : 3),
                  painter: _ScrubberPainter(
                    progress: currentProgress,
                    isDragging: _isDragging,
                    tooltipText: _isDragging 
                      ? "${_formatDuration(value.duration * _dragProgress)} / ${_formatDuration(value.duration)}" 
                      : null,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _ScrubberPainter extends CustomPainter {
  final double progress;
  final bool isDragging;
  final String? tooltipText;

  _ScrubberPainter({
    required this.progress,
    required this.isDragging,
    this.tooltipText,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paintBg = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size.height;

    final paintFg = Paint()
      ..color = Colors.white
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size.height;

    final p1 = Offset(0, size.height / 2);
    final p2 = Offset(size.width, size.height / 2);
    canvas.drawLine(p1, p2, paintBg);

    final p3 = Offset(size.width * progress, size.height / 2);
    canvas.drawLine(p1, p3, paintFg);

    // Tooltip
    if (isDragging && tooltipText != null) {
      final textStyle = const TextStyle(
        color: Colors.white,
        fontSize: 14,
        fontWeight: FontWeight.bold,
        shadows: [Shadow(color: Colors.black, blurRadius: 2, offset: Offset(1, 1))],
      );
      final textSpan = TextSpan(text: tooltipText, style: textStyle);
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();

      double dx = size.width * progress - (textPainter.width / 2);
      dx = dx.clamp(8.0, size.width - textPainter.width - 8.0); // Padding
      
      final textOffset = Offset(dx, -(textPainter.height + 12));

      // Tooltip background bubble
      final bgRect = Rect.fromCenter(
        center: Offset(dx + textPainter.width / 2, textOffset.dy + textPainter.height / 2),
        width: textPainter.width + 16,
        height: textPainter.height + 8,
      );
      final bgPaint = Paint()..color = Colors.black.withOpacity(0.7);
      canvas.drawRRect(RRect.fromRectAndRadius(bgRect, const Radius.circular(8)), bgPaint);

      textPainter.paint(canvas, textOffset);
    }
  }

  @override
  bool shouldRepaint(covariant _ScrubberPainter oldDelegate) {
    return oldDelegate.progress != progress || 
           oldDelegate.isDragging != isDragging || 
           oldDelegate.tooltipText != tooltipText;
  }
}
