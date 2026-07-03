import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/transaction_type.dart';
import '../repositories/category_repository.dart';
import '../theme/app_theme.dart';
import 'app_bottom_sheet.dart';

/// Tampilkan form tambah kategori. Mengembalikan nama kategori baru bila dibuat.
Future<String?> showAddCategorySheet(
    BuildContext context, TransactionType type) {
  return showAppBottomSheet<String>(
    context: context,
    title: 'Tambah Kategori ${type.label}',
    builder: (_) => _CategoryForm(type: type),
  );
}

class _CategoryForm extends StatefulWidget {
  final TransactionType type;
  const _CategoryForm({required this.type});

  @override
  State<_CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends State<_CategoryForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  int _iconIndex = 0;
  int _colorIndex = 0;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final name = _nameCtrl.text.trim();
    await CategoryRepository.instance.add(
      name: name,
      type: widget.type,
      iconIndex: _iconIndex,
      colorIndex: _colorIndex,
    );
    if (mounted) Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) {
    final color = colorFromIndex(_colorIndex);
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Pratinjau.
          Center(
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Icon(iconFromIndex(_iconIndex), color: color, size: 30),
                ),
                const SizedBox(height: 8),
                Text(
                  _nameCtrl.text.trim().isEmpty
                      ? 'Kategori Baru'
                      : _nameCtrl.text.trim(),
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const _Label('Nama Kategori'),
          const SizedBox(height: 8),
          TextFormField(
            controller: _nameCtrl,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(hintText: 'Misal: Donasi, Kopi'),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
          ),
          const SizedBox(height: AppSpacing.lg),
          const _Label('Ikon'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List.generate(kCategoryIcons.length, (i) {
              final sel = i == _iconIndex;
              return GestureDetector(
                onTap: () => setState(() => _iconIndex = i),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: sel ? color.withValues(alpha: 0.16) : AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: sel ? color : AppColors.border,
                      width: sel ? 1.6 : 1,
                    ),
                  ),
                  child: Icon(kCategoryIcons[i],
                      color: sel ? color : AppColors.textSecondary, size: 22),
                ),
              );
            }),
          ),
          const SizedBox(height: AppSpacing.lg),
          const _Label('Warna'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List.generate(kPaletteColors.length, (i) {
              final c = kPaletteColors[i];
              final sel = i == _colorIndex;
              return GestureDetector(
                onTap: () => setState(() => _colorIndex = i),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: sel
                        ? Border.all(color: AppColors.textPrimary, width: 2.5)
                        : null,
                  ),
                  child: sel
                      ? const Icon(Icons.check, color: Colors.white, size: 18)
                      : null,
                ),
              );
            }),
          ),
          const SizedBox(height: AppSpacing.xl),
          ElevatedButton(onPressed: _save, child: const Text('Simpan Kategori')),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }
}
