import 'package:flutter/material.dart';
import '../components.dart' as components;

class ApprovalsScreen extends StatefulWidget {
  final VoidCallback onBack;

  const ApprovalsScreen({super.key, required this.onBack});

  @override
  State<ApprovalsScreen> createState() => _ApprovalsScreenState();
}

class _ApprovalsScreenState extends State<ApprovalsScreen> {
  String activeTab = "all";

  List<Map<String, dynamic>> requests = [
    {
      'id': 1,
      'type': 'leave',
      'employee': 'Budi Santoso',
      'category': 'Annual Leave',
      'date': '24-25 Oct',
      'reason': 'Family gathering in Bandung',
      'status': 'pending',
    },
    {
      'id': 2,
      'type': 'reimburse',
      'employee': 'Siti Aminah',
      'category': 'Transport',
      'date': '22 Oct',
      'amount': 'Rp 150.000',
      'status': 'pending',
    },
    {
      'id': 3,
      'type': 'timesheet',
      'employee': 'Agus Setiawan',
      'category': 'Overtime',
      'date': '21 Oct',
      'amount': '4 Hours',
      'status': 'pending',
    },
    {
      'id': 4,
      'type': 'leave',
      'employee': 'Dewi Lestari',
      'category': 'Sick Leave',
      'date': '23 Oct',
      'reason': 'Medical checkup',
      'status': 'pending',
    },
  ];

  bool toastVisible = false;
  components.ToastType toastType = components.ToastType.success;
  String toastMessage = "";

  void showToast(components.ToastType type, String msg) {
    setState(() {
      toastVisible = true;
      toastType = type;
      toastMessage = msg;
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => toastVisible = false);
      }
    });
  }

  void handleAction(int id, bool approve) {
    final req = requests.firstWhere((r) => r['id'] == id);
    setState(() {
      requests.removeWhere((r) => r['id'] == id);
    });

    showToast(
      approve ? components.ToastType.success : components.ToastType.error,
      "${req['employee']} ${approve ? 'Approved' : 'Rejected'}",
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = activeTab == "all"
        ? requests
        : requests.where((r) => r['type'] == activeTab).toList();

    return components.Page(
      child: Stack(
        children: [
          Column(
            children: [
              components.Header(
                leftIcon: Icons.chevron_left,
                onLeftClick: widget.onBack,
                title: "Approvals",
                rightIcon: Icons.filter_alt_outlined,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: components.SegmentedControl(
                  value: activeTab,
                  onChanged: (v) => setState(() => activeTab = v),
                  options: const [
                    components.SegmentedOption("all", "All"),
                    components.SegmentedOption("leave", "Leave"),
                    components.SegmentedOption("reimburse", "Claims"),
                    components.SegmentedOption("timesheet", "Time"),
                  ],
                ),
              ),
              Expanded(
                child: filtered.isNotEmpty
                    ? ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        itemBuilder: (_, i) {
                          final req = filtered[i];
                          return components.Card(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Name + Category
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          req['employee'],
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                        Text(
                                          req['category'],
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF6B7280),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const components.Badge(status: "pending"),
                                  ],
                                ),

                                const SizedBox(height: 12),

                                // Details bubble
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF3F4F6),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            req['date'],
                                            style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold),
                                          ),
                                          if (req['amount'] != null)
                                            Text(
                                              req['amount'],
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF3FBF7F),
                                              ),
                                            ),
                                        ],
                                      ),
                                      if (req['reason'] != null) ...[
                                        const SizedBox(height: 6),
                                        Text(
                                          "\"${req['reason']}\"",
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontStyle: FontStyle.italic,
                                            color: Color(0xFF6B7280),
                                          ),
                                        ),
                                      ]
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 16),

                                // Buttons
                                Row(
                                  children: [
                                    Expanded(
                                      child: components.Button(
                                        label: "Reject",
                                        variant:
                                            components.ButtonVariant.secondary,
                                        icon: Icons.close,
                                        danger: true,
                                        onTap: () =>
                                            handleAction(req['id'], false),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: components.Button(
                                        label: "Approve",
                                        icon: Icons.check,
                                        onTap: () =>
                                            handleAction(req['id'], true),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      )
                    : Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.check_circle,
                                size: 64, color: Colors.greenAccent),
                            SizedBox(height: 12),
                            Text(
                              "All Caught Up!",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF374151),
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              "No pending requests found.",
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF9CA3AF),
                              ),
                            ),
                          ],
                        ),
                      ),
              )
            ],
          ),

          // Toast
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: components.Toast(
              visible: toastVisible,
              message: toastMessage,
              type: toastType,
            ),
          )
        ],
      ),
    );
  }
}
