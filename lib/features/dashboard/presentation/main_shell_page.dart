import 'package:flutter/services.dart';
import 'package:flutter_catasa/core/utils/app_symbols.dart';
import 'package:flutter_catasa/features/analytics/presentation/activity_hub_page.dart';
import 'package:flutter_catasa/features/dashboard/presentation/dashboard_page.dart';
import 'package:flutter_catasa/features/settings/presentation/profile_settings_page.dart';
import 'package:flutter_catasa/features/transactions/presentation/quick_add_sheet.dart';
import 'package:flutter_catasa/features/transactions/presentation/transactions_page.dart';
import 'package:material_ui/material_ui.dart';

/// Main Material 3 NavigationBar shell using Material Symbols Rounded (outline -> filled)
/// + expressive squircle Quick-Add FAB.
class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          DashboardPage(
            onNavigateToTransactions: () => setState(() => _selectedIndex = 1),
          ),
          const TransactionsPage(),
          const ActivityHubPage(),
          const ProfileSettingsPage(),
        ],
      ),
      floatingActionButton: _selectedIndex <= 1
          ? FloatingActionButton.extended(
              onPressed: () {
                HapticFeedback.lightImpact();
                showQuickAddTransactionSheet(context);
              },
              icon: const MsIcon(AppSymbols.add, size: 22, weight: 600),
              label: const Text('Catat'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (idx) {
          HapticFeedback.selectionClick();
          setState(() => _selectedIndex = idx);
        },
        destinations: const [
          NavigationDestination(
            icon: MsIcon(AppSymbols.home, size: 24),
            selectedIcon: MsIcon(AppSymbols.home, size: 24, filled: true),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: MsIcon(AppSymbols.receiptLong, size: 24),
            selectedIcon:
                MsIcon(AppSymbols.receiptLong, size: 24, filled: true),
            label: 'Transaksi',
          ),
          NavigationDestination(
            icon: MsIcon(AppSymbols.insights, size: 24),
            selectedIcon: MsIcon(AppSymbols.insights, size: 24, filled: true),
            label: 'Aktivitas',
          ),
          NavigationDestination(
            icon: MsIcon(AppSymbols.person, size: 24),
            selectedIcon: MsIcon(AppSymbols.person, size: 24, filled: true),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
