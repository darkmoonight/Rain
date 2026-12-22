import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:rain/core/navigation/app_router.dart';

class NavigationHelper {
  static Future<T?>? toDownToUp<T>(
    BuildContext context,
    Widget Function() page,
  ) => context.pushRouteUp<T>(page());

  /// Pops a dialog or bottom sheet first, then the GoRouter route.
  static void back<T>(BuildContext context, {T? result}) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop(result);
      return;
    }
    final router = GoRouter.maybeOf(context);
    if (router != null && router.canPop()) {
      router.pop(result);
    }
  }

  static Future<T?>? showAppDialog<T>({
    required BuildContext context,
    required Widget child,
    bool barrierDismissible = true,
  }) => showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (context) => child,
  );
}
