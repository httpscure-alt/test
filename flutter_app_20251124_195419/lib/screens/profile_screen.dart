// lib/screens/profile_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import '../components.dart' as components;
import '../services/gemini_service.dart' // optional - create if you want real AI responses
    as gemini_service; // guarded usage in code

enum ProfileSubPage {
  main,
  medical,
  medicalForm,
  gemini,
  dependents,
  dependentForm,
}

class ProfileScreen extends StatefulWidget {
  final ProfileSubPage? initialSubPage;
  final VoidCallback?
      onBack; // optional: if parent wants to override back action

  const ProfileScreen({super.key, this.initialSubPage, this.onBack});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late ProfileSubPage subPage;

  // Common form controllers that are reused
  final TextEditingController _dependentNameCtrl = TextEditingController();
  final TextEditingController _dependentNIKCtrl = TextEditingController();
  final TextEditingController _medicalAmountCtrl = TextEditingController();
  final TextEditingController _medicalDiagnosisCtrl = TextEditingController();
  final TextEditingController _medicalProviderCtrl = TextEditingController();
  final TextEditingController _geminiInputCtrl = TextEditingController();

  // Toast state
  bool toastVisible = false;
  components.ToastType toastType = components.ToastType.success;
  String toastMessage = '';

  // Dependents mock
  List<Map<String, String>> dependents = [
    {
      'id': '1',
      'name': 'Ratna Sari',
      'relation': 'Spouse',
      'dob': '1988-05-12',
      'status': 'Covered'
    },
    {
      'id': '2',
      'name': 'Budi Pramudya',
      'relation': 'Child',
      'dob': '2015-08-20',
      'status': 'Covered'
    },
  ];

  // Medical mock
  List<Map<String, dynamic>> recentClaims = [
    {
      'title': 'General Checkup',
      'date': '12 Oct 2023',
      'amount': 'Rp 450.000',
      'status': 'APPROVED'
    },
    {
      'title': 'Dental Care',
      'date': '05 Sep 2023',
      'amount': 'Rp 1.200.000',
      'status': 'PAID'
    },
  ];

  // Gemini chat history
  List<Map<String, String>> geminiHistory = [
    {
      'role': 'ai',
      'text':
          'Hi Tavip, I am your HR Assistant. How can I help you with your leave or payroll today?'
    }
  ];
  bool geminiLoading = false;

  @override
  void initState() {
    super.initState();
    subPage = widget.initialSubPage ?? ProfileSubPage.main;
  }

  @override
  void dispose() {
    _dependentNameCtrl.dispose();
    _dependentNIKCtrl.dispose();
    _medicalAmountCtrl.dispose();
    _medicalDiagnosisCtrl.dispose();
    _medicalProviderCtrl.dispose();
    _geminiInputCtrl.dispose();
    super.dispose();
  }

  void _showToast(components.ToastType type, String msg) {
    setState(() {
      toastVisible = true;
      toastType = type;
      toastMessage = msg;
    });

    Future.delayed(const Duration(milliseconds: 1700)).then((_) {
      if (mounted) setState(() => toastVisible = false);
    });
  }

  // ----------------------
  // Subscreen builders
  // ----------------------

