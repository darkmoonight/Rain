import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/data/datasources/librewxr_remote_datasource.dart';
import 'package:rain/data/mappers/librewxr_mapper.dart';
import 'package:rain/domain/entities/radar.dart';

void main() {
  group('LibreWxrWeatherMaps.fromJson', () {
    test('parses host, past, nowcast, schemes, and satellite', () {
      final maps = radarMapsFromJson({
        'host': 'https://tile.librewxr.net/',
        'radar': {
          'past': [
            {'time': 1000, 'path': '/v2/radar/1000'},
            {'time': 2000, 'path': '/v2/radar/2000'},
          ],
          'nowcast': [
            {'time': 3000, 'path': '/v2/radar/3000'},
          ],
          'colorSchemes': [
            {'id': 2, 'name': 'Universal Blue'},
            {'id': 7, 'name': 'Rainbow'},
          ],
        },
        'satellite': {
          'infrared': [
            {'time': 4000, 'path': '/v2/satellite/4000'},
          ],
        },
      });

      expect(maps.host, 'https://tile.librewxr.net');
      expect(maps.past, hasLength(2));
      expect(maps.nowcast, hasLength(1));
      expect(maps.timeline, hasLength(3));
      expect(maps.defaultFrameIndex, 1);
      expect(maps.colorSchemes, hasLength(2));
      expect(maps.colorSchemes.first.id, 2);
      expect(maps.satelliteInfrared, hasLength(1));
      expect(maps.satelliteInfrared.first.path, '/v2/satellite/4000');
    });

    test('defaults to empty frames when radar is missing', () {
      final maps = radarMapsFromJson({'host': 'https://example.com'});
      expect(maps.host, AppConstants.libreWxrDefaultTileHost);
      expect(maps.past, isEmpty);
      expect(maps.nowcast, isEmpty);
      expect(maps.colorSchemes, isEmpty);
      expect(maps.satelliteInfrared, isEmpty);
      expect(maps.defaultFrameIndex, 0);
    });

    test('rejects unsafe host and frame paths', () {
      final maps = radarMapsFromJson({
        'host': 'https://evil.example',
        'radar': {
          'past': [
            {'time': 1, 'path': '/v2/radar/1'},
            {'time': 2, 'path': '/v2/../secret'},
            {'time': '3', 'path': '/v2/radar/3'},
          ],
        },
      });
      expect(maps.host, AppConstants.libreWxrDefaultTileHost);
      expect(maps.past, hasLength(1));
      expect(maps.past.single.path, '/v2/radar/1');
    });
  });

  group('LibreWxrAlertFeature', () {
    test('parses GeoJSON FeatureCollection polygons', () {
      final alerts = radarAlertsFromGeoJson({
        'type': 'FeatureCollection',
        'features': [
          {
            'type': 'Feature',
            'properties': {
              'title': 'Icing Advisory issued today by NWS',
              'severity': 'Moderate',
              'description': 'Ice on roads',
              'expires': 2000,
              'uri': 'https://example.com/alert',
              'regions': ['Moscow; Nearby'],
            },
            'geometry': {
              'type': 'Polygon',
              'coordinates': [
                [
                  [37.0, 55.0],
                  [37.1, 55.0],
                  [37.1, 55.1],
                  [37.0, 55.0],
                ],
              ],
            },
          },
          {
            'type': 'Feature',
            'properties': {'title': 'Too small'},
            'geometry': {
              'type': 'Polygon',
              'coordinates': [
                [
                  [1.0, 2.0],
                  [1.1, 2.0],
                ],
              ],
            },
          },
        ],
      });

      expect(alerts, hasLength(1));
      expect(alerts.first.shortTitle, 'Icing Advisory');
      expect(alerts.first.severity, 'Moderate');
      expect(alerts.first.regions, ['Moscow; Nearby']);
      expect(alerts.first.hazardTags, contains('Winter'));
      expect(alerts.first.hasOpenableUri, isTrue);
      expect(alerts.first.ring, hasLength(4));
      expect(alerts.first.uri, 'https://example.com/alert');
    });

    test('expands MultiPolygon into one alert per outer ring', () {
      final alerts = radarAlertsFromGeoJson({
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
              'type': 'MultiPolygon',
              'coordinates': [
                [
                  [
                    [10.0, 20.0],
                    [11.0, 20.0],
                    [11.0, 21.0],
                    [10.0, 20.0],
                  ],
                ],
                [
                  [
                    [30.0, 40.0],
                    [31.0, 40.0],
                    [31.0, 41.0],
                    [30.0, 40.0],
                  ],
                ],
              ],
            },
          },
        ],
      });

      expect(alerts, hasLength(2));
      expect(alerts.first.ring.first, [10.0, 20.0]);
      expect(alerts.last.ring.first, [30.0, 40.0]);
    });

    test('infers marine hazard and expected status', () {
      final alert = LibreWxrAlertFeature(
        title:
            'Small Craft Advisory issued December 18 at 2:46AM AST '
            'until December 20 at 12:00AM AST by NWS San Juan PR',
        severity: 'Minor',
        description: '* WHAT...Seas 6 to 9 ft.',
        expires: 4102444800, // far future
        ring: [
          [0, 0],
          [1, 0],
          [1, 1],
          [0, 0],
        ],
      );
      expect(alert.shortTitle, 'Small Craft Advisory');
      expect(alert.hazardTags, ['Marine']);
      expect(alert.statusAt(), LibreWxrAlertStatus.expected);
      expect(alert.hasOpenableUri, isFalse);
    });
  });

  group('LibreWxrLightningStrike / LibreWxrStormCell', () {
    test('parses lightning GeoJSON points', () {
      final strikes = radarLightningFromGeoJson({
        'type': 'FeatureCollection',
        'features': [
          {
            'type': 'Feature',
            'properties': {
              'utc': 1700000000,
              'energy': 12.5,
              'satellite': 'goes19',
            },
            'geometry': {
              'type': 'Point',
              'coordinates': [-95.1, 29.7],
            },
          },
        ],
      });
      expect(strikes, hasLength(1));
      expect(strikes.first.lon, closeTo(-95.1, 0.001));
      expect(strikes.first.lat, closeTo(29.7, 0.001));
      expect(strikes.first.energy, 12.5);
      expect(strikes.first.satellite, 'goes19');
    });

    test('parses storm-cell GeoJSON points', () {
      final cells = radarStormCellsFromGeoJson({
        'type': 'FeatureCollection',
        'features': [
          {
            'type': 'Feature',
            'properties': {
              'max_dbz': 55.5,
              'motion_speed_kmh': 40.0,
              'region': 'MRMS',
            },
            'geometry': {
              'type': 'Point',
              'coordinates': [-90.0, 35.0],
            },
          },
        ],
      });
      expect(cells, hasLength(1));
      expect(cells.first.maxDbz, 55.5);
      expect(cells.first.region, 'MRMS');
    });
  });

  group('LibreWxrRemoteDatasource URL helpers', () {
    test('builds RainViewer-compatible tile URL', () {
      const frame = LibreWxrRadarFrame(time: 2000, path: '/v2/radar/2000');
      final url = LibreWxrRemoteDatasource.tileUrlTemplate(
        host: 'https://tile.librewxr.net/',
        frame: frame,
      );
      expect(
        url,
        'https://tile.librewxr.net/v2/radar/2000/'
        '${AppConstants.libreWxrRadarTileSize}/{z}/{x}/{y}/'
        '${AppConstants.libreWxrRadarColorSchemeId}/1_1.'
        '${AppConstants.libreWxrRadarTileExt}',
      );
    });

    test('appends overlay query params without encoding placeholders', () {
      const frame = LibreWxrRadarFrame(time: 1, path: 'v2/radar/1');
      final url = LibreWxrRemoteDatasource.tileUrlTemplate(
        host: 'https://tile.librewxr.net',
        frame: frame,
        colorSchemeId: 2,
        tileSize: 512,
        ext: 'webp',
        smooth: true,
        snow: false,
        arrows: 'light',
        cells: 'dark',
        lightning: 'bolts',
      );
      expect(
        url,
        'https://tile.librewxr.net/v2/radar/1/512/{z}/{x}/{y}/2/1_0.webp'
        '?arrows=light&cells=dark&lightning=bolts',
      );
    });

    test('builds satellite tile URL', () {
      const frame = LibreWxrRadarFrame(time: 4000, path: '/v2/satellite/4000');
      final url = LibreWxrRemoteDatasource.satelliteUrlTemplate(
        host: 'https://api.librewxr.net/',
        frame: frame,
      );
      expect(
        url,
        'https://api.librewxr.net/v2/satellite/4000/256/{z}/{x}/{y}/0/0_0.'
        '${AppConstants.libreWxrRadarTileExt}',
      );
    });

    test('builds coverage tile URL as PNG', () {
      final url = LibreWxrRemoteDatasource.coverageUrlTemplate(
        host: 'https://tile.librewxr.net/',
        tileSize: 512,
      );
      expect(
        url,
        'https://tile.librewxr.net/v2/coverage/0/512/{z}/{x}/{y}/0/0_0.png',
      );
    });
  });
}
