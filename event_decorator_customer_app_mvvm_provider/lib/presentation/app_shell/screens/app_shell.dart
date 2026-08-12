import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/network/api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../viewmodels/app_shell_viewmodel.dart';
import '../../home/screens/home_screen.dart';
import '../../packages/screens/packages_screen.dart';
import '../../gallery/screens/gallery_screen.dart';
import '../../bookings/screens/bookings_screen.dart';
import '../../chat/screens/chat_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../custom_requests/screens/custom_requests_screen.dart';
import '../../favorites/screens/favorites_screen.dart';
import '../../reviews/screens/reviews_screen.dart';

class AppShell extends StatefulWidget {
  final VoidCallback onLogout;
  const AppShell({super.key, required this.onLogout});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Consumer<AppShellViewModel>(
      builder: (ctx, vm, _) {
        return Scaffold(
          key: scaffoldKey,
          backgroundColor: AppColors.background,
          body: Stack(
            children: [
              //  CURRENT PAGE
              _buildPage(ctx, vm.currentIndex, vm.showToast),

              //  TOAST OVERLAY
              if (vm.toastMsg != null)
                Positioned(
                  bottom: 24,
                  left: 20,
                  right: 20,
                  child: _Toast(message: vm.toastMsg!, isError: vm.toastError),
                ),
            ],
          ),

          //  DRAWER
          drawer: _buildDrawer(ctx, vm),

          //  BOTTOM NAV
          bottomNavigationBar:
              (vm.currentIndex == 5 ||
                  vm.currentIndex == 7 ||
                  vm.currentIndex == 8 ||
                  (vm.currentIndex == 4 && vm.chatFullScreen))
              ? null
              : _BottomNav(currentIndex: vm.currentIndex, onTap: vm.navigateTo),
        );
      },
    );
  }

  //  BUILD PAGE
  Widget _buildPage(
    BuildContext context,
    int index,
    void Function(String msg, {bool error}) showToast,
  ) {
    switch (index) {
      case 0:
        return HomeScreen(
          key: const ValueKey(0),
          showToast: showToast,
          scaffoldKey: scaffoldKey,
        );
      case 1:
        return PackagesScreen(key: const ValueKey(1), showToast: showToast);
      case 2:
        return GalleryScreen(key: const ValueKey(2), showToast: showToast);
      case 3:
        return BookingsScreen(key: const ValueKey(3), showToast: showToast);
      case 4:
        return Consumer<AppShellViewModel>(
          builder: (ctx, vm, _) => ChatScreen(
            key: const ValueKey(4),
            showToast: showToast,
            isFullScreen: vm.chatFullScreen,
            onToggleFullScreen: () => vm.toggleChatFullScreen(),
          ),
        );
      case 5:
        return ProfileScreen(
          key: const ValueKey(5),
          showToast: showToast,
          onLogout: () async {
            final vm = context.read<AppShellViewModel>();
            await vm.logout();
            if (mounted) widget.onLogout();
          },
          onBackToHome: () => context.read<AppShellViewModel>().navigateTo(0),
        );
      case 6:
        return CustomRequestsScreen(
          key: const ValueKey(6),
          showToast: showToast,
        );
      case 7:
        return FavoritesScreen(
          key: const ValueKey(7),
          showToast: showToast,
          onBackToHome: () => context.read<AppShellViewModel>().navigateTo(0),
        );
      case 8:
        return ReviewsScreen(
          key: const ValueKey(8),
          showToast: showToast,
          onBackToHome: () => context.read<AppShellViewModel>().navigateTo(0),
        );
      default:
        return const Scaffold(body: Center(child: Text("Unknown page")));
    }
  }

  //  BUILD DRAWER
  Widget _buildDrawer(BuildContext context, AppShellViewModel vm) {
    return Drawer(
      backgroundColor: AppColors.surface,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          //  HEADER
          Container(
            padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.primaryDark],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                  child: customerUser?["avatarUrl"] != null
                      ? CircleAvatar(
                          backgroundImage: NetworkImage(
                            customerUser!["avatarUrl"],
                          ),
                          radius: 28,
                        )
                      : const CircleAvatar(
                          radius: 28,
                          backgroundColor: Colors.white24,
                          child: Icon(Icons.person, color: Colors.white),
                        ),
                ),
                const SizedBox(height: 12),
                Text(
                  customerUser?["name"] ?? "Customer",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  customerUser?["email"] ?? "",
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          //  MENU ITEMS
          _drawerItem(
            context,
            icon: Icons.home_outlined,
            selectedIcon: Icons.home,
            label: "Home",
            selected: vm.currentIndex == 0,
            onTap: () {
              vm.navigateTo(0);
              Navigator.pop(context);
            },
          ),
          _drawerItem(
            context,
            icon: Icons.shopping_bag_outlined,
            selectedIcon: Icons.shopping_bag,
            label: "Packages",
            selected: vm.currentIndex == 1,
            onTap: () {
              vm.navigateTo(1);
              Navigator.pop(context);
            },
          ),
          _drawerItem(
            context,
            icon: Icons.image_outlined,
            selectedIcon: Icons.image,
            label: "Gallery",
            selected: vm.currentIndex == 2,
            onTap: () {
              vm.navigateTo(2);
              Navigator.pop(context);
            },
          ),
          _drawerItem(
            context,
            icon: Icons.calendar_today_outlined,
            selectedIcon: Icons.calendar_today,
            label: "My Bookings",
            selected: vm.currentIndex == 3,
            onTap: () {
              vm.navigateTo(3);
              Navigator.pop(context);
            },
          ),
          _drawerItem(
            context,
            icon: Icons.chat_bubble_outline,
            selectedIcon: Icons.chat_bubble,
            label: "Chat",
            selected: vm.currentIndex == 4,
            onTap: () {
              vm.navigateTo(4);
              Navigator.pop(context);
            },
          ),
          _drawerItem(
            context,
            icon: Icons.request_quote_outlined,
            selectedIcon: Icons.request_quote,
            label: "Custom Requests",
            selected: vm.currentIndex == 6,
            onTap: () {
              vm.navigateTo(6);
              Navigator.pop(context);
            },
          ),
          _drawerItem(
            context,
            icon: Icons.favorite_outline,
            selectedIcon: Icons.favorite,
            label: "Favorites",
            selected: vm.currentIndex == 7,
            onTap: () {
              vm.navigateTo(7);
              Navigator.pop(context);
            },
          ),
          _drawerItem(
            context,
            icon: Icons.star_outline,
            selectedIcon: Icons.star,
            label: "Reviews",
            selected: vm.currentIndex == 8,
            onTap: () {
              vm.navigateTo(8);
              Navigator.pop(context);
            },
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8, horizontal: 20),
            child: Divider(color: AppColors.divider, height: 1),
          ),

          //  PROFILE & LOGOUT
          _drawerItem(
            context,
            icon: Icons.person_outline,
            selectedIcon: Icons.person,
            label: "Profile",
            selected: vm.currentIndex == 5,
            onTap: () {
              vm.navigateTo(5);
              Navigator.pop(context);
            },
          ),
          _drawerItem(
            context,
            icon: Icons.logout,
            selectedIcon: Icons.logout,
            label: "Logout",
            selected: false,
            iconColor: AppColors.error,
            labelColor: AppColors.error,
            onTap: () async {
              Navigator.pop(context);
              await vm.logout();
              if (mounted) widget.onLogout();
            },
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _drawerItem(
    BuildContext context, {
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
    Color? iconColor,
    Color? labelColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Material(
        color: selected ? AppColors.primaryLight : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Icon(
                  selected ? selectedIcon : icon,
                  size: 21,
                  color:
                      iconColor ??
                      (selected ? AppColors.primary : AppColors.textSecondary),
                ),
                const SizedBox(width: 14),
                Text(
                  label,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color:
                        labelColor ??
                        (selected ? AppColors.primary : AppColors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

//  TOAST
class _Toast extends StatelessWidget {
  final String message;
  final bool isError;
  const _Toast({required this.message, required this.isError});

  @override
  Widget build(BuildContext context) {
    final color = isError ? AppColors.error : AppColors.success;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primaryDark,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.check_circle_outline,
            color: color == AppColors.error
                ? const Color(0xFFEF9A9A)
                : AppColors.accent,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

//  BOTTOM NAV
class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const _BottomNav({required this.currentIndex, required this.onTap});

  static const _items = [
    (
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      label: "Home",
      pageIndex: 0,
    ),
    (
      icon: Icons.shopping_bag_outlined,
      selectedIcon: Icons.shopping_bag,
      label: "Packages",
      pageIndex: 1,
    ),
    (
      icon: Icons.request_quote_outlined,
      selectedIcon: Icons.request_quote,
      label: "Custom",
      pageIndex: 6,
    ),
    (
      icon: Icons.calendar_today_outlined,
      selectedIcon: Icons.calendar_today,
      label: "Bookings",
      pageIndex: 3,
    ),
    (
      icon: Icons.chat_bubble_outline,
      selectedIcon: Icons.chat_bubble,
      label: "Chat",
      pageIndex: 4,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(top: BorderSide(color: AppColors.divider)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 60,
          child: Row(
            children: List.generate(_items.length, (i) {
              final item = _items[i];
              final selected = currentIndex == item.pageIndex;
              return Expanded(
                child: InkWell(
                  onTap: () => onTap(item.pageIndex),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        selected ? item.selectedIcon : item.icon,
                        size: 22,
                        color: selected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: selected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
