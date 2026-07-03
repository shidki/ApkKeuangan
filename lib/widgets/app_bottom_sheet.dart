import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Bottom sheet standar aplikasi.
///
/// Menangani semua masalah "popup kepotong":
/// - menghormati gesture bar / area aman bawah HP,
/// - menggeser naik saat keyboard muncul (viewInsets),
/// - bisa di-scroll bila konten lebih tinggi dari layar (HP kecil),
/// - dibatasi maksimal 90% tinggi layar.
Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String? title,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (ctx) => _SheetContainer(title: title, child: builder(ctx)),
  );
}

class _SheetContainer extends StatelessWidget {
  final String? title;
  final Widget child;

  const _SheetContainer({required this.child, this.title});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final bottomInset = media.viewInsets.bottom; // keyboard
    final safeBottom = media.padding.bottom; // gesture bar
    final maxHeight = media.size.height * 0.9;

    return Padding(
      // Geser seluruh sheet naik saat keyboard tampil.
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              // Handle.
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              if (title != null) ...[
                const SizedBox(height: AppSpacing.lg),
                Text(
                  title!,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
              // Konten dapat di-scroll agar tidak pernah terpotong.
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.lg,
                    AppSpacing.xl,
                    AppSpacing.xl + safeBottom,
                  ),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
