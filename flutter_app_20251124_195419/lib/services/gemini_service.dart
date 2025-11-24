// lib/services/gemini_service.dart
// Optional service for AI assistant integration
// This is a placeholder - implement with actual Gemini API if needed

Future<String> askHRAssistant(String query) async {
  // Simulate API delay
  await Future.delayed(const Duration(milliseconds: 800));

  // Mock responses based on keywords
  final q = query.toLowerCase();

  if (q.contains('leave') || q.contains('cuti')) {
    return 'You have 12 days of annual leave remaining for 2023. Your last leave request was approved on Oct 15.';
  }

  if (q.contains('payroll') || q.contains('gaji') || q.contains('salary')) {
    return 'Your next payroll date is on the 25th of this month. You can view your payslip history in the Payroll section.';
  }

  if (q.contains('medical') || q.contains('claim') || q.contains('kesehatan')) {
    return 'Your medical benefit limit is Rp 15,000,000 annually. You have used Rp 8,500,000 (65%) so far.';
  }

  if (q.contains('overtime') || q.contains('lembur')) {
    return 'Overtime requests must be submitted before 9 AM on the day of overtime. Approval is required from your direct manager.';
  }

  // Default response
  return 'I can help you with:\n• Leave requests and balance\n• Payroll information\n• Medical claims\n• Overtime policies\n\nWhat would you like to know?';
}
