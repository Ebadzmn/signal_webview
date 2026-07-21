import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:signal_webview/features/webview/controllers/webview_controller.dart';
import 'package:signal_webview/features/auth/controllers/auth_controller.dart';

class WebviewPage extends StatelessWidget {
  const WebviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final WebviewController controller = Get.find<WebviewController>();

    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) async {
        if (didPop) return;
        
        if (controller.webViewController != null) {
          final bool canGoBack = await controller.webViewController!.canGoBack();
          if (canGoBack) {
            controller.webViewController!.goBack();
          } else {
            SystemNavigator.pop();
          }
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(65),
          child: Obx(() => Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF0F1722),
                      Color(0xFF06090E),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.white.withOpacity(0.05),
                      width: 1,
                    ),
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: SizedBox(
                    height: 65,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          // Logo with slight glow
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF4384F5).withOpacity(0.1),
                                  blurRadius: 12,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Image.asset(
                              'assets/image.png',
                              height: 28,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Text(
                                'RegimeSignal™',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ),
                          const Spacer(),
                          // Reload button (Soft style)
                          Container(
                            margin: const EdgeInsets.only(right: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.03),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.05),
                              ),
                            ),
                            child: IconButton(
                              icon: Icon(
                                Icons.refresh_rounded,
                                color: Colors.grey[300],
                                size: 22,
                              ),
                              onPressed: controller.reload,
                              tooltip: 'Reload',
                              splashColor: Colors.white.withOpacity(0.1),
                              highlightColor: Colors.transparent,
                              padding: const EdgeInsets.all(10),
                              constraints: const BoxConstraints(),
                            ),
                          ),
                          // Logout button (Accent style)
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  const Color(0xFF4384F5).withOpacity(0.15),
                                  const Color(0xFF4384F5).withOpacity(0.05),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFF4384F5).withOpacity(0.3),
                              ),
                            ),
                            child: IconButton(
                              icon: const Icon(
                                Icons.logout_rounded,
                                color: Color(0xFF6B9DF8),
                                size: 22,
                              ),
                              onPressed: () {
                                Get.find<AuthController>().logout();
                              },
                              tooltip: 'Logout',
                              splashColor: const Color(0xFF4384F5).withOpacity(0.2),
                              highlightColor: Colors.transparent,
                              padding: const EdgeInsets.all(10),
                              constraints: const BoxConstraints(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // Progress bar overlaid at the very bottom
              if (controller.isLoading.value)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF4384F5).withOpacity(0.5),
                          blurRadius: 4,
                          offset: const Offset(0, -1),
                        ),
                      ],
                    ),
                    child: LinearProgressIndicator(
                      value: controller.progress.value > 0 ? controller.progress.value : null,
                      minHeight: 2,
                      backgroundColor: Colors.transparent,
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF4384F5)),
                    ),
                  ),
                ),
            ],
          )),
        ),
        body: SafeArea(
          child: Obx(
            () => Stack(
              children: [
                if (!controller.hasError.value && controller.isCookieSynced.value)
                  RefreshIndicator(
                    onRefresh: controller.reload,
                    child: InAppWebView(
                      initialUrlRequest: URLRequest(url: WebUri('https://cronusmarketintelligence.com/?app=1')),
                      initialSettings: InAppWebViewSettings(
                        javaScriptEnabled: true,
                        useShouldOverrideUrlLoading: false,
                        mediaPlaybackRequiresUserGesture: false,
                        allowsInlineMediaPlayback: true,
                      ),
                      onWebViewCreated: (InAppWebViewController webViewController) {
                        controller.webViewController = webViewController;
                      },
                      onLoadStart: (InAppWebViewController webViewController, WebUri? url) {
                        controller.isLoading.value = true;
                        controller.hasError.value = false;
                      },
                      onLoadStop: (InAppWebViewController webViewController, WebUri? url) async {
                        controller.isLoading.value = false;
                      },
                      onProgressChanged: (InAppWebViewController webViewController, int progress) {
                        controller.progress.value = progress / 100.0;
                      },
                      onReceivedError: (InAppWebViewController webViewController, WebResourceRequest request, WebResourceError error) {
                        controller.hasError.value = true;
                        controller.isLoading.value = false;
                      },
                    ),
                  ),

                if (controller.isLoading.value)
                  const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.blueAccent),
                    ),
                  ),

                if (controller.hasError.value)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.wifi_off_rounded, size: 80, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          const Text(
                            'Oops! Something went wrong.',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Please check your internet connection.',
                            style: TextStyle(color: Colors.grey[400]),
                          ),
                          const SizedBox(height: 32),
                          ElevatedButton.icon(
                            onPressed: controller.reload,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Try Again'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
