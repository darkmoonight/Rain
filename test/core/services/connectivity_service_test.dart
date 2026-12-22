import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rain/core/services/connectivity_service.dart';

void main() {
  group('ConnectivityService', () {
    late ConnectivityService service;

    tearDown(() async {
      await service.dispose();
    });

    test('hasInternet reflects the latest probe', () async {
      service = ConnectivityService(internetChecker: () async => false);
      expect(await service.hasInternet(), isTrue);

      final controller = StreamController<List<ConnectivityResult>>();
      service = ConnectivityService(
        connectivityStreamFactory: () => controller.stream,
        internetChecker: () async => false,
      );
      service.setup();
      controller.add([ConnectivityResult.none]);
      await Future<void>.delayed(Duration.zero);
      expect(await service.hasInternet(), isFalse);
      await controller.close();
    });

    test('setup updates isOnline when connectivity stream changes', () async {
      final controller = StreamController<List<ConnectivityResult>>();
      service = ConnectivityService(
        connectivityStreamFactory: () => controller.stream,
        internetChecker: () async => true,
      );
      service.setup();

      controller.add([ConnectivityResult.wifi]);
      await Future<void>.delayed(Duration.zero);
      expect(await service.hasInternet(), isTrue);

      controller.add([ConnectivityResult.none]);
      await Future<void>.delayed(Duration.zero);
      expect(await service.hasInternet(), isFalse);

      await controller.close();
    });

    test('hasInternet probes again after a cached offline result', () async {
      final controller = StreamController<List<ConnectivityResult>>();
      var online = false;
      service = ConnectivityService(
        connectivityStreamFactory: () => controller.stream,
        internetChecker: () async => online,
      );
      service.setup();
      controller.add([ConnectivityResult.wifi]);
      await Future<void>.delayed(Duration.zero);
      expect(await service.hasInternet(), isFalse);

      online = true;
      expect(await service.hasInternet(), isTrue);
      await controller.close();
    });
  });
}
