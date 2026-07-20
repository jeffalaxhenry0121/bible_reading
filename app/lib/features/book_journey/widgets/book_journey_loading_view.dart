import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class BookJourneyLoadingView extends StatelessWidget {
  const BookJourneyLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text('common.loading'.tr()),
        ],
      ),
    );
  }
}
