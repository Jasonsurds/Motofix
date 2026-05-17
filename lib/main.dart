import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'screens/main_shell.dart';
import 'screens/login_page.dart';
import 'screens/vendor/vendor_dashboard.dart';
import 'screens/rider/rider_dashboard.dart';
import 'screens/admin/admin_dashboard.dart';
import 'screens/admin/seed_admin_page.dart';
import 'screens/admin/approvals_page.dart';
import 'screens/auth/application_page.dart';
import 'screens/support_page.dart';
import 'screens/vendor/shop_settings_page.dart';
import 'screens/notifications_page.dart';
import 'screens/admin/manage_users_page.dart';
import 'providers/app_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/orders_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/vendor_orders_provider.dart';
import 'providers/vendor_profile_provider.dart';
import 'providers/rider_history_provider.dart';
import 'providers/product_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => OrdersProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => VendorOrdersProvider()),
        ChangeNotifierProvider(create: (_) => VendorProfileProvider()),
        ChangeNotifierProvider(create: (_) => RiderHistoryProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MotoFix',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginPage(),
        '/home': (context) => const MainShell(),
        '/vendor_dashboard': (context) => const VendorDashboard(),
        '/rider_dashboard': (context) => const RiderDashboard(),
        '/admin_dashboard': (context) => const AdminDashboard(),
        '/seed_admin': (context) => const SeedAdminPage(),
        '/approvals': (context) => const ApprovalsPage(),
        '/apply_vendor': (context) => const ApplicationPage(role: 'vendor'),
        '/apply_rider': (context) => const ApplicationPage(role: 'rider'),
        '/support': (context) => const SupportPage(),
        '/shop_settings': (context) => const ShopSettingsPage(),
        '/notifications': (context) => const NotificationsPage(),
        '/manage_users': (context) => const ManageUsersPage(),
      },
    );
  }
}
