import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:retropod/core/extensions/build_context_extensions.dart';
import 'package:retropod/core/extensions/go_router_extensions.dart';
import 'package:retropod/features/device/models/device_action.dart';
import 'package:retropod/features/device/services/device_buttons_service_provider.dart';

mixin CustomPageScreen<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  abstract final String routeName;
  abstract final List displayItems;
  late final PageController pageController;
  final double viewPortFraction = 1;
  final int initialPage = 0;
  double currentPage = 0;
  int selectedDisplayItem = 0;

  void onSelectPressed();

  void onSelectLongPress() {}

  Future<void> scrollForward() async {
    if (selectedDisplayItem < displayItems.length - 1) {
      await pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.ease,
      );
    }
  }

  Future<void> scrollBackward() async {
    if (selectedDisplayItem > 0) {
      await pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.ease,
      );
    }
  }

  void onMenuButtonPressed() {
    context.pop();
  }

  Future<void> seekForward() async {
    await scrollForward();
  }

  Future<void> seekBackward() async {
    await scrollBackward();
  }

  Future<void> rotateForward() async {
    await scrollForward();
  }

  Future<void> rotateBackward() async {
    await scrollBackward();
  }

  void seekForwardLongPress() {}

  void seekBackwardLongPress() {}

  void onLongPressEnd() {}

  Future<void> deviceControlHandler(_, DeviceAction? newState) async {
    if (newState == null || context.router.locationNamed != routeName) {
      return;
    }
    switch (newState) {
      case DeviceAction.menu:
        onMenuButtonPressed();
        break;
      case DeviceAction.select:
        onSelectPressed();
        break;
      case DeviceAction.selectLongPress:
        onSelectLongPress();
        break;
      case DeviceAction.rotateForward:
        await rotateForward();
        break;
      case DeviceAction.rotateBackward:
        await rotateBackward();
        break;
      case DeviceAction.seekForward:
        await seekForward();
        break;
      case DeviceAction.seekBackward:
        await seekBackward();
        break;
      case DeviceAction.seekForwardLongPress:
        seekForwardLongPress();
        break;
      case DeviceAction.seekBackwardLongPress:
        seekBackwardLongPress();
        break;
      case DeviceAction.playPause:
        break;
      case DeviceAction.longPressEnd:
        onLongPressEnd();
        break;
    }
  }

  /// Live scroll position. Safe to read from inside a builder that listens to
  /// [pageController] (used by Cover Flow so only the transforms update per
  /// frame, not the whole screen).
  double get livePage => pageController.hasClients
      ? (pageController.page ?? currentPage)
      : currentPage;

  void _updatePage() {
    currentPage = pageController.page ?? currentPage;
    final int newSelectedItem = currentPage.toInt();
    // Only rebuild the screen when the selected item actually changes
    // (title/artist labels), not on every scroll frame.
    if (newSelectedItem != selectedDisplayItem && mounted) {
      setState(() {
        selectedDisplayItem = newSelectedItem;
      });
    }
  }

  @override
  void initState() {
    pageController = PageController(
      initialPage: initialPage,
      viewportFraction: viewPortFraction,
      keepPage: false,
    );
    pageController.addListener(_updatePage);
    super.initState();
    ref.listenManual(deviceButtonsServiceProvider, deviceControlHandler);
  }

  @override
  void dispose() {
    pageController.removeListener(_updatePage);
    pageController.dispose();
    super.dispose();
  }
}
