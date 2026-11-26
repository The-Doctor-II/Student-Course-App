import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class StylishScaffold extends StatelessWidget {
  final String? title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final bool showAppBar;

  const StylishScaffold({
    super.key,
    this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
    this.showAppBar = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: false,
      appBar: showAppBar
          ? AppBar(
        title: title == null ? null : Text(title!),
        actions: actions,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.deepPurple,
                AppColors.primaryPurple,
                AppColors.lightPurple,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      )
          : null,
      floatingActionButton: floatingActionButton,
      body: Stack(
        children: [
          Positioned(
            top: -80,
            right: -70,
            child: _BackgroundBlob(
              size: 190,
              color: AppColors.lightPurple.withOpacity(0.25),
            ),
          ),
          Positioned(
            bottom: -90,
            left: -80,
            child: _BackgroundBlob(
              size: 220,
              color: AppColors.primaryPurple.withOpacity(0.15),
            ),
          ),
          body,
        ],
      ),
    );
  }
}

class _BackgroundBlob extends StatelessWidget {
  final double size;
  final Color color;

  const _BackgroundBlob({
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}