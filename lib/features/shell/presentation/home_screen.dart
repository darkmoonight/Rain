import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/di/providers.dart';
import 'package:rain/features/weather/application/main_weather_notifier.dart';
import 'package:rain/features/cities/application/cities_notifier.dart';
import 'package:rain/core/utils/fire_and_forget.dart';
import 'package:rain/core/utils/show_snack_bar.dart';
import 'package:rain/core/utils/responsive_utils.dart';
import 'package:rain/i18n/tr.dart';
import 'package:rain/core/navigation/app_router.dart';
import 'package:rain/features/cities/presentation/view/place_list.dart';
import 'package:rain/features/cities/presentation/widgets/place_action.dart';
import 'package:rain/features/geolocation/presentation/geolocation_screen.dart';
import 'package:rain/features/map/presentation/map_screen.dart';
import 'package:rain/features/settings/presentation/view/settings.dart';
import 'package:rain/features/shell/presentation/widgets/home_shell_app_bar_title.dart';
import 'package:rain/features/shell/presentation/widgets/home_weather_tab_search_field.dart';
import 'package:rain/features/weather/presentation/main_weather_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  int tabIndex = 0;
  bool visible = false;
  bool _hasGeoPlace = false;
  final _focusNode = FocusNode();
  late TabController tabController;
  final _controller = TextEditingController();
  Timer? _persistentNotificationTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    fireAndForget(_initData(), 'HomeScreen._initData');
    _setupTabController(pageCount: ref.read(settingsProvider).hideMap ? 3 : 4);
    fireAndForget(_checkGeoPlace(), 'HomeScreen._checkGeoPlace');
    _syncPersistentNotificationTimer();
  }

  void _syncTabControllerLength(int pageCount) {
    if (tabController.length == pageCount) return;
    final oldPageCount = tabController.length;
    final previousIndex = tabIndex;
    tabController.dispose();
    _syncTabIndexAfterPageCountChange(oldPageCount, pageCount);
    _setupTabController(pageCount: pageCount);
    if (tabIndex != previousIndex && mounted) {
      setState(() {});
    }
  }

  void _syncPersistentNotificationTimer() {
    if (!Platform.isAndroid) return;
    final enabled = ref.read(settingsProvider).persistentNotification;
    if (!enabled) {
      _persistentNotificationTimer?.cancel();
      _persistentNotificationTimer = null;
      return;
    }
    if (_persistentNotificationTimer != null) return;
    _persistentNotificationTimer = Timer.periodic(
      AppConstants.persistentNotificationInterval,
      (_) {
        if (!mounted) return;
        if (!ref.read(settingsProvider).persistentNotification) return;
        fireAndForget(
          ref
              .read(mainWeatherNotifierProvider.notifier)
              .refreshPersistentNotification(),
          'HomeScreen.persistentNotification',
        );
      },
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (!mounted) return;
      fireAndForget(
        ref.read(citiesNotifierProvider.notifier).refreshIfStale(),
        'HomeScreen.refreshCities',
      );
      fireAndForget(
        ref.read(mainWeatherNotifierProvider.notifier).onAppResumed(),
        'HomeScreen.resume',
      );
    }
  }

  void _syncTabIndexAfterPageCountChange(int oldPageCount, int newPageCount) {
    if (newPageCount < oldPageCount) {
      if (tabIndex >= newPageCount) {
        tabIndex = newPageCount - 1;
      }
    } else if (newPageCount > oldPageCount &&
        tabIndex == 2 &&
        oldPageCount == 3) {
      tabIndex = 3;
    }
    tabIndex = tabIndex.clamp(0, newPageCount - 1);
  }

  void _setupTabController({required int pageCount}) {
    tabController = TabController(
      initialIndex: tabIndex.clamp(0, pageCount - 1),
      length: pageCount,
      vsync: this,
    );
    tabController.addListener(() {
      if (tabController.index != tabIndex) {
        setState(() => tabIndex = tabController.index);
      }
    });
  }

  Future<void> _initData() async {
    await ref.read(citiesNotifierProvider.notifier).refreshIfStale();
  }

  Future<void> _checkGeoPlace() async {
    final hasCache = await ref
        .read(mainWeatherNotifierProvider.notifier)
        .hasLocationCache();
    if (mounted) setState(() => _hasGeoPlace = hasCache);
  }

  void _closeSearch() {
    setState(() {
      visible = false;
      _controller.clear();
      _focusNode.unfocus();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _persistentNotificationTimer?.cancel();
    tabController.dispose();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  List<Widget> _pages(bool hideMap) => [
    const MainWeatherScreen(),
    const PlaceList(),
    if (!hideMap) const MapPage(),
    const SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final shellSettings = ref.watch(
      settingsProvider.select(
        (s) => (hideMap: s.hideMap, location: s.location),
      ),
    );
    final weatherAppBar = ref.watch(
      mainWeatherNotifierProvider.select(homeShellWeatherAppBarData),
    );
    final pages = _pages(shellSettings.hideMap);

    // Listeners run before rebuild, so the controller length matches pages.
    ref.listen(
      settingsProvider.select((s) => s.hideMap),
      (previous, next) => _syncTabControllerLength(next ? 3 : 4),
    );
    ref.listen(
      settingsProvider.select((s) => s.persistentNotification),
      (_, _) => _syncPersistentNotificationTimer(),
    );
    ref.listen(mainWeatherNotifierProvider, (previous, next) {
      if (next.userMessage != null &&
          next.userMessageId != previous?.userMessageId) {
        final message = next.userMessage!;
        showSnackBar(message.key.tr, isError: message.isError);
        ref.read(mainWeatherNotifierProvider.notifier).clearUserMessage();
      }
    });

    final useRail = ResponsiveUtils.preferNavigationRail(context);
    final tabBody = SafeArea(
      child: TabBarView(controller: tabController, children: pages),
    );

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: tabIndex == 0
            ? IconButton(
                onPressed: () => context.pushRouteUp(
                  const SelectGeolocation(isStart: false),
                ),
                icon: const Icon(IconsaxPlusLinear.global_search, size: 18),
              )
            : null,
        title: HomeShellAppBarTitle(
          tabIndex: tabIndex,
          hideMap: shellSettings.hideMap,
          settingsLocationEnabled: shellSettings.location,
          hasGeoPlace: _hasGeoPlace,
          weatherIsLoading: weatherAppBar.isLoading,
          weatherCity: weatherAppBar.city,
          weatherDistrict: weatherAppBar.district,
          searchVisible: visible,
          searchField: HomeWeatherTabSearchField(
            controller: _controller,
            focusNode: _focusNode,
            onClose: _closeSearch,
          ),
        ),
        actions: tabIndex == 0 ? [_buildSearchButton()] : null,
      ),
      body: useRail
          ? Row(
              children: [
                SizedBox(
                  width: ResponsiveUtils.navigationRailWidth,
                  child: NavigationRail(
                    selectedIndex: tabIndex,
                    onDestinationSelected: (index) {
                      setState(() => tabIndex = index);
                      tabController.animateTo(index);
                    },
                    labelType: NavigationRailLabelType.none,
                    destinations: _railDestinations(shellSettings.hideMap),
                  ),
                ),
                const VerticalDivider(width: 1, thickness: 1),
                Expanded(child: tabBody),
              ],
            )
          : tabBody,
      bottomNavigationBar: useRail
          ? null
          : NavigationBar(
              onDestinationSelected: (index) {
                setState(() => tabIndex = index);
                tabController.animateTo(index);
              },
              selectedIndex: tabIndex,
              destinations: _barDestinations(shellSettings.hideMap),
            ),
      floatingActionButton: tabIndex == 1
          ? FloatingActionButton(
              onPressed: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                enableDrag: false,
                builder: (_) => const PlaceAction(edit: false),
              ),
              child: const Icon(IconsaxPlusLinear.add),
            )
          : null,
    );
  }

  List<NavigationDestination> _barDestinations(bool hideMap) => [
    NavigationDestination(
      icon: const Icon(IconsaxPlusLinear.cloud_sunny),
      selectedIcon: const Icon(IconsaxPlusBold.cloud_sunny),
      label: 'name'.tr,
    ),
    NavigationDestination(
      icon: const Icon(IconsaxPlusLinear.buildings),
      selectedIcon: const Icon(IconsaxPlusBold.buildings),
      label: 'cities'.tr,
    ),
    if (!hideMap)
      NavigationDestination(
        icon: const Icon(IconsaxPlusLinear.map),
        selectedIcon: const Icon(IconsaxPlusBold.map),
        label: 'map'.tr,
      ),
    NavigationDestination(
      icon: const Icon(IconsaxPlusLinear.category),
      selectedIcon: const Icon(IconsaxPlusBold.category),
      label: 'settings_full'.tr,
    ),
  ];

  List<NavigationRailDestination> _railDestinations(bool hideMap) => [
    NavigationRailDestination(
      icon: const Icon(IconsaxPlusLinear.cloud_sunny),
      selectedIcon: const Icon(IconsaxPlusBold.cloud_sunny),
      label: Text('name'.tr),
    ),
    NavigationRailDestination(
      icon: const Icon(IconsaxPlusLinear.buildings),
      selectedIcon: const Icon(IconsaxPlusBold.buildings),
      label: Text('cities'.tr),
    ),
    if (!hideMap)
      NavigationRailDestination(
        icon: const Icon(IconsaxPlusLinear.map),
        selectedIcon: const Icon(IconsaxPlusBold.map),
        label: Text('map'.tr),
      ),
    NavigationRailDestination(
      icon: const Icon(IconsaxPlusLinear.category),
      selectedIcon: const Icon(IconsaxPlusBold.category),
      label: Text('settings_full'.tr),
    ),
  ];

  Widget _buildSearchButton() => IconButton(
    onPressed: () => setState(() {
      if (visible) {
        _controller.clear();
        _focusNode.unfocus();
      }
      visible = !visible;
    }),
    icon: Icon(
      visible
          ? IconsaxPlusLinear.close_circle
          : IconsaxPlusLinear.search_normal_1,
      size: 18,
    ),
  );
}
