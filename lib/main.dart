import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/transit_state.dart';
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';
import 'screens/live_tracking_screen.dart';
import 'screens/wallet_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => TransitState(),
      child: const AddisTransitApp(),
    ),
  );
}

class AddisTransitApp extends StatelessWidget {
  const AddisTransitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Addis Transit',
      theme: ThemeData(
        fontFamily: 'Segoe UI',
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F8FB),
      ),
      home: const RootNavigationShell(),
    );
  }
}

class RootNavigationShell extends StatefulWidget {
  const RootNavigationShell({super.key});

  @override
  State<RootNavigationShell> createState() => _RootNavigationShellState();
}

class _RootNavigationShellState extends State<RootNavigationShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TransitState>();

    final List<Widget> screens = [
      HomeScreen(
        onNavigateToRoutes: () => setState(() => _currentIndex = 1),
        onNavigateToMap: () => setState(() => _currentIndex = 2),
      ),
      SearchScreen(
        onBackToHome: () => setState(() => _currentIndex = 0),
        onSelectBus: () => setState(() => _currentIndex = 2),
      ),
      const LiveTrackingScreen(),
      const WalletScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFFB91C1C),
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        selectedLabelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
        unselectedLabelStyle: const TextStyle(fontSize: 10),
        elevation: 12,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: state.tr("Home", "ዋና ገጽ", "Fuula Duraa"),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.alt_route),
            activeIcon: const Icon(Icons.alt_route, color: Color(0xFFB91C1C)),
            label: state.tr("Routes", "መስመሮች", "Karaalee"),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.map_outlined),
            activeIcon: const Icon(Icons.map),
            label: state.tr("Live Map", "ቀጥታ ካርታ", "Kaartaa"),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            activeIcon: const Icon(Icons.account_balance_wallet),
            label: state.tr("My Wallet", "ዋሌት", "Boorsaa"),
          ),
        ],
      ),
    );
  }
}