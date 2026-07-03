import 'package:flutter/material.dart';

import '../models/transaction_type.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_sheet.dart';
import 'home_screen.dart';
import 'reports_screen.dart';
import 'transactions_screen.dart';
import 'transfer_screen.dart';

/// Kerangka utama: konten + bottom navigation korporat.
class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int _index = 0;

  void _goTo(int i) => setState(() => _index = i);

  Future<void> _showAddSheet() async {
    final type = await showAppBottomSheet<TransactionType>(
      context: context,
      title: 'Tambah Transaksi',
      builder: (_) => const _AddTypeContent(),
    );
    if (type == null || !mounted) return;
    if (type == TransactionType.transfer) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const TransferScreen()),
      );
    } else {
      await openAddTransaction(context, type: type);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(onSeeAll: () => _goTo(1)),
      const TransactionsScreen(),
      const ReportsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: _BottomBar(
        index: _index,
        onTap: _goTo,
        onAdd: _showAddSheet,
      ),
    );
  }
}

/// Bottom navigation: 4 slot simetris & responsif (Expanded), aman terhadap
/// gesture bar HP berkat padding area aman.
class _BottomBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  final VoidCallback onAdd;

  const _BottomBar({
    required this.index,
    required this.onTap,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: 8,
          right: 8,
          top: 8,
          bottom: 8 + bottomInset,
        ),
        child: Row(
          children: [
            _NavItem(
              icon: Icons.dashboard_outlined,
              activeIcon: Icons.dashboard_rounded,
              label: 'Beranda',
              selected: index == 0,
              onTap: () => onTap(0),
            ),
            _NavItem(
              icon: Icons.swap_vert_rounded,
              activeIcon: Icons.swap_vert_rounded,
              label: 'Transaksi',
              selected: index == 1,
              onTap: () => onTap(1),
            ),
            _NavItem(
              icon: Icons.insert_chart_outlined_rounded,
              activeIcon: Icons.insert_chart_rounded,
              label: 'Laporan',
              selected: index == 2,
              onTap: () => onTap(2),
            ),
            _AddItem(onTap: onAdd),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textTertiary;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(selected ? activeIcon : icon, color: color, size: 24),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  height: 1,
                  color: color,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tombol aksi "Tambah" yang menonjol di dalam bar.
class _AddItem extends StatelessWidget {
  final VoidCallback onTap;
  const _AddItem({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 32,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryLight, AppColors.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 22),
              ),
              const SizedBox(height: 4),
              const Text(
                'Tambah',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  height: 1,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Isi sheet pemilihan jenis transaksi.
class _AddTypeContent extends StatelessWidget {
  const _AddTypeContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _option(
          context,
          type: TransactionType.expense,
          icon: Icons.south_west_rounded,
          color: AppColors.expense,
          soft: AppColors.expenseSoft,
          subtitle: 'Uang keluar dari rekening',
        ),
        const SizedBox(height: AppSpacing.md),
        _option(
          context,
          type: TransactionType.income,
          icon: Icons.north_east_rounded,
          color: AppColors.income,
          soft: AppColors.incomeSoft,
          subtitle: 'Uang masuk ke rekening',
        ),
        const SizedBox(height: AppSpacing.md),
        _option(
          context,
          type: TransactionType.transfer,
          icon: Icons.swap_horiz_rounded,
          color: AppColors.primary,
          soft: Color(0x141F4E9C),
          subtitle: 'Pindah dana antar rekening',
        ),
      ],
    );
  }

  Widget _option(
    BuildContext context, {
    required TransactionType type,
    required IconData icon,
    required Color color,
    required Color soft,
    required String subtitle,
  }) {
    return InkWell(
      onTap: () => Navigator.pop(context, type),
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: soft,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: AppSpacing.lg),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type.label,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: color,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
