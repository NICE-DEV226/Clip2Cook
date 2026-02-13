import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widgets/glass_card.dart';

class CustomSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  const CustomSearchBar({
    super.key,
    required this.controller,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      borderRadius: 16,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textInputAction: TextInputAction.search,
        style: const TextStyle(color: Colors.white, fontSize: 16),
        cursorColor: AppTheme.mandarinOrange,
        decoration: InputDecoration(
          hintText: 'Search recipes...',
          hintStyle: TextStyle(
            color: Colors.white.withOpacity(0.2),
            fontSize: 16,
          ),
          border: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: Colors.white.withOpacity(0.3),
            size: 20,
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 32),
        ),
      ),
    );
  }
}
