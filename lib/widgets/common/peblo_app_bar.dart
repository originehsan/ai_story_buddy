import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

/// Reusable app bar matching Peblo wireframe layout.
/// Transparent background — purple gradient shows through.
/// Two-tone title feels more playful for children aged 6-10.
class PebloAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PebloAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.menu_rounded,
          color: AppColors.textWhite,
          size: 26,
        ),
        onPressed: () {},
      ),
      title: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: 'AI ',
              style: AppTextStyles.appBarTitle.copyWith(
                color: AppColors.textWhite,
              ),
            ),
            TextSpan(
              text: 'Story Buddy',
              style: AppTextStyles.appBarTitle.copyWith(
                color: AppColors.buddyGlow,
              ),
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.account_circle_outlined,
            color: AppColors.textWhite,
            size: 28,
          ),
          onPressed: () {},
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
