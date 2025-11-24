import 'package:flutter/material.dart' hide Page, Card;
import '../components.dart';
import '../types.dart';

// PayrollScreen converted from React -> Flutter (Antigravity)
class PayrollScreen extends StatefulWidget {
  final String? initialTab; // 'payslips' | 'tax' | 'reimburse' | 'loans'
  const PayrollScreen({super.key, this.initialTab});

  @override
  State<PayrollScreen> createState() => _PayrollScreenState();
}

class _PayrollScreenState extends State<PayrollScreen> {
  PayrollView view = PayrollView.list;
  String activeTab = 'payslips';

  // Claim form
  final claimTypeController = TextEditingController(text: 'transport');
  final claimDateController = TextEditingController();
  final claimAmountController = TextEditingController();
  final claimDescController = TextEditingController();

  // Medical form
  final medTypeController = TextEditingController(text: 'outpatient');
  final medDateController = TextEditingController();
  final medAmountController = TextEditingController();
  final medProviderController = TextEditingController();
  final medDiagnosisController = TextEditingController();

  // Loan form
  final loanTypeController = TextEditingController(text: 'cash');
  final loanAmountController = TextEditingController();
  String loanTenure = '12';
  final loanReasonController = TextEditingController();

  bool isSubmitting = false;
  bool showReports = false;

  // Toast
  bool toastVisible = false;
  String toastMessage = '';
  ToastType toastType = ToastType.success;

  @override
  void initState() {
    super.initState();
    if (widget.initialTab != null && widget.initialTab!.isNotEmpty) {
      activeTab = widget.initialTab!;
    }
  }

  @override
  void dispose() {
    claimTypeController.dispose();
    claimDateController.dispose();
    claimAmountController.dispose();
    claimDescController.dispose();
    medTypeController.dispose();
    medDateController.dispose();
    medAmountController.dispose();
    medProviderController.dispose();
    medDiagnosisController.dispose();
    loanTypeController.dispose();
    loanAmountController.dispose();
    loanReasonController.dispose();
    super.dispose();
  }

