import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/payroll_screen.dart';
import 'screens/timehr_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/approvals_screen.dart';

void main() {
  runApp(const App());
}

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  int _currentIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeScreen(
        onNavigate: (index, {params}) {
          setState(() {
            _currentIndex = index;
            // Note: params are ignored for now as the simple BottomNavigationBar
            // doesn't support deep linking to specific tabs/views within screens easily.
            // A more robust solution would involve a proper router or passing params to screens.
          });
        },
      ),
      const PayrollScreen(),
      const TimeHRScreen(),
      ApprovalsScreen(onBack: () {
        setState(() => _currentIndex = 0);
      }),
      const ProfileScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: Scaffold(
        body: _screens[_currentIndex],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.attach_money),
              label: 'Payroll',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.access_time),
              label: 'Time & HR',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.check_circle),
              label: 'Approvals',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
