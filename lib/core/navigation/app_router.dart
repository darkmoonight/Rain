import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/navigation/app_routes.dart';
import 'package:rain/core/navigation/route_transitions.dart';
import 'package:rain/core/utils/location_label.dart';
import 'package:rain/features/geolocation/presentation/geolocation_screen.dart';
import 'package:rain/features/onboarding/presentation/onboarding_screen.dart';
import 'package:rain/features/shell/presentation/home_screen.dart';
import 'package:rain/domain/entities/entities.dart';

void refreshAppRouter(WidgetRef ref) {
  ref.read(_routerRefreshProvider).value++;
}

void refreshAppRouterFromRef(Ref ref) {
  ref.read(_routerRefreshProvider).value++;
}

final _routerRefreshProvider = Provider<ValueNotifier<int>>((ref) {
  final notifier = ValueNotifier(0);
  ref.onDispose(notifier.dispose);
  ref.listen(settingsProvider.select((s) => s.onboard), (_, _) {
    notifier.value++;
  });
  ref.listen(locationCacheProvider, (_, _) => notifier.value++);
  return notifier;
});

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ref.watch(_routerRefreshProvider);

  return GoRouter(
    refreshListenable: refresh,
    initialLocation: AppRoutes.home,
    redirect: (context, state) async {
      final container = ProviderScope.containerOf(context);
      final settings = container.read(settingsProvider);
      final location = container.read(locationCacheProvider);
      final path = state.uri.hasQuery
          ? '${state.uri.path}?${state.uri.query}'
          : state.uri.path;
      return resolveAppRedirect(settings, location, path);
    },
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnBoarding(),
      ),
      GoRoute(
        path: AppRoutes.geolocation,
        builder: (context, state) {
          final isStart = state.uri.queryParameters['start'] == 'true';
          return SelectGeolocation(isStart: isStart);
        },
      ),
    ],
  );
});

String? resolveAppRedirect(
  AppSettings settings,
  GeoPlace location,
  String path,
) {
  final uri = Uri.parse(path);
  if (!settings.onboard) {
    return uri.path == AppRoutes.onboarding ? null : AppRoutes.onboarding;
  }
  final needsLocation = !hasResolvedLocation(location);
  if (needsLocation) {
    return uri.path.startsWith(AppRoutes.geolocation)
        ? null
        : AppRoutes.geolocationStart;
  }
  if (uri.path == AppRoutes.onboarding ||
      (uri.path.startsWith(AppRoutes.geolocation) &&
          uri.queryParameters['start'] == 'true')) {
    return AppRoutes.home;
  }
  return null;
}

extension GoRouterNavigation on BuildContext {
  Future<T?> pushRouteUp<T>(Widget page) =>
      Navigator.of(this)
          .push<T>(slideRoute<T>(child: page, begin: const Offset(0, 1)));
}