  Widget _buildMainPage() {
    return components.Page(
      child: Stack(
        children: [
          Column(
            children: [
              // Header row
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Profile',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    GestureDetector(
                      onTap: () {
                        // TODO: open settings
                        _showToast(components.ToastType.success,
                            'Open settings (not implemented)');
                      },
                      child: const Icon(Icons.settings_outlined),
                    ),
                  ],
                ),
              ),

              // Avatar area
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.white, width: 4),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 12,
                          )
                        ],
                        image: const DecorationImage(
                          fit: BoxFit.cover,
                          image: NetworkImage('https://picsum.photos/200/200'),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('Tavip Pramudya',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 6),
                    const Text('UX Designer • ID: #882910',
                        style: TextStyle(color: Color(0xFF6B7280))),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 2x2 menu cards
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 2.8,
                        children: [
                          _menuCard(
                              icon: Icons.favorite,
                              label: 'Medical',
                              onTap: () => setState(
                                  () => subPage = ProfileSubPage.medical)),
                          _menuCard(
                              icon: Icons.group,
                              label: 'Family',
                              onTap: () => setState(
                                  () => subPage = ProfileSubPage.dependents)),
                          _menuCard(
                              icon: Icons.help_outline,
                              label: 'AI Help',
                              onTap: () => setState(
                                  () => subPage = ProfileSubPage.gemini)),
                          _menuCard(
                              icon: Icons.insert_drive_file,
                              label: 'Docs',
                              onTap: () => _showToast(
                                  components.ToastType.success, 'Open docs')),
                        ],
                      ),

                      const SizedBox(height: 18),
                      const Text('Personal Info',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF6B7280))),
                      const SizedBox(height: 8),

                      components.Card(
                        child: Column(
                          children: [
                            _infoRow(label: 'Email', value: 'sarah.j@psy.com'),
                            _divider(),
                            _infoRow(
                                label: 'Phone', value: '+62 812 3456 7890'),
                            _divider(),
                            _infoRow(
                                label: 'Address',
                                value: 'Jalan Sudirman No. 45, Jakarta'),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),
                      const Text('General',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF6B7280))),
                      const SizedBox(height: 8),

                      components.Card(
                        child: Column(
                          children: [
                            _menuItem(
                                label: 'Notifications',
                                icon: Icons.notifications,
                                badge: '2',
                                onTap: () => _showToast(
                                    components.ToastType.success,
                                    'Open notifications')),
                            _divider(),
                            _menuItem(
                                label: 'Security',
                                icon: Icons.shield,
                                onTap: () => _showToast(
                                    components.ToastType.success,
                                    'Open security')),
                            _divider(),
                            _menuItem(
                                label: 'Log Out',
                                icon: Icons.logout,
                                color: Colors.red,
                                onTap: () => _showToast(
                                    components.ToastType.success,
                                    'Logged out (mock)')),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Toast
          Positioned(
            bottom: 18,
            left: 12,
            right: 12,
            child: components.Toast(
                visible: toastVisible, message: toastMessage, type: toastType),
          )
        ],
      ),
    );
  }

  Widget _menuCard(
      {required IconData icon,
      required String label,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: Colors.black87),
            ),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _infoRow({required String label, required String value}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Color(0xFF6B7280))),
          Row(
            children: [
              Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(width: 8),
              const Icon(Icons.edit, size: 14, color: Color(0xFF3FBF7F)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _menuItem(
      {required String label,
      required IconData icon,
      String? badge,
      Color? color,
      required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, color: color ?? Colors.black87),
                const SizedBox(width: 12),
                Text(label, style: TextStyle(color: color ?? Colors.black87)),
              ],
            ),
            Row(
              children: [
                if (badge != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(12)),
                    child: Text(badge,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 11)),
                  ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right, color: Color(0xFFCBD5E1)),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _divider() => Container(height: 1, color: Colors.grey.shade100);

  // ----------------------
  // Dependents page
  // ----------------------
  Widget _buildDependentsPage() {
    return components.Page(
      child: Stack(
        children: [
          Column(
            children: [
              components.Header(
                  leftIcon: Icons.chevron_left,
                  title: 'Family Data',
                  onLeftClick: () =>
                      setState(() => subPage = ProfileSubPage.main)),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  child: Column(
                    children: [
                      for (var dep in dependents)
                        components.Card(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(dep['name'] ?? '',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold)),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                            color: Colors.green.shade100,
                                            borderRadius:
                                                BorderRadius.circular(12)),
                                        child: Text(
                                            dep['status']?.toUpperCase() ?? '',
                                            style: TextStyle(
                                                color: Colors.green.shade700,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 11)),
                                      )
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                      '${dep['relation']} • Born: ${dep['dob']}',
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF6B7280))),
                                ],
                              ),
                              IconButton(
                                onPressed: () {
                                  // edit dependent (not implemented)
                                  _showToast(components.ToastType.success,
                                      'Edit dependent (mock)');
                                },
                                icon: const Icon(Icons.edit, size: 16),
                              )
                            ],
                          ),
                        ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.blue.shade100)),
                        child: Row(
                          children: const [
                            Icon(Icons.group, color: Colors.blue),
                            SizedBox(width: 10),
                            Expanded(
                                child: Text(
                                    'Ensure all family data is up-to-date for insurance eligibility. Changes may require approval.')),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: components.Button(
                    label: 'Add Dependent',
                    icon: Icons.add,
                    onTap: () =>
                        setState(() => subPage = ProfileSubPage.dependentForm)),
              )
            ],
          ),
          Positioned(
              bottom: 18,
              left: 12,
              right: 12,
              child: components.Toast(
                  visible: toastVisible,
                  message: toastMessage,
                  type: toastType)),
        ],
      ),
    );
  }

  // ----------------------
  // Dependent form page
  // ----------------------
  bool _isSubmittingDependent = false;
  Widget _buildDependentForm() {
    return components.Page(
      child: Stack(
        children: [
          Column(
            children: [
              components.Header(
                  leftIcon: Icons.chevron_left,
                  title: 'Add Dependent',
                  onLeftClick: () =>
                      setState(() => subPage = ProfileSubPage.dependents)),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  child: Column(
                    children: [
                      components.Card(
                        child: Column(
                          children: [
                            components.Input(
                                label: 'Full Name',
                                controller: _dependentNameCtrl),
                            const SizedBox(height: 8),
                            components.Select(
                              label: 'Relationship',
                              options: const [
                                {
                                  'value': 'spouse',
                                  'label': 'Spouse (Husband/Wife)'
                                },
                                {'value': 'child', 'label': 'Child'},
                                {'value': 'parent', 'label': 'Parent'},
                              ],
                              value: 'spouse',
                              onChanged: (v) {},
                            ),
                            const SizedBox(height: 12),
                            Row(children: [
                              Expanded(
                                  child: components.Input(
                                      label: 'Date of Birth',
                                      controller: TextEditingController())),
                              const SizedBox(width: 8),
                              Expanded(
                                  child: components.Select(
                                      label: 'Gender',
                                      options: const [
                                        {'value': 'male', 'label': 'Male'},
                                        {'value': 'female', 'label': 'Female'}
                                      ],
                                      value: 'male',
                                      onChanged: (v) {})),
                            ]),
                            const SizedBox(height: 8),
                            components.Input(
                                label: 'National ID (NIK)',
                                controller: _dependentNIKCtrl),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      components.Card(
                        child: Column(
                          children: const [
                            SizedBox(height: 12),
                            Icon(Icons.upload_file, size: 32),
                            SizedBox(height: 8),
                            Text('Upload Supporting Doc'),
                            SizedBox(height: 6),
                            Text('KK / Birth Certificate (Max 5MB)',
                                style: TextStyle(
                                    fontSize: 12, color: Color(0xFF6B7280))),
                            SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: components.Button(
                    label: _isSubmittingDependent ? 'Saving...' : 'Save Data',
                    loading: _isSubmittingDependent,
                    onTap: () {
                      setState(() => _isSubmittingDependent = true);
                      Future.delayed(const Duration(milliseconds: 1200), () {
                        setState(() {
                          _isSubmittingDependent = false;
                          dependents.add({
                            'id': DateTime.now()
                                .millisecondsSinceEpoch
                                .toString(),
                            'name': _dependentNameCtrl.text.isEmpty
                                ? 'New Dependent'
                                : _dependentNameCtrl.text,
                            'relation': 'Child',
                            'dob': '2000-01-01',
                            'status': 'Covered'
                          });
                          _showToast(components.ToastType.success,
                              'Family member added successfully!');
                          subPage = ProfileSubPage.dependents;
                        });
                      });
                    }),
              ),
            ],
          ),
          Positioned(
              bottom: 18,
              left: 12,
              right: 12,
              child: components.Toast(
                  visible: toastVisible,
                  message: toastMessage,
                  type: toastType)),
        ],
      ),
    );
  }

  // ----------------------
  // Medical page
  // ----------------------
  Widget _buildMedicalPage() {
    return components.Page(
      child: Stack(
        children: [
          Column(
            children: [
              components.Header(
                  leftIcon: Icons.chevron_left,
                  title: 'Medical Benefits',
                  onLeftClick: () =>
                      setState(() => subPage = ProfileSubPage.main)),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: components.Card(
                  child: Column(
                    children: [
                      const SizedBox(height: 6),
                      const Align(
                          alignment: Alignment.centerLeft,
                          child: Text('Annual Limit 2023',
                              style: TextStyle(color: Color(0xFFBBDEFB)))),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text('Rp 8.500.000',
                              style: TextStyle(
                                  fontSize: 20,
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold)),
                          Text('/ 15jt',
                              style: TextStyle(color: Color(0xFF90CAF9))),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(value: 0.65, minHeight: 8),
                      const SizedBox(height: 8),
                      Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            Text('Used: 65%'),
                            Text('Reset: Jan 1')
                          ]),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
              const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Recent Claims',
                          style: TextStyle(fontWeight: FontWeight.bold)))),
              const SizedBox(height: 8),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                  child: Column(
                    children: [
                      for (var c in recentClaims)
                        components.Card(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(c['title'],
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    Text(c['date'],
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF6B7280)))
                                  ]),
                              Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(c['amount'],
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 6),
                                    Text(c['status'],
                                        style: const TextStyle(
                                            fontSize: 11, color: Colors.green))
                                  ]),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: components.Button(
                    label: 'Submit New Claim',
                    onTap: () =>
                        setState(() => subPage = ProfileSubPage.medicalForm)),
              ),
            ],
          ),
          Positioned(
              bottom: 18,
              left: 12,
              right: 12,
              child: components.Toast(
                  visible: toastVisible,
                  message: toastMessage,
                  type: toastType)),
        ],
      ),
    );
  }

  // ----------------------
  // Medical claim form
  // ----------------------
  bool _isSubmittingMedical = false;
  String _medicalType = 'outpatient';
  Widget _buildMedicalForm() {
    return components.Page(
      child: Stack(children: [
        Column(
          children: [
            components.Header(
                leftIcon: Icons.chevron_left,
                title: 'New Medical Claim',
                onLeftClick: () =>
                    setState(() => subPage = ProfileSubPage.medical)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Column(
                  children: [
                    components.Card(
                      child: Column(
                        children: [
                          components.Select(
                            label: 'Benefit Type',
                            options: const [
                              {
                                'value': 'outpatient',
                                'label': 'Outpatient Care'
                              },
                              {'value': 'inpatient', 'label': 'Inpatient Care'},
                              {'value': 'dental', 'label': 'Dental'},
                              {
                                'value': 'optical',
                                'label': 'Optical (Glasses)'
                              },
                            ],
                            value: _medicalType,
                            onChanged: (v) => setState(() => _medicalType = v),
                          ),
                          const SizedBox(height: 8),
                          Row(children: [
                            Expanded(
                                child: components.Input(
                                    label: 'Visit Date',
                                    controller: TextEditingController())),
                            const SizedBox(width: 8),
                            Expanded(
                                child: components.Input(
                                    label: 'Amount (Rp)',
                                    controller: _medicalAmountCtrl)),
                          ]),
                          const SizedBox(height: 8),
                          components.Input(
                              label: 'Provider / Hospital',
                              controller: _medicalProviderCtrl),
                          const SizedBox(height: 8),
                          components.Input(
                              label: 'Diagnosis',
                              controller: _medicalDiagnosisCtrl),
                          const SizedBox(height: 12),
                          components.Card(
                            child: Column(
                              children: const [
                                Icon(Icons.camera_alt, size: 28),
                                SizedBox(height: 8),
                                Text('Upload Receipt / Kwitansi'),
                                SizedBox(height: 6),
                                Text('Photo or PDF required',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF6B7280))),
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
            Padding(
                padding: const EdgeInsets.all(16.0),
                child: components.Button(
                    label:
                        _isSubmittingMedical ? 'Submitting...' : 'Submit Claim',
                    loading: _isSubmittingMedical,
                    onTap: () {
                      if (_medicalAmountCtrl.text.isEmpty ||
                          _medicalDiagnosisCtrl.text.isEmpty) {
                        _showToast(components.ToastType.error,
                            'All fields including Date and Diagnosis are required.');
                        return;
                      }
                      setState(() => _isSubmittingMedical = true);
                      Future.delayed(const Duration(milliseconds: 1200), () {
                        setState(() {
                          _isSubmittingMedical = false;
                          _showToast(components.ToastType.success,
                              'Medical Claim Submitted!');
                          subPage = ProfileSubPage.medical;
                        });
                      });
                    })),
          ],
        ),
        Positioned(
            bottom: 18,
            left: 12,
            right: 12,
            child: components.Toast(
                visible: toastVisible, message: toastMessage, type: toastType)),
      ]),
    );
  }

  // ----------------------
  // Gemini chat page
  // ----------------------
  Widget _buildGeminiChatPage() {
    Future<void> _handleSend() async {
      final query = _geminiInputCtrl.text.trim();
      if (query.isEmpty) return;
      setState(() {
        geminiHistory.add({'role': 'user', 'text': query});
        _geminiInputCtrl.clear();
        geminiLoading = true;
      });

      String responseText = 'Sorry, assistant currently unavailable.';
      try {
        // Call the gemini service function
        responseText = await gemini_service.askHRAssistant(query);
      } catch (_) {
        // fallback mocked response
        await Future.delayed(const Duration(milliseconds: 700));
        responseText =
            "I can help with leave, payroll and benefits. Example: You have remaining 12 days leave.";
      }

      setState(() {
        geminiHistory.add({'role': 'ai', 'text': responseText});
        geminiLoading = false;
      });
    }

    return components.Page(
      child: Stack(
        children: [
          Column(
            children: [
              components.Header(
                  leftIcon: Icons.chevron_left,
                  title: 'HR Assistant',
                  onLeftClick: () =>
                      setState(() => subPage = ProfileSubPage.main)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  child: ListView.builder(
                    itemCount: geminiHistory.length + (geminiLoading ? 1 : 0),
                    itemBuilder: (c, i) {
                      if (i >= geminiHistory.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.0),
                          child: Center(
                              child: Text('Thinking...',
                                  style: TextStyle(color: Color(0xFF6B7280)))),
                        );
                      }
                      final msg = geminiHistory[i];
                      final isUser = msg['role'] == 'user';
                      return Align(
                        alignment: isUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(
                              vertical: 6, horizontal: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color:
                                isUser ? const Color(0xFF3FBF7F) : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: isUser
                                ? null
                                : Border.all(color: Colors.grey.shade100),
                          ),
                          child: Text(msg['text'] ?? '',
                              style: TextStyle(
                                  color:
                                      isUser ? Colors.white : Colors.black87)),
                        ),
                      );
                    },
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _geminiInputCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Ask about policy...',
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 12, vertical: 12),
                          border: OutlineInputBorder(
                              borderSide: BorderSide.none,
                              borderRadius:
                                  BorderRadius.all(Radius.circular(12))),
                        ),
                        onSubmitted: (_) => _handleSend(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    components.Button(
                        label: '', icon: Icons.send, onTap: _handleSend),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
              bottom: 18,
              left: 12,
              right: 12,
              child: components.Toast(
                  visible: toastVisible,
                  message: toastMessage,
                  type: toastType)),
        ],
      ),
    );
  }

  // ----------------------
  // Main build dispatcher
  // ----------------------
  @override
  Widget build(BuildContext context) {
    switch (subPage) {
      case ProfileSubPage.main:
        return _buildMainPage();
      case ProfileSubPage.dependents:
        return _buildDependentsPage();
      case ProfileSubPage.dependentForm:
        return _buildDependentForm();
      case ProfileSubPage.medical:
        return _buildMedicalPage();
      case ProfileSubPage.medicalForm:
        return _buildMedicalForm();
      case ProfileSubPage.gemini:
        return _buildGeminiChatPage();
      default:
        return _buildMainPage();
    }
  }
}
