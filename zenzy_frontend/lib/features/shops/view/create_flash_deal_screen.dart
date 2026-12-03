// TODO: create_flash_deal_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../viewmodel/flash_deal_view_model.dart';

class CreateFlashDealScreen extends StatefulWidget {
  final String shopId;

  const CreateFlashDealScreen({super.key, required this.shopId});

  @override
  State<CreateFlashDealScreen> createState() => _CreateFlashDealScreenState();
}

class _CreateFlashDealScreenState extends State<CreateFlashDealScreen> {
  final _titleCtrl = TextEditingController();
  final _discountCtrl = TextEditingController(text: '-20%');
  int _durationHours = 2;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _discountCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_titleCtrl.text.trim().length < 2 ||
        _discountCtrl.text.trim().isEmpty) {
      return;
    }

    final vm = context.read<FlashDealViewModel>();
    final created = await vm.createDeal(
      shopId: widget.shopId,
      title: _titleCtrl.text.trim(),
      discount: _discountCtrl.text.trim(),
      endTime: DateTime.now().add(Duration(hours: _durationHours)),
    );

    if (!mounted) return;
    if (created != null) {
      context.pop(created);
    } else if (vm.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(vm.errorMessage!),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = context.watch<FlashDealViewModel>().isSubmitting;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Create Flash Deal',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Deal Title',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                hintText: 'e.g., Happy Hour Iced Latte',
              ),
            ),
            const SizedBox(height: 16),
            const Text('Discount Badge',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            TextField(
              controller: _discountCtrl,
              decoration: const InputDecoration(
                hintText: 'e.g., -20%, Buy 1 Get 1',
              ),
            ),
            const SizedBox(height: 16),
            const Text('Valid For',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [1, 2, 4, 6].map((h) {
                final selected = _durationHours == h;
                return ChoiceChip(
                  selected: selected,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                  label: Text('$h hours'),
                  onSelected: (_) => setState(() => _durationHours = h),
                );
              }).toList(),
            ),
            const Spacer(),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  isSubmitting ? 'Publishing...' : 'Launch Flash Deal',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}