  // -------------------------
  // Helpers
  // -------------------------
  void _showToast({required String message, required ToastType type}) {
    setState(() {
      toastVisible = true;
      toastMessage = message;
      toastType = type;
    });
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => toastVisible = false);
      }
    });
  }

  double _parseDouble(String s) {
    try {
      return double.parse(s.replaceAll(',', '').replaceAll('.', ''));
    } catch (_) {
      try {
        return double.parse(s);
      } catch (_) {
        return 0.0;
      }
    }
  }

  String _formatRupiah(num value) {
    // very simple thousands separator: 1234567 -> 1.234.567
    final intVal = value.round();
    final s = intVal.toString();
    final buffer = StringBuffer();
    var count = 0;
    for (var i = s.length - 1; i >= 0; i--) {
      buffer.write(s[i]);
      count++;
      if (count % 3 == 0 && i != 0) buffer.write('.');
    }
    return buffer.toString().split('').reversed.join('');
  }

  // -------------------------
  // Actions
  // -------------------------
  void handleOpenReimburseForm(String type) {
    claimTypeController.text = type;
    claimDateController.clear();
    claimAmountController.clear();
    claimDescController.clear();
    setState(() => view = PayrollView.reimbursementForm);
  }

  void handleOpenMedicalForm() {
    medTypeController.text = 'outpatient';
    medDateController.clear();
    medAmountController.clear();
    medProviderController.clear();
    medDiagnosisController.clear();
    setState(() => view = PayrollView.medicalForm);
  }

  void handleOpenLoanForm() {
    loanTypeController.text = 'cash';
    loanAmountController.clear();
    loanTenure = '12';
    loanReasonController.clear();
    setState(() => view = PayrollView.loanForm);
  }

  void handleSubmitClaim() async {
    if (claimDateController.text.isEmpty ||
        claimAmountController.text.isEmpty ||
        claimDescController.text.isEmpty) {
      _showToast(message: 'Please fill in all fields.', type: ToastType.error);
      return;
    }
    setState(() => isSubmitting = true);
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() {
      isSubmitting = false;
      view = PayrollView.list;
      activeTab = 'reimburse';
    });
    _showToast(
        message: 'Expense claim submitted for approval.',
        type: ToastType.success);
  }

  void handleSubmitMedical() async {
    if (medDateController.text.isEmpty ||
        medAmountController.text.isEmpty ||
        medDiagnosisController.text.isEmpty) {
      _showToast(
          message: 'Please fill in Date, Amount and Diagnosis.',
          type: ToastType.error);
      return;
    }
    setState(() => isSubmitting = true);
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() {
      isSubmitting = false;
      view = PayrollView.list;
      activeTab = 'reimburse';
    });
    _showToast(
        message: 'Medical claim submitted successfully!',
        type: ToastType.success);
  }

  void handleSubmitLoan() async {
    if (loanAmountController.text.isEmpty ||
        loanReasonController.text.isEmpty) {
      _showToast(
          message: 'Please enter amount and reason.', type: ToastType.error);
      return;
    }
    setState(() => isSubmitting = true);
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() {
      isSubmitting = false;
      view = PayrollView.list;
      activeTab = 'loans';
    });
    _showToast(message: 'Loan application submitted!', type: ToastType.success);
  }

  void handleDownloadReport(String docName) {
    setState(() => showReports = false);
    _showToast(
        message: '$docName downloaded successfully.', type: ToastType.success);
  }

  // -------------------------
  // Loan calculation helpers
  // -------------------------
  double get loanAmount {
    return _parseDouble(loanAmountController.text);
  }

  double get interestRate => 0.05; // 5% flat

  int get months {
    try {
      return int.parse(loanTenure);
    } catch (_) {
      return 12;
    }
  }

  double get monthlyInstallment {
    final principal = loanAmount;
    if (months == 0) return 0;
    final total = principal + (principal * interestRate);
    return total / months;
  }

  // -------------------------
  // UI
  // -------------------------
  @override
  Widget build(BuildContext context) {
    // Show toast overlay
    final toastWidget =
        Toast(visible: toastVisible, type: toastType, message: toastMessage);

    // MAIN: depending on view
    switch (view) {
      case PayrollView.list:
        return _buildListView(toastWidget);
      case PayrollView.medicalForm:
        return _buildMedicalForm(toastWidget);
      case PayrollView.loanForm:
        return _buildLoanForm(toastWidget);
      case PayrollView.reimbursementForm:
        return _buildExpenseForm(toastWidget);
    }
  }

  Widget _buildListView(Widget toastWidget) {
    return Page(
      child: Stack(
        children: [
          // Body
          Positioned.fill(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 88),
              child: Column(
                children: [
                  // Toast placeholder at top of page so component exists even when invisible
                  const SizedBox(height: 8),
                  Header(
                    title: 'My Finance',
                    rightIcon: Icons.description,
                    onRightClick: () => setState(() => showReports = true),
                  ),

                  // Segmented control
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: SegmentedControl(
                      value: activeTab,
                      onChanged: (v) => setState(() => activeTab = v),
                      options: const [
                        SegmentedOption('payslips', 'Payslips'),
                        SegmentedOption('reimburse', 'Claims'),
                        SegmentedOption('loans', 'Loans'),
                        SegmentedOption('tax', 'Tax'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // content blocks
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Column(
                      children: [
                        if (activeTab == 'payslips') ...[
                          for (var i = 0; i < 3; i++)
                            Container(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              child: Card(
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 48,
                                          height: 48,
                                          decoration: BoxDecoration(
                                            color: Colors.blue.shade50,
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          alignment: Alignment.center,
                                          child: const Text('OCT',
                                              style: TextStyle(
                                                  color: Color(0xFF2563EB),
                                                  fontWeight: FontWeight.bold)),
                                        ),
                                        const SizedBox(width: 12),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: const [
                                            Text('October 2023',
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold)),
                                            SizedBox(height: 4),
                                            Text('Net Pay: Rp12.500.000',
                                                style: TextStyle(
                                                    fontSize: 12,
                                                    color: Color(0xFF10B981))),
                                          ],
                                        )
                                      ],
                                    ),
                                    IconButton(
                                      onPressed: () {
                                        _showToast(
                                            message: 'Payslip downloaded',
                                            type: ToastType.success);
                                      },
                                      icon: const Icon(Icons.download),
                                    )
                                  ],
                                ),
                              ),
                            ),
                        ],
                        if (activeTab == 'tax') ...[
                          Container(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            child: Card(
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 48,
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color: Colors.orange.shade50,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        alignment: Alignment.center,
                                        child: const Icon(Icons.description,
                                            color: Colors.orange),
                                      ),
                                      const SizedBox(width: 12),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: const [
                                          Text('SPT PPh 21',
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold)),
                                          SizedBox(height: 4),
                                          Text('Fiscal Year 2023',
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  color: Color(0xFF6B7280))),
                                        ],
                                      )
                                    ],
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      _showToast(
                                          message: 'SPT downloaded',
                                          type: ToastType.success);
                                    },
                                    icon: const Icon(Icons.download),
                                  )
                                ],
                              ),
                            ),
                          ),
                        ],
                        if (activeTab == 'reimburse') ...[
                          const SizedBox(height: 4),
                          Card(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Transport Claim',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.orange.shade100,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Text('PENDING',
                                          style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFFDC7237))),
                                    )
                                  ],
                                ),
                                const SizedBox(height: 8),
                                const Text('Rp 450.000',
                                    style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                const Text('Submitted: 20 Oct 2023',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF6B7280))),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Card(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Medical - Dental',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.green.shade100,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Text('PAID',
                                          style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF16A34A))),
                                    )
                                  ],
                                ),
                                const SizedBox(height: 8),
                                const Text('Rp 850.000',
                                    style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                const Text('Paid: 05 Sep 2023',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF6B7280))),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text('New Claim'.toUpperCase(),
                                style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF6B7280))),
                          ),
                          const SizedBox(height: 8),
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 3,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 1,
                            children: [
                              _menuButtonVertical(
                                  icon: Icons.favorite,
                                  label: 'Medical',
                                  bg: Colors.red.shade50,
                                  fg: Colors.red.shade600,
                                  onTap: () => handleOpenMedicalForm()),
                              _menuButtonVertical(
                                  icon: Icons.directions_car,
                                  label: 'Transport',
                                  bg: Colors.blue.shade50,
                                  fg: Colors.blue.shade600,
                                  onTap: () =>
                                      handleOpenReimburseForm('transport')),
                              _menuButtonVertical(
                                  icon: Icons.restaurant,
                                  label: 'Meals',
                                  bg: Colors.orange.shade50,
                                  fg: Colors.orange.shade600,
                                  onTap: () => handleOpenReimburseForm('meal')),
                              _menuButtonVertical(
                                  icon: Icons.work,
                                  label: 'Supplies',
                                  bg: Colors.purple.shade50,
                                  fg: Colors.purple.shade600,
                                  onTap: () =>
                                      handleOpenReimburseForm('supplies')),
                              _menuButtonVertical(
                                  icon: Icons.more_horiz,
                                  label: 'Other',
                                  bg: Colors.grey.shade50,
                                  fg: Colors.grey.shade600,
                                  onTap: () =>
                                      handleOpenReimburseForm('other')),
                            ],
                          ),
                        ],
                        if (activeTab == 'loans') ...[
                          const SizedBox(height: 8),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: const LinearGradient(colors: [
                                Color(0xFF111827),
                                Color(0xFF374151)
                              ]),
                            ),
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: const [
                                        Text('Available Limit',
                                            style: TextStyle(
                                                color: Color(0xFF9CA3AF),
                                                fontSize: 12)),
                                        SizedBox(height: 6),
                                        Text('Rp 50.000.000',
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 20)),
                                      ],
                                    ),
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                          color: Colors.white
                                              .withValues(alpha: 0.08),
                                          borderRadius:
                                              BorderRadius.circular(10)),
                                      child: const Icon(Icons.account_balance,
                                          color: Colors.white),
                                    )
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: const [
                                        Text('Emergency Cash',
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold)),
                                        SizedBox(height: 4),
                                        Text('Rp 1.500.000 / month',
                                            style: TextStyle(
                                                color: Color(0xFF9CA3AF),
                                                fontSize: 12)),
                                      ],
                                    ),
                                    const Text('4/12 Months',
                                        style: TextStyle(
                                            color: Color(0xFF9CA3AF))),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  width: double.infinity,
                                  height: 8,
                                  decoration: BoxDecoration(
                                      color:
                                          Colors.black.withValues(alpha: 0.3),
                                      borderRadius: BorderRadius.circular(8)),
                                  child: FractionallySizedBox(
                                      widthFactor: 0.33,
                                      alignment: Alignment.centerLeft,
                                      child: Container(
                                          color: const Color(0xFF3FBF7F))),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Button(
                              label: 'Apply New Loan',
                              icon: Icons.add,
                              onTap: handleOpenLoanForm),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text('History'.toUpperCase(),
                                style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF6B7280))),
                          ),
                          const SizedBox(height: 8),
                          Card(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text('Housing Downpayment',
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold)),
                                SizedBox(height: 6),
                                Text('Rp 25.000.000 • 24 Months',
                                    style: TextStyle(color: Color(0xFF6B7280))),
                                SizedBox(height: 6),
                                Text('Completed: Dec 2022',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF9CA3AF))),
                              ],
                            ),
                          )
                        ]
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),

          // Reports bottom sheet
          if (showReports)
            BottomSheetX(
              isOpen: true,
              onClose: () => setState(() => showReports = false),
              title: 'Financial Tools',
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () =>
                        handleDownloadReport('Consolidated Income Statement'),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE5E7EB))),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(10)),
                            child: const Icon(Icons.description,
                                color: Colors.blue),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text('Income Statement',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                              SizedBox(height: 4),
                              Text('Consolidated yearly report for loans/visa',
                                  style: TextStyle(
                                      fontSize: 12, color: Color(0xFF6B7280))),
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () =>
                        handleDownloadReport('Employment Verification Letter'),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE5E7EB))),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                                color: Colors.purple.shade50,
                                borderRadius: BorderRadius.circular(10)),
                            child: const Icon(Icons.check_circle,
                                color: Colors.purple),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text('Employment Verification',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                              SizedBox(height: 4),
                              Text('Letter of employment with salary proof',
                                  style: TextStyle(
                                      fontSize: 12, color: Color(0xFF6B7280))),
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE5E7EB))),
                    child: Column(
                      children: [
                        Row(
                          children: const [
                            Icon(Icons.account_balance,
                                color: Color(0xFF3FBF7F)),
                            SizedBox(width: 8),
                            Text('Registered Bank Account',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text('Bank BCA',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold)),
                                  SizedBox(height: 4),
                                  Text('**** 8829',
                                      style:
                                          TextStyle(color: Color(0xFF6B7280))),
                                ]),
                            Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 6),
                                decoration: BoxDecoration(
                                    color: Colors.green.shade100,
                                    borderRadius: BorderRadius.circular(8)),
                                child: const Text('PRIMARY',
                                    style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF065F46)))),
                          ],
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () => _showToast(
                              message: 'Request Change submitted',
                              type: ToastType.success),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10)),
                            child: const Center(
                                child: Text('Request Change',
                                    style: TextStyle(
                                        color: Color(0xFF3FBF7F),
                                        fontWeight: FontWeight.bold))),
                          ),
                        )
                      ],
                    ),
                  )
                ],
              ),
            ),

          // toast overlay
          Positioned(bottom: 20, left: 20, right: 20, child: toastWidget),
        ],
      ),
    );
  }

  // -------------------------
  // Medical Form
  // -------------------------
  Widget _buildMedicalForm(Widget toastWidget) {
    return Page(
      child: Column(
        children: [
          Header(
              leftIcon: Icons.arrow_back,
              onLeftClick: () => setState(() => view = PayrollView.list),
              title: 'New Medical Claim'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                children: [
                  Card(
                    child: Column(
                      children: [
                        Select(
                          label: 'Benefit Type',
                          options: const [
                            {'value': 'outpatient', 'label': 'Outpatient Care'},
                            {'value': 'inpatient', 'label': 'Inpatient Care'},
                            {'value': 'dental', 'label': 'Dental'},
                            {'value': 'optical', 'label': 'Optical (Glasses)'},
                          ],
                          value: medTypeController.text,
                          onChanged: (v) =>
                              setState(() => medTypeController.text = v),
                        ),
                        const SizedBox(height: 8),
                        Input(
                            label: 'Date of Visit',
                            controller: medDateController),
                        const SizedBox(height: 8),
                        Input(
                            label: 'Amount (Rp)',
                            controller: medAmountController),
                        const SizedBox(height: 8),
                        Input(
                            label: 'Provider / Hospital',
                            controller: medProviderController),
                        const SizedBox(height: 8),
                        Input(
                            label: 'Diagnosis',
                            controller: medDiagnosisController),
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: () => _showToast(
                              message: 'Upload not implemented',
                              type: ToastType.error),
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border:
                                    Border.all(color: const Color(0xFFE5E7EB)),
                                color: Colors.grey.shade50),
                            child: Column(
                              children: const [
                                Icon(Icons.camera_alt,
                                    color: Color(0xFF3FBF7F)),
                                SizedBox(height: 8),
                                Text('Upload Receipt',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w600)),
                                SizedBox(height: 6),
                                Text('JPG, PNG or PDF (Max 5MB)',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF6B7280))),
                              ],
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Button(
                  label: 'Submit Claim',
                  loading: isSubmitting,
                  onTap: handleSubmitMedical)),
          Positioned(bottom: 20, left: 20, right: 20, child: toastWidget),
        ],
      ),
    );
  }

  // -------------------------
  // Loan Form
  // -------------------------
  Widget _buildLoanForm(Widget toastWidget) {
    return Page(
      child: Column(
        children: [
          Header(
              leftIcon: Icons.arrow_back,
              onLeftClick: () => setState(() => view = PayrollView.list),
              title: 'Apply for Loan'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                children: [
                  Card(
                    child: Column(
                      children: [
                        Select(
                          label: 'Loan Type',
                          options: const [
                            {'value': 'cash', 'label': 'Emergency Cash'},
                            {'value': 'house', 'label': 'Housing / Renovation'},
                            {'value': 'vehicle', 'label': 'Vehicle Purchase'},
                            {'value': 'education', 'label': 'Education'},
                          ],
                          value: loanTypeController.text,
                          onChanged: (v) =>
                              setState(() => loanTypeController.text = v),
                        ),
                        const SizedBox(height: 8),
                        Input(
                            label: 'Amount (Rp)',
                            controller: loanAmountController),
                        const SizedBox(height: 8),
                        Select(
                          label: 'Tenure (Months)',
                          options: const [
                            {'value': '3', 'label': '3 Months'},
                            {'value': '6', 'label': '6 Months'},
                            {'value': '12', 'label': '12 Months'},
                            {'value': '24', 'label': '24 Months'},
                          ],
                          value: loanTenure,
                          onChanged: (v) => setState(() => loanTenure = v),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Reason',
                                  style:
                                      TextStyle(fontWeight: FontWeight.w600)),
                              const SizedBox(height: 8),
                              TextField(
                                controller: loanReasonController,
                                minLines: 3,
                                maxLines: 6,
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: const Color(0xFFF3F4F6),
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none),
                                ),
                              )
                            ],
                          ),
                        )
                      ],
                    ),
                  ),

                  // Simulation
                  if (loanAmount > 0)
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.blue.shade100)),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.calculate,
                                  color: Color(0xFF2563EB)),
                              const SizedBox(width: 8),
                              const Text('Installment Simulation',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Principal',
                                    style: TextStyle(color: Color(0xFF2563EB))),
                                Text('Rp ${_formatRupiah(loanAmount)}'),
                              ]),
                          const SizedBox(height: 6),
                          Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Interest (5%)',
                                    style: TextStyle(color: Color(0xFF2563EB))),
                                Text(
                                    'Rp ${_formatRupiah(loanAmount * interestRate)}'),
                              ]),
                          const SizedBox(height: 8),
                          Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Monthly Payment',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1E40AF))),
                                Text('Rp ${_formatRupiah(monthlyInstallment)}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1E40AF))),
                              ]),
                          const SizedBox(height: 6),
                          const Text('*Estimation only. Final amount may vary.',
                              style: TextStyle(
                                  fontSize: 11, color: Color(0xFF3B82F6))),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Button(
                  label: 'Submit Application',
                  loading: isSubmitting,
                  onTap: handleSubmitLoan)),
          Positioned(bottom: 20, left: 20, right: 20, child: toastWidget),
        ],
      ),
    );
  }

  // -------------------------
  // Expense Form
  // -------------------------
  Widget _buildExpenseForm(Widget toastWidget) {
    return Page(
      child: Column(
        children: [
          Header(
              leftIcon: Icons.arrow_back,
              onLeftClick: () => setState(() => view = PayrollView.list),
              title: 'New Expense Claim'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                children: [
                  Card(
                    child: Column(
                      children: [
                        Select(
                          label: 'Claim Category',
                          options: const [
                            {
                              'value': 'transport',
                              'label': 'Transportation (Taxi/Grab)'
                            },
                            {
                              'value': 'meal',
                              'label': 'Client Meal / Entertainment'
                            },
                            {'value': 'supplies', 'label': 'Office Supplies'},
                            {'value': 'other', 'label': 'Other Expenses'},
                          ],
                          value: claimTypeController.text,
                          onChanged: (v) =>
                              setState(() => claimTypeController.text = v),
                        ),
                        const SizedBox(height: 8),
                        Input(label: 'Date', controller: claimDateController),
                        const SizedBox(height: 8),
                        Input(
                            label: 'Amount (Rp)',
                            controller: claimAmountController),
                        const SizedBox(height: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Description',
                                style: TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            TextField(
                              controller: claimDescController,
                              minLines: 3,
                              maxLines: 6,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: const Color(0xFFF3F4F6),
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none),
                              ),
                            )
                          ],
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Column(
                      children: [
                        const SizedBox(height: 6),
                        GestureDetector(
                          onTap: () => _showToast(
                              message: 'Upload not implemented',
                              type: ToastType.error),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border:
                                    Border.all(color: const Color(0xFFE5E7EB)),
                                color: Colors.grey.shade50),
                            child: Column(
                              children: const [
                                Icon(Icons.camera_alt,
                                    color: Color(0xFF3FBF7F)),
                                SizedBox(height: 8),
                                Text('Upload Receipt',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w600)),
                                SizedBox(height: 6),
                                Text('JPG, PNG or PDF (Max 5MB)',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF6B7280))),
                              ],
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Button(
                  label: 'Submit Claim',
                  loading: isSubmitting,
                  onTap: handleSubmitClaim)),
          Positioned(bottom: 20, left: 20, right: 20, child: toastWidget),
        ],
      ),
    );
  }

  Widget _menuButtonVertical({
    required IconData icon,
    required String label,
    required Color bg,
    required Color fg,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E7EB)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(999),
              ),
              alignment: Alignment.center,
              child: Icon(icon, color: fg, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF374151),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
