// Enums
enum Tab { HOME, PAYROLL, TIME_HR, APPROVALS, PROFILE }

enum PayrollView { list, medicalForm, loanForm, reimbursementForm }

enum TimeHRView { ATTENDANCE, LEAVE_FORM, OVERTIME, SHIFT }

// Models
class NavItem {
  final String label;
  final String icon;
  final Tab tab;

  NavItem({required this.label, required this.icon, required this.tab});
}

class Payslip {
  final String month;
  final String year;
  final double netPay;
  final String fileUrl;

  Payslip({
    required this.month,
    required this.year,
    required this.netPay,
    required this.fileUrl,
  });
}

class AttendanceEntry {
  final String date;
  final String checkIn;
  final String checkOut;
  final String status;

  AttendanceEntry({
    required this.date,
    required this.checkIn,
    required this.checkOut,
    required this.status,
  });
}
