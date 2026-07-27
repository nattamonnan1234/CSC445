import 'package:flutter/material.dart';
import 'providers/app_state.dart';
import 'screens/dashboard_screen.dart';
import 'screens/history_screen.dart';
import 'screens/profile_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AppState().initialize();
  runApp(const TutoringApp());
}

class TutoringApp extends StatelessWidget {
  const TutoringApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState(),
      builder: (context, child) {
        return MaterialApp(
          title: 'ระบบห้องติว & Smart Contract Escrow',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.nudeCreamTheme,
          home: const MainNavigationShell(),
        );
      },
    );
  }
}

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  final AppState _appState = AppState();

  @override
  Widget build(BuildContext context) {
    final int currentIndex = _appState.currentTabIndex;
    final toastMessage = _appState.toastMessage;
    final isToastError = _appState.isToastError;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Navigation Views: Tab 0 (หน้าหลัก), Tab 1 (ประวัติการเข้าร่วม), Tab 2 (โปรไฟล์)
          IndexedStack(
            index: currentIndex,
            children: const [
              DashboardScreen(),
              HistoryScreen(),
              ProfileScreen(isSelf: true),
            ],
          ),

          // Global Toast Notification Banner
          if (toastMessage != null)
            Positioned(
              top: 40,
              left: 20,
              right: 20,
              child: Material(
                elevation: 6,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: isToastError ? const Color(0xFFD9534F) : AppColors.textPrimary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isToastError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          toastMessage,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: const Icon(Icons.close, color: Colors.white70, size: 18),
                        onPressed: () => _appState.clearToast(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [AppColors.cardShadow],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: BottomNavigationBar(
            currentIndex: currentIndex,
            onTap: (index) {
              _appState.setTabIndex(index);
            },
            backgroundColor: AppColors.surface,
            selectedItemColor: AppColors.accent,
            unselectedItemColor: AppColors.textMuted,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            unselectedLabelStyle: const TextStyle(fontSize: 12),
            type: BottomNavigationBarType.fixed,
            elevation: 0,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_rounded),
                activeIcon: Icon(Icons.home_rounded, color: AppColors.accent),
                label: 'หน้าหลัก',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.history_rounded),
                activeIcon: Icon(Icons.history_rounded, color: AppColors.accent),
                label: 'ประวัติการเข้าร่วม',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline_rounded),
                activeIcon: Icon(Icons.person_rounded, color: AppColors.accent),
                label: 'โปรไฟล์',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
