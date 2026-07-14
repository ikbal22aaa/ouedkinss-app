import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'models/user.dart';
import 'services/database_service.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/alerts_screen.dart';
import 'screens/create_alert_screen.dart';
import 'screens/listings_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ouedkniss Notifier',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2196F3),
          primary: const Color(0xFF2196F3),
          secondary: const Color(0xFF1976D2),
          surface: Colors.white,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF2196F3),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2196F3),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2196F3), width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          filled: true,
          fillColor: Colors.grey.shade50,
        ),
        cardTheme: CardThemeData(
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
      ),
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  User? _currentUser;

  final List<Widget> _screens = [];

  @override
  void initState() {
    super.initState();
    DatabaseService.instance.database;
    _buildScreens();
  }

  void _buildScreens() {
    _screens.clear();
    _screens.addAll([
      HomeScreen(currentUser: _currentUser, onLogin: _goToLogin),
      AlertsScreen(currentUser: _currentUser, onLogin: _goToLogin),
      ListingsScreen(),
      SettingsScreen(currentUser: _currentUser, onLogin: _goToLogin),
    ]);
  }

  void _goToLogin() async {
    final user = await Navigator.push<User>(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
    if (user != null) {
      setState(() {
        _currentUser = user;
        _buildScreens();
      });
    }
  }

  void _logout() {
    setState(() {
      _currentUser = null;
      _currentIndex = 0;
      _buildScreens();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      drawer: _buildDrawer(),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() => _currentIndex = index);
          },
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFF2196F3).withOpacity(0.15),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: Color(0xFF2196F3)),
              label: 'Accueil',
            ),
            NavigationDestination(
              icon: Icon(Icons.notifications_outlined),
              selectedIcon: Icon(Icons.notifications, color: Color(0xFF2196F3)),
              label: 'Alertes',
            ),
            NavigationDestination(
              icon: Icon(Icons.inbox_outlined),
              selectedIcon: Icon(Icons.inbox, color: Color(0xFF2196F3)),
              label: 'Annonces',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings, color: Color(0xFF2196F3)),
              label: 'Paramètres',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.notifications_active, size: 30, color: Colors.white),
                ),
                const SizedBox(height: 12),
                Text(
                  _currentUser?.nomComplet ?? 'Ouedkniss Notifier',
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  _currentUser?.email ?? 'Connectez-vous pour plus de fonctionnalités',
                  style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home, color: Color(0xFF2196F3)),
            title: const Text('Accueil'),
            onTap: () {
              Navigator.pop(context);
              setState(() => _currentIndex = 0);
            },
          ),
          ListTile(
            leading: const Icon(Icons.notifications, color: Color(0xFF2196F3)),
            title: const Text('Mes Alertes'),
            onTap: () {
              Navigator.pop(context);
              setState(() => _currentIndex = 1);
            },
          ),
          ListTile(
            leading: const Icon(Icons.inbox, color: Color(0xFF2196F3)),
            title: const Text('Toutes les annonces'),
            onTap: () {
              Navigator.pop(context);
              setState(() => _currentIndex = 2);
            },
          ),
          if (_currentUser != null) ...[
            const Divider(),
            ListTile(
              leading: const Icon(Icons.person, color: Color(0xFF2196F3)),
              title: const Text('Mon Profil'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(
                  builder: (_) => ProfileScreen(currentUser: _currentUser!),
                ));
              },
            ),
            ListTile(
              leading: const Icon(Icons.add_alert, color: Color(0xFF2196F3)),
              title: const Text('Créer une Alerte'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(
                  builder: (_) => CreateAlertScreen(currentUser: _currentUser!),
                ));
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings, color: Color(0xFF2196F3)),
              title: const Text('Paramètres'),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 3);
              },
            ),
          ],
          const Divider(),
          if (_currentUser == null)
            ListTile(
              leading: const Icon(Icons.login, color: Color(0xFF2196F3)),
              title: const Text('Se Connecter'),
              onTap: () {
                Navigator.pop(context);
                _goToLogin();
              },
            )
          else
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.grey),
              title: const Text('Déconnexion'),
              onTap: () {
                Navigator.pop(context);
                _logout();
              },
            ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.person_add, color: Color(0xFF2196F3)),
            title: const Text('Créer un compte'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => const RegisterScreen(),
              ));
            },
          ),
        ],
      ),
    );
  }
}
