import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mpm/utils/AppDrawer.dart';
import 'package:mpm/utils/Session.dart';
import 'package:mpm/utils/color_helper.dart';
import 'package:mpm/utils/color_resources.dart';
import 'package:mpm/view/home_view.dart';
import 'package:mpm/view/SearchView.dart';
import 'package:mpm/view/notification_list_view.dart';
import 'package:mpm/view/samiti%20members/samiti_members_view.dart';
import 'package:mpm/utils/device_token_service.dart';
import 'package:mpm/view_model/controller/DeviceMapping/DeviceMappingController.dart';
import 'package:mpm/view_model/controller/notification/NotificationApiController.dart';
import 'package:mpm/view_model/controller/updateprofile/UdateProfileController.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  final UdateProfileController controller = Get.put(UdateProfileController());
  final NotificationApiController notificationController =
  Get.find<NotificationApiController>();
  final DeviceMappingController deviceMappingController =
  DeviceMappingController();

  /// Show confirmation dialog for deleting all notifications
  void _showDeleteAllConfirmation(BuildContext context, NotificationApiController notificationController) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete All Notifications'),
          content: const Text('Are you sure you want to delete all notifications? This action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                notificationController.deleteAllNotifications(); // Delete all notifications
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('Delete All'),
            ),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _initializeDashboard();
  }

  Future<void> _initializeDashboard() async {
    await getUserSessionData();
    await _registerDeviceMapping();
    await DeviceTokenService().forceUpdateToken();
    await notificationController.bindCurrentUser();
  }

  Future<void> getUserSessionData() async {
    final userData = await SessionManager.getSession();
    if (userData != null) {
      controller.memberId.value = userData.memberId ?? "";
      // Fetch user profile data when dashboard initializes
      await controller.getUserProfile();
    }
  }

  Future<void> _registerDeviceMapping() async {
    final userData = await SessionManager.getSession();
    if (userData != null && userData.memberId != null) {
      await deviceMappingController.registerDeviceMapping(userData.memberId!);
    }
  }

  final List<Widget> pages = [
    const HomeView(),
    const SearchView(),
    const SamitiMembersViewPage(),
    const NotificationListView(),
  ];

  final List<String> appBarTitles = [
    "Maheshwari Pragati Mandal",
    "Search Members",
    "Samiti Members",
    "Notification"
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(
          () => Scaffold(
        appBar: AppBar(
          backgroundColor:
          ColorHelperClass.getColorFromHex(ColorResources.logo_color),
          title: Text(
            appBarTitles[controller.currentIndex.value],
            style: TextStyle(
              color: Colors.white,
              fontSize: MediaQuery.of(context).size.width * 0.055,
              fontWeight: FontWeight.w500,
            ),
          ),
          iconTheme: const IconThemeData(color: Colors.white),
          actions: controller.currentIndex.value == 3 ? [
            // Refresh button
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: () => notificationController.forceSyncWithServer(),
              tooltip: 'Refresh notifications',
            ),
            // Clear all button
            Obx(() {
              if (notificationController.notificationList.isNotEmpty) {
                return IconButton(
                  icon: const Icon(Icons.clear_all, color: Colors.white),
                  onPressed: () => _showDeleteAllConfirmation(context, notificationController),
                  tooltip: 'Clear all notifications',
                );
              }
              return const SizedBox.shrink();
            }),
          ] : null,
        ),
        drawer: AppDrawer(),
        backgroundColor: Colors.grey[100],
        body: pages[controller.currentIndex.value],
        bottomNavigationBar: Obx(
              () => BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            showSelectedLabels: true,
            showUnselectedLabels: true,
            backgroundColor: Colors.white,
            selectedItemColor:
            ColorHelperClass.getColorFromHex(ColorResources.red_color),
            unselectedItemColor: Colors.grey,
            currentIndex: controller.currentIndex.value,
          onTap: (index) {
            try {
              controller.changeTab(index);
              if (index == 3) {
                notificationController.bindCurrentUser();
              }
            } catch (e) {
              debugPrint('❌ Error in tab click: $e');
            }
          },
            items: [
              const BottomNavigationBarItem(
                  icon: Icon(Icons.home), label: "Home"),
              const BottomNavigationBarItem(
                  icon: Icon(Icons.search), label: "Search"),
              const BottomNavigationBarItem(
                  icon: Icon(Icons.account_balance), label: "Samiti"),
              BottomNavigationBarItem(
                icon: Obx(() {
                  // Show only default notification count in bottom bar badge
                  final count =
                      Get.find<NotificationApiController>().unreadDefaultCount.value;
                  return Stack(
                    alignment: Alignment.topRight,
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(Icons.notifications),
                      if (count > 0)
                        Positioned(
                          right: -6,
                          top: -8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            constraints: const BoxConstraints(
                                minWidth: 20, minHeight: 20),
                            child: Center(
                              child: Text(
                                count > 99 ? '99+' : '$count',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                }),
                label: "Notification",
              ),
            ],
          ),
        ),
      ),
    );
  }
}
