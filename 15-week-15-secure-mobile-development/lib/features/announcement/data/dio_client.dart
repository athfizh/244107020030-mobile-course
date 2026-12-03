import 'package:dio/dio.dart';

import '../../../../core/app_config.dart';

final announcementDio = Dio(
  BaseOptions(
    // Base URL berasal dari konfigurasi build, bukan ditulis di kode.
    baseUrl: AppConfig.apiBaseUrl,
    connectTimeout: AppConfig.connectTimeout,
    receiveTimeout: AppConfig.receiveTimeout,
  ),
);
