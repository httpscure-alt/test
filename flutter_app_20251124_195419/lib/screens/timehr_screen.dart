import 'package:flutter/material.dart' hide Card, Page, Badge;
import '../components.dart';
import '../types.dart';

class TimeHRScreen extends StatefulWidget {
  const TimeHRScreen({super.key});

  @override
  State<TimeHRScreen> createState() => _TimeHRScreenState();
}

class _TimeHRScreenState extends State<TimeHRScreen> {
  TimeHRView _currentView = TimeHRView.ATTENDANCE;

  // Controllers for forms
  final _leaveDateController = TextEditingController();
  final _leaveReasonController = TextEditingController();
  final _overtimeDateController = TextEditingController();
  final _overtimeDurationController = TextEditingController();
  final _overtimeReasonController = TextEditingController();

  String _selectedLeaveType = 'annual';

  @override
  void dispose() {
    _leaveDateController.dispose();
    _leaveReasonController.dispose();
    _overtimeDateController.dispose();
    _overtimeDurationController.dispose();
    _overtimeReasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Page(
      child: Column(
        children: [
          const Header(title: 'Time & HR'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: SegmentedControl(
              value: _currentView.name,
              onChanged: (val) {
                setState(() {
                  _currentView =
                      TimeHRView.values.firstWhere((e) => e.name == val);
                });
              },
              options: const [
                SegmentedOption('ATTENDANCE', 'Attendance'),
                SegmentedOption('LEAVE_FORM', 'Leave'),
                SegmentedOption('OVERTIME', 'Overtime'),
                SegmentedOption('SHIFT', 'Shift'),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: _buildCurrentView(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentView() {
    switch (_currentView) {
      case TimeHRView.ATTENDANCE:
        return _buildAttendanceView();
      case TimeHRView.LEAVE_FORM:
        return _buildLeaveForm();
      case TimeHRView.OVERTIME:
        return _buildOvertimeForm();
      case TimeHRView.SHIFT:
        return _buildShiftView();
    }
  }

  Widget _buildAttendanceView() {
    // Mock data
    final entries = [
      AttendanceEntry(
          date: 'Oct 24, 2023',
          checkIn: '08:55 AM',
          checkOut: '05:05 PM',
          status: 'approved'),
      AttendanceEntry(
          date: 'Oct 23, 2023',
          checkIn: '09:02 AM',
          checkOut: '05:00 PM',
          status: 'pending'),
      AttendanceEntry(
          date: 'Oct 22, 2023',
          checkIn: '08:50 AM',
          checkOut: '05:10 PM',
          status: 'approved'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Text(
                '09:41 AM',
                style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937)),
              ),
              const SizedBox(height: 8),
              const Text(
                'Wednesday, Oct 25',
                style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Button(
                      label: 'Check In',
                      onTap: () {},
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Button(
                      label: 'Check Out',
                      variant: ButtonVariant.outline,
                      onTap: () {},
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Recent Activity',
          style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937)),
        ),
        const SizedBox(height: 16),
        ...entries.map((entry) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entry.date,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('${entry.checkIn} - ${entry.checkOut}',
                          style: const TextStyle(
                              fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                  Badge(status: entry.status),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildLeaveForm() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Request Leave',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Select(
            label: 'Leave Type',
            value: _selectedLeaveType,
            options: const [
              {'label': 'Annual Leave', 'value': 'annual'},
              {'label': 'Sick Leave', 'value': 'sick'},
              {'label': 'Unpaid Leave', 'value': 'unpaid'},
            ],
            onChanged: (val) => setState(() => _selectedLeaveType = val),
          ),
          const SizedBox(height: 16),
          Input(
            label: 'Date',
            controller: _leaveDateController,
            right:
                const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          Input(
            label: 'Reason',
            controller: _leaveReasonController,
          ),
          const SizedBox(height: 24),
          Button(
            label: 'Submit Request',
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildOvertimeForm() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Request Overtime',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Input(
            label: 'Date',
            controller: _overtimeDateController,
            right:
                const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          Input(
            label: 'Duration (Hours)',
            controller: _overtimeDurationController,
            right: const Icon(Icons.access_time, size: 16, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          Input(
            label: 'Reason',
            controller: _overtimeReasonController,
          ),
          const SizedBox(height: 24),
          Button(
            label: 'Submit Request',
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildShiftView() {
    return Column(
      children: [
        Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Current Shift',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.schedule, color: Colors.blue),
                  ),
                  const SizedBox(width: 16),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Morning Shift',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      Text('09:00 AM - 06:00 PM',
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text('Upcoming Shifts',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        // Placeholder for list
        const Card(
          child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Center(
                child: Text('No upcoming shifts changes.',
                    style: TextStyle(color: Colors.grey))),
          ),
        ),
      ],
    );
  }
}
