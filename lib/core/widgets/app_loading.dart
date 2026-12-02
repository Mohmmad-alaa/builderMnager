import 'package:flutter/material.dart';

import '../constants/app_strings.dart';

/// مؤشر تحميل موحّد.
class AppLoading extends StatelessWidget {
  const AppLoading({super.key, this.label = AppStrings.loading});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
