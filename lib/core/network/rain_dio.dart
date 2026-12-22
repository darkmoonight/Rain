import 'package:dio/dio.dart';

const rainHttpTimeout = Duration(seconds: 15);

Dio createRainDio() => Dio(
  BaseOptions(connectTimeout: rainHttpTimeout, receiveTimeout: rainHttpTimeout),
);
