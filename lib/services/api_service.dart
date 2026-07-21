import 'package:dio/dio.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:get/get.dart';

class ApiService extends GetxService {
  late Dio dio;
  late PersistCookieJar cookieJar;

  Future<ApiService> init() async {
    dio = Dio(BaseOptions(
      baseUrl: 'https://cronusmarketintelligence.com',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ));

    final appDocDir = await getApplicationDocumentsDirectory();
    final appDocPath = appDocDir.path;

    cookieJar = PersistCookieJar(
      ignoreExpires: true,
      storage: FileStorage("$appDocPath/.cookies/"),
    );

    dio.interceptors.add(CookieManager(cookieJar));
    
    // Add logger to see API requests and responses in debug console
    dio.interceptors.add(PrettyDioLogger(
      requestHeader: true,
      requestBody: true,
      responseBody: true,
      responseHeader: false,
      error: true,
      compact: true,
      maxWidth: 90,
    ));

    return this;
  }
}
