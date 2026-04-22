import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'presentation/pages/dashboard_page.dart';
import 'presentation/pages/product_list_page.dart';
import 'presentation/pages/checkout_page.dart';
import 'presentation/pages/transaction_history_page.dart';
import 'presentation/pages/product_form_page.dart';
import 'presentation/utils/app_styles.dart';
import 'presentation/utils/responsive.dart';
import 'presentation/widgets/side_menu.dart';
import 'core/util/app_constants.dart';

void main() {
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: AppStyles.primaryColor.toMaterialColor(),
        scaffoldBackgroundColor: AppStyles.gray50,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppStyles.primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        inputDecorationTheme: AppStyles.inputDecorationTheme,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: AppStyles.primaryButton,
        ),
        cardTheme: CardThemeData(
          shape: AppStyles.cardShape,
          elevation: AppStyles.elevationSm,
          shadowColor: Colors.black.withOpacity(0.08),
        ),
        fontFamily: 'Inter',
      ),
      home: const MainLayout(),
    );
  }
}

// Extension untuk membuat MaterialColor dari Color
extension on Color {
  MaterialColor toMaterialColor() {
    final Map<int, Color> colorMap = {
      50: withOpacity(0.1),
      100: withOpacity(0.2),
      200: withOpacity(0.3),
      300: withOpacity(0.4),
      400: withOpacity(0.5),
      500: this,
      600: withOpacity(0.7),
      700: withOpacity(0.8),
      800: withOpacity(0.9),
      900: withOpacity(1.0),
    };
    return MaterialColor(value, colorMap);
  }
}

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isRecoveringLostImage = false;

  @override
  void initState() {
    super.initState();
    _recoverLostProductImage();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _recoverLostProductImage() async {
    if (_isRecoveringLostImage) return;
    _isRecoveringLostImage = true;

    final picker = ImagePicker();
    final lostData = await picker.retrieveLostData();

    if (!mounted || lostData.isEmpty) {
      _isRecoveringLostImage = false;
      return;
    }

    final recoveredFile = (lostData.files != null && lostData.files!.isNotEmpty)
        ? lostData.files!.first
        : lostData.file;

    if (recoveredFile == null) {
      _isRecoveringLostImage = false;
      return;
    }

    setState(() {
      _selectedIndex = 1;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ProductFormPage(
            initialImagePath: recoveredFile.path,
          ),
        ),
      );

      _isRecoveringLostImage = false;
    });
  }

  Widget _buildPage() {
    switch (_selectedIndex) {
      case 0:
        return DashboardPage(scaffoldKey: _scaffoldKey);
      case 1:
        return ProductListPage(scaffoldKey: _scaffoldKey);
      case 2:
        return CheckoutPage(scaffoldKey: _scaffoldKey);
      case 3:
        return TransactionHistoryPage(scaffoldKey: _scaffoldKey);
      default:
        return DashboardPage(scaffoldKey: _scaffoldKey);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final isMobile = Responsive.isMobile(context);

    return Scaffold(
      key: _scaffoldKey,
      // Drawer for tablet and mobile
      drawer: !isDesktop
          ? SizedBox(
              width: 260,
              child: SideMenu(
                selectedIndex: _selectedIndex,
                onItemTapped: _onItemTapped,
                scaffoldKey: _scaffoldKey,
              ),
            )
          : null,

      body: SafeArea(
        child: Row(
          children: [
            // Persistent sidebar for desktop
            if (isDesktop)
              SizedBox(
                width: 250,
                child: SideMenu(
                  selectedIndex: _selectedIndex,
                  onItemTapped: _onItemTapped,
                  scaffoldKey: _scaffoldKey,
                ),
              ),
            // Main content
            Expanded(
              child: _buildPage(),
            ),
          ],
        ),
      ),
    );
  }
}
