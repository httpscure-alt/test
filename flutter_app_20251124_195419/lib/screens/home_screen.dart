import 'dart:ui';
import 'package:flutter/material.dart' hide Page, Card;
import '../components.dart';

class HomeScreen extends StatefulWidget {
  final Function(int tabIndex, {Map<String, dynamic>? params}) onNavigate;

  const HomeScreen({super.key, required this.onNavigate});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isNotificationsOpen = false;

  final List<Map<String, dynamic>> notifications = [
    {
      'id': 1,
      'title': 'Leave Approved',
      'msg': 'Your annual leave for Oct 28-29 has been approved.',
      'type': 'success',
      'time': '2 hrs ago'
    },
    {
      'id': 2,
      'title': 'Payslip Ready',
      'msg': 'Your payslip for October 2023 is now available for download.',
      'type': 'info',
      'time': '1 day ago'
    },
    {
      'id': 3,
      'title': 'System Maintenance',
      'msg': 'Scheduled downtime on Sat, Oct 26 from 00:00 - 04:00.',
      'type': 'alert',
      'time': '2 days ago'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Page(
      child: Stack(
        children: [
          Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFF3FBF7F),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF3FBF7F)
                                    .withValues(alpha: 0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'P',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Welcome back,',
                              style: TextStyle(
                                color: Color(0xFF9CA3AF),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.5,
                              ),
                            ),
                            Text(
                              'Tavip Pramudya',
                              style: TextStyle(
                                color: Color(0xFF1F2937),
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        _HeaderButton(
                          icon: Icons.notifications_outlined,
                          hasBadge: true,
                          onTap: () =>
                              setState(() => isNotificationsOpen = true),
                        ),
                        const SizedBox(width: 12),
                        _HeaderButton(
                          imageUrl: 'https://picsum.photos/100/100',
                          onTap: () => widget.onNavigate(4), // Profile
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Scrollable Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Glassmorphism Data Card
                      GestureDetector(
                        onTap: () => widget.onNavigate(1,
                            params: {'initialTab': 'payslips'}), // Payroll
                        child: Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 32),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF3FBF7F)
                                    .withValues(alpha: 0.1),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: Stack(
                              children: [
                                // Background
                                Container(
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [Colors.white, Color(0xFFF9FAFB)],
                                    ),
                                  ),
                                ),
                                // Decorative Circles
                                Positioned(
                                  right: -40,
                                  top: -40,
                                  child: Container(
                                    width: 160,
                                    height: 160,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF3FBF7F)
                                          .withValues(alpha: 0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: BackdropFilter(
                                      filter: ImageFilter.blur(
                                          sigmaX: 10, sigmaY: 10),
                                      child: Container(),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: -40,
                                  bottom: 0,
                                  child: Container(
                                    width: 128,
                                    height: 128,
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.blue.withValues(alpha: 0.05),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),

                                // Content
                                Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Estimated Next Pay',
                                        style: TextStyle(
                                          color: Color(0xFF6B7280),
                                          fontWeight: FontWeight.w500,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      const Text(
                                        'Rp12.500.000',
                                        style: TextStyle(
                                          fontSize: 30,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF3FBF7F),
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                      Row(
                                        children: [
                                          _StatusBadge(
                                            color: const Color(0xFF3FBF7F),
                                            label: '12 Days Vacation',
                                          ),
                                          const SizedBox(width: 12),
                                          _StatusBadge(
                                            color: Colors.orange,
                                            label: '2 Pending Req',
                                            bgColor: Colors.orange.shade50,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Quick Actions
                      const Text(
                        'Quick Actions',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                      const SizedBox(height: 16),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1.1, // Adjust for shape
                        children: [
                          _QuickActionItem(
                            icon: Icons.receipt_long,
                            label: 'Claim Expense',
                            color: Colors.blue,
                            bgColor: Colors.blue.shade50,
                            onTap: () => widget.onNavigate(1,
                                params: {'initialTab': 'reimburse'}), // Payroll
                          ),
                          _QuickActionItem(
                            icon: Icons.calendar_today,
                            label: 'Request Leave',
                            color: Colors.orange,
                            bgColor: Colors.orange.shade50,
                            onTap: () => widget.onNavigate(2, params: {
                              'initialView': 'LEAVE_FORM'
                            }), // TimeHR
                          ),
                          _QuickActionItem(
                            icon: Icons.access_time,
                            label: 'Attendance',
                            color: const Color(0xFF3FBF7F),
                            bgColor:
                                const Color(0xFF3FBF7F).withValues(alpha: 0.1),
                            onTap: () => widget.onNavigate(2, params: {
                              'initialView': 'ATTENDANCE'
                            }), // TimeHR
                          ),
                          _QuickActionItem(
                            icon: Icons.fact_check_outlined,
                            label: 'Approvals',
                            color: Colors.purple,
                            bgColor: Colors.purple.shade50,
                            onTap: () => widget.onNavigate(3), // Approvals
                          ),
                        ],
                      ),

                      const SizedBox(height: 32),

                      // Announcements
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Announcements',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                          TextButton(
                            onPressed: () {},
                            child: const Text(
                              'View All',
                              style: TextStyle(
                                color: Color(0xFF3FBF7F),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Card(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Icon(Icons.notifications_active,
                                  color: Colors.red.shade400, size: 20),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'System Maintenance',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Scheduled maintenance on Saturday, 26th Oct from 00:00 to 04:00 WIB.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF6B7280),
                                      height: 1.5,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    '2 hours ago',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Color(0xFF9CA3AF),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Notifications Bottom Sheet
          BottomSheetX(
            isOpen: isNotificationsOpen,
            onClose: () => setState(() => isNotificationsOpen = false),
            title: 'Notifications',
            child: Column(
              children: notifications.map((notif) {
                final isSuccess = notif['type'] == 'success';
                final isInfo = notif['type'] == 'info';
                final color = isSuccess
                    ? Colors.green
                    : (isInfo ? Colors.blue : Colors.red);
                final bgColor = isSuccess
                    ? Colors.green.shade50
                    : (isInfo ? Colors.blue.shade50 : Colors.red.shade50);
                final icon = isSuccess
                    ? Icons.check_circle
                    : (isInfo ? Icons.info : Icons.warning);

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFF3F4F6)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: bgColor,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Icon(icon, color: color, size: 20),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              notif['title'],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              notif['msg'],
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF6B7280),
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              notif['time'],
                              style: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFF9CA3AF),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  final IconData? icon;
  final String? imageUrl;
  final bool hasBadge;
  final VoidCallback onTap;

  const _HeaderButton({
    this.icon,
    this.imageUrl,
    this.hasBadge = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Stack(
          children: [
            if (imageUrl != null)
              ClipOval(
                child: Image.network(
                  imageUrl!,
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, s) =>
                      const Icon(Icons.person, color: Colors.grey),
                ),
              )
            else
              Icon(icon, color: const Color(0xFF1F2937), size: 20),
            if (hasBadge)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final Color color;
  final String label;
  final Color? bgColor;

  const _StatusBadge({
    required this.color,
    required this.label,
    this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor ?? color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: color == Colors.orange ? Colors.orange.shade700 : color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color bgColor;
  final VoidCallback onTap;

  const _QuickActionItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
                color: Color(0xFF374151),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
