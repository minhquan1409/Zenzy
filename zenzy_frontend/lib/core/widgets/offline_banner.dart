import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

// Banner cảnh báo ngoại tuyến theo Mục 3.3 & NFR-05
class OfflineBanner extends StatelessWidget {
  final VoidCallback? onRetry;

  const OfflineBanner({super.key, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppColors.offlineBannerBg,
      child: Row(
        children: [
          const Icon(Icons.wifi_off, size: 18, color: AppColors.warning),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Bạn đang ngoại tuyến. Đang hiển thị dữ liệu đã lưu.',
              style: TextStyle(
                fontSize: 12.5,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              child: const Text('Kết nối lại'),
            ),
        ],
      ),
    );
  }
}