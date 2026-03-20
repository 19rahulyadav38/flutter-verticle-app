import 'package:flutter/material.dart';

class LikeAnimationWidget extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const LikeAnimationWidget({
    super.key, 
    required this.child, 
    required this.onTap,
  });

  @override
  State<LikeAnimationWidget> createState() => _LikeAnimationWidgetState();
}

class _LikeAnimationWidgetState extends State<LikeAnimationWidget> {
  final List<_HeartTap> _hearts = [];
  int _counter = 0;

  void _handleDoubleTap(TapDownDetails details) {
    setState(() {
      _hearts.add(_HeartTap(id: _counter++, position: details.localPosition));
    });
  }

  void _removeHeart(int id) {
    setState(() {
      _hearts.removeWhere((h) => h.id == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onDoubleTapDown: _handleDoubleTap,
      onDoubleTap: () {}, // Required for onDoubleTapDown to fire properly
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          ..._hearts.map((heart) => Positioned(
            left: heart.position.dx - 50,
            top: heart.position.dy - 50,
            child: _AnimatedHeart(
              key: ValueKey(heart.id),
              onComplete: () => _removeHeart(heart.id),
            ),
          )),
        ],
      ),
    );
  }
}

class _HeartTap {
  final int id;
  final Offset position;
  _HeartTap({required this.id, required this.position});
}

class _AnimatedHeart extends StatefulWidget {
  final VoidCallback onComplete;
  
  const _AnimatedHeart({super.key, required this.onComplete});

  @override
  State<_AnimatedHeart> createState() => _AnimatedHeartState();
}

class _AnimatedHeartState extends State<_AnimatedHeart> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    // Spring physics proxy: overshoot up to 1.5, settle at 1.0
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.5)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.5, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 20,
      ),
      TweenSequenceItem(
        tween: ConstantTween<double>(1.0),
        weight: 40,
      ),
    ]).animate(_controller);

    _fadeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween<double>(1.0), weight: 60),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.0),
        weight: 40,
      ),
    ]).animate(_controller);

    _controller.forward().then((_) {
      widget.onComplete();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: const Icon(
              Icons.favorite,
              color: Colors.redAccent,
              size: 100,
            ),
          ),
        );
      },
    );
  }
}
