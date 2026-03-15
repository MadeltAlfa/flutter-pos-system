import 'package:flutter/material.dart';
import '../utils/app_styles.dart';
import '../utils/responsive.dart';

class SideMenuItem {
  final IconData icon;
  final String title;

  const SideMenuItem({required this.icon, required this.title});
}

class SideMenu extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemTapped;
  final GlobalKey<ScaffoldState> scaffoldKey;

  const SideMenu({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
    required this.scaffoldKey,
  });

  static const List<SideMenuItem> menuItems = [
    SideMenuItem(icon: Icons.dashboard_rounded, title: 'Dashboard'),
    SideMenuItem(icon: Icons.inventory_2_rounded, title: 'Produk'),
    SideMenuItem(icon: Icons.shopping_cart_rounded, title: 'Checkout'),
    SideMenuItem(icon: Icons.history_rounded, title: 'Riwayat'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          right: BorderSide(
            color: AppStyles.gray200,
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppStyles.spacingMd,
          vertical: AppStyles.spacingSm,
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(
                height: Responsive.isMobile(context) ? 30 : 40,
              ),
              // App Logo / Title
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppStyles.spacingMd,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppStyles.spacingSm),
                      decoration: BoxDecoration(
                        color: AppStyles.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(
                          AppStyles.spacingSm,
                        ),
                      ),
                      child: Icon(
                        Icons.point_of_sale_rounded,
                        color: AppStyles.primaryColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: AppStyles.spacingSm),
                    const Text(
                      'Teko POS',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppStyles.gray800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppStyles.spacingMd),
              // Menu Items
              for (var i = 0; i < menuItems.length; i++)
                _buildMenuItem(context, i),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, int index) {
    final item = menuItems[index];
    final isSelected = selectedIndex == index;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 3),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(
          Radius.circular(8.0),
        ),
        color: isSelected
            ? AppStyles.primaryColor.withOpacity(0.1)
            : Colors.transparent,
      ),
      child: InkWell(
        borderRadius: const BorderRadius.all(Radius.circular(8.0)),
        onTap: () {
          onItemTapped(index);
          // Close drawer if in mobile/tablet mode
          if (!Responsive.isDesktop(context)) {
            scaffoldKey.currentState?.closeDrawer();
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppStyles.spacingMd,
            vertical: AppStyles.spacingSm + 4,
          ),
          child: Row(
            children: [
              Icon(
                item.icon,
                size: 22,
                color: isSelected ? AppStyles.primaryColor : AppStyles.gray500,
              ),
              const SizedBox(width: AppStyles.spacingSm + 4),
              Text(
                item.title,
                style: TextStyle(
                  fontSize: 15,
                  color:
                      isSelected ? AppStyles.primaryColor : AppStyles.gray600,
                  fontWeight:
                      isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
