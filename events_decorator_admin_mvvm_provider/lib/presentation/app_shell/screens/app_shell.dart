import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../viewmodels/app_shell_viewmodel.dart';
import '../../dashboard/screens/dashboard_screen.dart';
import '../../company/screens/company_screen.dart';
import '../../packages/screens/packages_screen.dart';
import '../../gallery/screens/gallery_screen.dart';
import '../../bookings/screens/bookings_screen.dart';
import '../../custom_requests/screens/custom_requests_screen.dart';
import '../../reviews/screens/reviews_screen.dart';
import '../../chat/screens/chat_screen.dart';
import '../../analytics/screens/analytics_screen.dart';

const List<Map<String, dynamic>> kNavItems = [
  {
    "key": "dashboard",
    "label": "Dashboard",
    "icon": Icons.dashboard_outlined,
    "selectedIcon": Icons.dashboard,
  },
  {
    "key": "company",
    "label": "Company Profile",
    "icon": Icons.storefront_outlined,
    "selectedIcon": Icons.storefront,
  },
  {
    "key": "packages",
    "label": "Packages",
    "icon": Icons.shopping_bag_outlined,
    "selectedIcon": Icons.shopping_bag,
  },
  {
    "key": "gallery",
    "label": "Gallery",
    "icon": Icons.image_outlined,
    "selectedIcon": Icons.image,
  },
  {
    "key": "bookings",
    "label": "Bookings",
    "icon": Icons.calendar_today_outlined,
    "selectedIcon": Icons.calendar_today,
  },
  {
    "key": "customRequests",
    "label": "Custom Requests",
    "icon": Icons.request_quote_outlined,
    "selectedIcon": Icons.request_quote,
  },
  {
    "key": "reviews",
    "label": "Reviews",
    "icon": Icons.star_outline,
    "selectedIcon": Icons.star,
  },
  {
    "key": "chat",
    "label": "Chat",
    "icon": Icons.chat_bubble_outline,
    "selectedIcon": Icons.chat_bubble,
  },
  {
    "key": "analytics",
    "label": "Analytics",
    "icon": Icons.bar_chart_outlined,
    "selectedIcon": Icons.bar_chart,
  },
];

class AppShell extends StatelessWidget {
  final VoidCallback onLogout;
  const AppShell({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppShellViewModel(),
      child: _AppShellView(onLogout: onLogout),
    );
  }
}

class _AppShellView extends StatelessWidget {
  final VoidCallback onLogout;
  const _AppShellView({required this.onLogout});

  Widget _buildPage(AppShellViewModel vm) {
    switch (vm.activePage) {
      case "dashboard":
        return DashboardScreen(key: ValueKey(vm.activePage));
      case "company":
        return CompanyScreen(
          key: ValueKey(vm.activePage),
          showToast: vm.showToast,
        );
      case "packages":
        return PackagesScreen(
          key: ValueKey(vm.activePage),
          showToast: vm.showToast,
        );
      case "gallery":
        return GalleryScreen(
          key: ValueKey(vm.activePage),
          showToast: vm.showToast,
        );
      case "bookings":
        return BookingsScreen(
          key: ValueKey(vm.activePage),
          showToast: vm.showToast,
        );
      case "customRequests":
        return CustomRequestsScreen(
          key: ValueKey(vm.activePage),
          showToast: vm.showToast,
        );
      case "reviews":
        return ReviewsScreen(
          key: ValueKey(vm.activePage),
          showToast: vm.showToast,
        );
      case "chat":
        return ChatScreen(
          key: ValueKey(vm.activePage),
          showToast: vm.showToast,
        );
      case "analytics":
        return const AnalyticsScreen(key: ValueKey("analytics"));
      default:
        return _placeholder(vm.activePage);
    }
  }

  Widget _placeholder(String label) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Text("$label — coming soon", style: AppTextStyles.bodyMuted),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppShellViewModel>(
      builder: (ctx, vm, _) {
        return Scaffold(
          body: Stack(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  //  sidebar
                  Container(
                    width: 224,
                    color: AppColors.sidebarBg,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
                          child: Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: AppColors.accent,
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: const Icon(
                                  Icons.celebration_outlined,
                                  color: AppColors.primaryDark,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Text(
                                  "Event Decorator Admin",
                                  style: AppTextStyles.sidebarBrand,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Divider(
                          color: AppColors.sidebarDivider,
                          height: 1,
                        ),
                        Expanded(
                          child: ListView(
                            padding: const EdgeInsets.symmetric(
                              vertical: 10,
                              horizontal: 10,
                            ),
                            children: kNavItems.map((item) {
                              final active = vm.activePage == item["key"];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 3),
                                child: Material(
                                  color: active
                                      ? AppColors.sidebarItemActive
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(10),
                                    hoverColor: AppColors.sidebarItemHover,
                                    onTap: () =>
                                        vm.navigateTo(item["key"] as String),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 11,
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            active
                                                ? item["selectedIcon"]
                                                      as IconData
                                                : item["icon"] as IconData,
                                            size: 19,
                                            color: active
                                                ? AppColors.accent
                                                : AppColors.sidebarTextMuted,
                                          ),
                                          const SizedBox(width: 12),
                                          Text(
                                            item["label"] as String,
                                            style: active
                                                ? AppTextStyles
                                                      .sidebarItemActive
                                                : AppTextStyles.sidebarItem,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                await vm.logout();
                                onLogout();
                              },
                              icon: const Icon(Icons.logout, size: 17),
                              label: const Text("Logout"),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: BorderSide(
                                  color: Colors.white.withValues(alpha: 0.5),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 11,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  //  content
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      color: AppColors.background,
                      padding: const EdgeInsets.all(24),
                      child: SingleChildScrollView(child: _buildPage(vm)),
                    ),
                  ),
                ],
              ),
              //  toast
              if (vm.toastMsg != null)
                Positioned(
                  top: 20,
                  right: 20,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryDark,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.18),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          vm.toastError
                              ? Icons.error_outline
                              : Icons.check_circle_outline,
                          color: vm.toastError
                              ? const Color(0xFFEF9A9A)
                              : AppColors.accent,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          vm.toastMsg!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
