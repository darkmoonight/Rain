import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/data/datasources/librewxr_remote_datasource.dart';
import 'package:rain/data/repositories/librewxr_radar_repository.dart';
import 'package:rain/domain/entities/radar.dart';

import '../../helpers/fake_path_provider.dart';

class _JsonAdapter implements HttpClientAdapter {
  _JsonAdapter(this._handler);

  final Future<ResponseBody> Function(RequestOptions options) _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => _handler(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonBody(Object json) => ResponseBody.fromString(
  jsonEncode(json),
  200,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(installFakePathProvider);

  LibreWxrRadarRepository repoWith(
    Future<ResponseBody> Function(RequestOptions options) handler,
  ) {
    final dio = Dio()..httpClientAdapter = _JsonAdapter(handler);
    return LibreWxrRadarRepository(LibreWxrRemoteDatasource(dio: dio));
  }

  test(
    'fetchMaps parses catalog JSON from the weather-maps endpoint',
    () async {
      final repo = repoWith((options) async {
        expect(options.uri.toString(), AppConstants.libreWxrWeatherMapsUrl);
        return _jsonBody({
          'host': 'https://tile.librewxr.net',
          'radar': {
            'past': [
              {'time': 1000, 'path': '/v2/radar/1000'},
            ],
            'nowcast': [
              {'time': 2000, 'path': '/v2/radar/2000'},
            ],
            'colorSchemes': [
              {'id': 2, 'name': 'Universal Blue'},
            ],
          },
        });
      });

      final maps = await repo.fetchMaps();
      expect(maps.host, 'https://tile.librewxr.net');
      expect(maps.timeline, hasLength(2));
      expect(maps.colorSchemes.single.id, 2);
    },
  );

  test('fetchAlerts maps GeoJSON features for a bbox', () async {
    final repo = repoWith((options) async {
      expect(options.uri.path, contains('/v2/alerts'));
      expect(options.uri.queryParameters['bbox'], isNotEmpty);
      return _jsonBody({
        'type': 'FeatureCollection',
        'features': [
          {
            'type': 'Feature',
            'properties': {
              'title': 'Flood Warning',
              'severity': 'Severe',
              'description': 'Flooding',
            },
            'geometry': {
              'type': 'Polygon',
              'coordinates': [
                [
                  [10.0, 20.0],
                  [11.0, 20.0],
                  [11.0, 21.0],
                  [10.0, 20.0],
                ],
              ],
            },
          },
        ],
      });
    });

    final alerts = await repo.fetchAlerts((
      west: 10,
      south: 20,
      east: 11,
      north: 21,
    ));
    expect(alerts, hasLength(1));
    expect(alerts.single.severity, 'Severe');
  });

  test('cancelled bbox requests throw RadarRequestCancelled', () async {
    final repo = repoWith((options) async {
      final token = options.cancelToken;
      token?.cancel('test');
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.cancel,
        error: 'test',
      );
    });
    final cancel = RadarCancelToken()..cancel('test');

    await expectLater(
      repo.fetchLightning((
        west: 0,
        south: 0,
        east: 1,
        north: 1,
      ), cancel: cancel),
      throwsA(isA<RadarRequestCancelled>()),
    );
  });

  test('tile URL helpers keep XYZ placeholders unencoded', () {
    final repo = LibreWxrRadarRepository(LibreWxrRemoteDatasource(dio: Dio()));
    const frame = LibreWxrRadarFrame(time: 2000, path: '/v2/radar/2000');

    expect(
      repo.radarTileUrl(host: 'https://tile.librewxr.net/', frame: frame),
      contains(
        '/v2/radar/2000/${AppConstants.libreWxrRadarTileSize}/{z}/{x}/{y}/',
      ),
    );
    expect(
      repo.satelliteTileUrl(
        host: 'https://tile.librewxr.net',
        frame: const LibreWxrRadarFrame(time: 4000, path: '/v2/satellite/4000'),
      ),
      contains('/v2/satellite/4000/'),
    );
    expect(
      repo.coverageTileUrl(host: 'https://tile.librewxr.net/'),
      contains('/v2/coverage/0/'),
    );
  });
}
