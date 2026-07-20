import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class BookJourneyEmptyView extends StatelessWidget {
  const BookJourneyEmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text('feature.bookJourney.subtitle'.tr()),
    );
  }
}
