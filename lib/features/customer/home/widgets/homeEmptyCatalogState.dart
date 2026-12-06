// Empty catalog state widget for HomePage.
// Extracted from homePage.dart to reduce its size.
import 'package:flutter/material.dart';
import 'package:app/core/widgets/appEmptyState.dart';

class HomeEmptyCatalogState extends StatelessWidget {
  const HomeEmptyCatalogState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 28),
      child: AppEmptyState(
        icon: Icons.inventory_2_outlined,
        title: 'No products yet',
        subtitle: 'Fresh items will appear here once added to the store.',
      ),
    );
  }
}
