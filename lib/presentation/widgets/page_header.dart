import 'package:flutter/material.dart';
import '../utils/app_styles.dart';
import '../utils/responsive.dart';

class PageHeader extends StatelessWidget {
  final String title;
  final GlobalKey<ScaffoldState>? scaffoldKey;
  final List<Widget>? actions;

  const PageHeader({
    super.key,
    required this.title,
    this.scaffoldKey,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              if (!Responsive.isDesktop(context) && scaffoldKey != null)
                Padding(
                  padding: const EdgeInsets.only(right: AppStyles.spacingMd),
                  child: InkWell(
                    onTap: () => scaffoldKey!.currentState?.openDrawer(),
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.all(4.0),
                      child: Icon(
                        Icons.menu_rounded,
                        color: AppStyles.gray600,
                        size: 26,
                      ),
                    ),
                  ),
                ),
              Text(
                title,
                style: TextStyle(
                  fontSize: Responsive.isMobile(context) ? 20 : 24,
                  fontWeight: FontWeight.bold,
                  color: AppStyles.gray800,
                ),
              ),
            ],
          ),
          if (actions != null)
            Row(
              children: actions!,
            ),
        ],
      ),
    );
  }
}
