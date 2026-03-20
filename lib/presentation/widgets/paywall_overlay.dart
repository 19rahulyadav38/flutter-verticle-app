import 'dart:ui';
import 'package:flutter/material.dart';
import '../animations/shimmer_button.dart';

class PaywallOverlay extends StatefulWidget {
  final VoidCallback onUnlock;

  const PaywallOverlay({super.key, required this.onUnlock});

  @override
  State<PaywallOverlay> createState() => _PaywallOverlayState();
}

class _PaywallOverlayState extends State<PaywallOverlay> with SingleTickerProviderStateMixin {
  late AnimationController _appearController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _appearController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1), // Slide up from bottom
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _appearController,
        curve: Curves.easeOutBack, // Spring bounce
      ),
    );

    _appearController.forward();
  }

  @override
  void dispose() {
    _appearController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Background live video Blur
        TweenAnimationBuilder(
          duration: const Duration(milliseconds: 400),
          tween: Tween<double>(begin: 0.0, end: 12.0),
          builder: (context, double blurValue, child) {
            return BackdropFilter(
              filter: ImageFilter.blur(sigmaX: blurValue, sigmaY: blurValue),
              child: Container(
                color: Colors.black.withOpacity(0.4),
              ),
            );
          },
        ),
        
        // Content Slide Up
        Align(
          alignment: Alignment.bottomCenter,
          child: SlideTransition(
            position: _slideAnimation,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E), // Premium dark theme
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black54,
                    blurRadius: 30,
                    offset: Offset(0, 15),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock_person_rounded, size: 56, color: Colors.purpleAccent),
                  const SizedBox(height: 20),
                  const Text(
                    "Unlock Full Episode",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "You've watched the free preview. Unlock right now to continue the drama without interruptions!",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade400,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 32),
                  ShimmerButton(
                    text: 'Unlock Episode',
                    onPressed: widget.onUnlock,
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {},
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.grey.shade500,
                    ),
                    child: const Text("Restore Purchases"),
                  )
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
