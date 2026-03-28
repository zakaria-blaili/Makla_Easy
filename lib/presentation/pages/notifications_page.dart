// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:makla_easy/data/models/app_notification.dart';
import 'package:makla_easy/presentation/providers/notifications_provider.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topBarColor =
        isDark ? Theme.of(context).scaffoldBackgroundColor : Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: topBarColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white12 : Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new,
                          color: Colors.white, size: 18),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    "Notifications",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(flex: 2),
                ],
              ),
            ),

            Expanded(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: notificationsAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(
                      child: Text(
                    "Error: $e",
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  )),
                  data: (notifications) {
                    if (notifications.isEmpty) {
                      return Center(
                          child: Text(
                        "No notifications yet",
                        style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.black,
                          fontSize: 22,
                        ),
                      ));
                    }

                    final today = notifications.where((n) {
                      final now = DateTime.now();
                      return n.createdAt.day == now.day &&
                          n.createdAt.month == now.month &&
                          n.createdAt.year == now.year;
                    }).toList();

                    final others =
                        notifications.where((n) => !today.contains(n)).toList();

                    return ListView(
                      children: [
                        if (today.isNotEmpty) ...[
                          const _SectionTitle("Today"),
                          const SizedBox(height: 10),
                          ...today.map((n) => _AnimatedCard(n)),
                        ],
                        if (others.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          const _SectionTitle("Others"),
                          const SizedBox(height: 10),
                          ...others.map((n) => _AnimatedCard(n)),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Text(
      title,
      style: TextStyle(
        color: isDark ? Colors.white : Colors.black,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

class _AnimatedCard extends StatefulWidget {
  final AppNotification notification;

  const _AnimatedCard(this.notification);

  @override
  State<_AnimatedCard> createState() => _AnimatedCardState();
}

class _AnimatedCardState extends State<_AnimatedCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));

    _fade = Tween(begin: 0.0, end: 1.0).animate(_controller);
    _slide = Tween(begin: const Offset(0, 0.2), end: Offset.zero)
        .animate(_controller);

    _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.notification;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: isDark 
                    ? Colors.black26 
                    : const Color.fromARGB(255, 255, 98, 0).withOpacity(0.5),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Transform.rotate(
                angle: -0.2,
                child: Text(
                  "${n.discount}%",
                  style: const TextStyle(
                    color: Colors.deepOrange,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(n.title,
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black)),
                    const SizedBox(height: 4),
                    Text(n.time,
                        style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.white70 : Colors.black54)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
