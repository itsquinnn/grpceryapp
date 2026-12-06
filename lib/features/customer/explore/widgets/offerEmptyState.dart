import 'package:flutter/material.dart';
import 'package:app/core/widgets/appEmptyState.dart';

class OfferEmptyState extends StatelessWidget {
  final String title;
  final String subtitle;

  const OfferEmptyState({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: Icons.local_offer_outlined,
      title: title,
      subtitle: subtitle,
    );
  }
}
