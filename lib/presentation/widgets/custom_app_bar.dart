import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../pages/notifications_page.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showLocation;
  final String? location;
  final VoidCallback? onLocationTap;

  const CustomAppBar({
    super.key,
    required this.title,
    this.showLocation = false,
    this.location,
    this.onLocationTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: showLocation ? 140 : 75,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      iconTheme:
          IconThemeData(color: Theme.of(context).textTheme.bodyLarge?.color),
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.playfairDisplay(
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => NotificationsPage(),
                      ),
                    );
                  },
                  highlightColor: const Color.fromARGB(24, 242, 112, 65),
                  splashColor: const Color.fromARGB(24, 242, 112, 65),
                  hoverColor: const Color.fromARGB(24, 242, 112, 65),
                  icon: Icon(
                    CupertinoIcons.bell_fill,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ],
            ),
            if (showLocation && location != null) ...[
              const SizedBox(height: 16),
              GestureDetector(
                onTap: onLocationTap,
                child: Row(
                  children: [
                    Icon(
                      CupertinoIcons.location_solid,
                      color: AppTheme.primaryColor,
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        location!,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      "Change",
                      style: TextStyle(
                        color: AppTheme.primaryColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(120);
}
