import 'package:dio/dio.dart';

/// Shared HTTP timeouts for Rain API clients.
const rainHttpTimeout = Duration(seconds: 15);

/// Creates a Dio client with the shared Rain timeouts.
Dio createRainDio() => Dio(
  BaseOptions(connectTimeout: rainHttpTimeout, receiveTimeout: rainHttpTimeout),
);
