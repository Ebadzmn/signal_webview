import 'package:get/get.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:signal_webview/services/api_service.dart';

class WebviewController extends GetxController {
  InAppWebViewController? webViewController;
  var progress = 0.0.obs;
  var isLoading = true.obs;
  var hasError = false.obs;
  var isCookieSynced = false.obs;

  @override
  void onInit() {
    super.onInit();
    _syncCookies();
  }

  Future<void> _syncCookies() async {
    final apiService = Get.find<ApiService>();
    final uri = Uri.parse('https://cronusmarketintelligence.com');
    final cookies = await apiService.cookieJar.loadForRequest(uri);
    
    final cookieManager = CookieManager.instance();
    for (var cookie in cookies) {
      await cookieManager.setCookie(
        url: WebUri(uri.toString()),
        name: cookie.name,
        value: cookie.value,
        domain: cookie.domain ?? 'cronusmarketintelligence.com',
        path: cookie.path ?? '/',
        isSecure: cookie.secure,
        isHttpOnly: cookie.httpOnly,
        sameSite: HTTPCookieSameSitePolicy.LAX,
      );
    }
    isCookieSynced.value = true;
  }

  Future<void> reload() async {
    hasError.value = false;
    isLoading.value = true;
    if (webViewController != null) {
      await webViewController!.reload();
    }
  }
}
