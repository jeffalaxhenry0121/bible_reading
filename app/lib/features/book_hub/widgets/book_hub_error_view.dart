import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class BookHubErrorView extends StatelessWidget {
  const BookHubErrorView({
    super.key,
    required this.onBack,
  });

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('common.error'.tr()),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onBack,
              child: Text('common.back'.tr()),
            ),
          ],
        ),
      ),
    );
  }
}
