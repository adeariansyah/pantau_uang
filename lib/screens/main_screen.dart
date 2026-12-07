import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'add_transaction_screen.dart';
import 'history_screen.dart';
import 'manage_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  static const List<Widget> _screens = [
    AddTransactionScreen(),
    HistoryScreen(),
    ManageScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    const navItems = [
      (Icons.add_box_outlined, Icons.add_box, 'CATAT'),
      (Icons.receipt_long_outlined, Icons.receipt_long, 'RIWAYAT'),
      (Icons.tune_outlined, Icons.tune, 'KELOLA'),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(top: BorderSide(color: AppColors.primary, width: 1)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 60,
            child: Row(
              children: List.generate(navItems.length, (index) {
                final (outlinedIcon, filledIcon, label) = navItems[index];
                final isSelected = _currentIndex == index;

                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      if (_currentIndex != index) {
                        setState(() => _currentIndex = index);
                      }
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.background,
                        border: index < navItems.length - 1
                            ? const Border(
                                right: BorderSide(
                                  color: AppColors.primary,
                                  width: 1,
                                ),
                              )
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isSelected ? filledIcon : outlinedIcon,
                            size: 20,
                            color: isSelected
                                ? AppColors.onPrimary
                                : AppColors.textPrimary,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            label,
                            style: textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              letterSpacing: 1.1,
                              color: isSelected
                                  ? AppColors.onPrimary
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
