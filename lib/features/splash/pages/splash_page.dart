import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/splash_controller.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SplashController>();
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF06090E),
      body: Stack(
        children: [
          // Animated background blobs
          AnimatedBuilder(
            animation: controller.animationController,
            builder: (context, child) {
              return Stack(
                children: [
                  // Top-left blue blob
                  Positioned(
                    top:
                        size.height * 0.05 +
                        (sin(controller.animationController.value * 2 * pi) *
                            150),
                    left:
                        size.width * 0.05 +
                        (cos(controller.animationController.value * 2 * pi) *
                            150),
                    child: Container(
                      width: 400,
                      height: 400,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF4384F5).withOpacity(0.6),
                      ),
                    ),
                  ),
                  // Bottom-right purple blob
                  Positioned(
                    bottom:
                        size.height * 0.05 +
                        (cos(controller.animationController.value * 2 * pi) *
                            150),
                    right:
                        size.width * 0.05 +
                        (sin(controller.animationController.value * 2 * pi) *
                            150),
                    child: Container(
                      width: 450,
                      height: 450,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF9068FF).withOpacity(0.5),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          // Heavy blur on top of blobs
          BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 100, sigmaY: 100),
            child: Container(color: Colors.transparent),
          ),

          // Centered logo + loading
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Glassmorphism card holding the logo
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 36,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF131A22).withOpacity(0.7),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.08),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.5),
                            blurRadius: 30,
                            spreadRadius: -5,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Image.asset(
                            'assets/image.png',
                            height: 40,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return const Text(
                                'RegimeSignal™',
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Full Market Cycle Intelligence Platform',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[400],
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 60),

                // Loading indicator
                SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      const Color(0xFF4384F5).withOpacity(0.8),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Checking session...',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
