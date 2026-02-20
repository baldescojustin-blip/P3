import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'login.dart';
import '../main.dart';

/// Mock data models — replace with real Supabase queries
class _ReportSummary {
  final String id;
  final String description;
  final String category;   // e.g. "Flooding", "Road Obstruction"
  final String severity;   // "Critical" | "High" | "Moderate" | "Low"
  final String status;     // "Pending" | "Responded" | "Resolved"
  final DateTime submittedAt;

  const _ReportSummary({
    required this.id,
    required this.description,
    required this.category,
    required this.severity,
    required this.status,
    required this.submittedAt,
  });
}

// ─── Sample mock reports ───────────────────────────────────────────────────────
final _mockReports = [
  _ReportSummary(
    id: 'RPT-001',
    description: 'Mataas na baha sa Purok 3, hindi makalusot ang mga sasakyan.',
    category: 'Flooding',
    severity: 'Critical',
    status: 'Pending',
    submittedAt: DateTime.now().subtract(const Duration(minutes: 12)),
  ),
  _ReportSummary(
    id: 'RPT-002',
    description: 'Nabagsak na puno sa kalsada papunta sa barangay hall.',
    category: 'Road Obstruction',
    severity: 'High',
    status: 'Pending',
    submittedAt: DateTime.now().subtract(const Duration(minutes: 35)),
  ),
  _ReportSummary(
    id: 'RPT-003',
    description: 'Basura hindi nakuha mula Lunes, may amoy na.',
    category: 'Waste Management',
    severity: 'Moderate',
    status: 'Responded',
    submittedAt: DateTime.now().subtract(const Duration(hours: 2)),
  ),
  _ReportSummary(
    id: 'RPT-004',
    description: 'Sira ang ilaw sa estero road, madilim sa gabi.',
    category: 'Public Safety',
    severity: 'Low',
    status: 'Resolved',
    submittedAt: DateTime.now().subtract(const Duration(hours: 5)),
  ),
];

// ─── Dashboard ────────────────────────────────────────────────────────────────
class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  String _username = 'User';
  String _fullName = '';
  bool   _loading  = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  void _loadUser() async {
    final data = AuthService.getUserData();
    setState(() {
      if (data != null) {
        _username = data['username'] ?? 'User';
        _fullName = '${data['first_name'] ?? ''} ${data['last_name'] ?? ''}'.trim();
      }
      _loading = false;
    });
  }

  void _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const Login()),
    );
  }

  // ── Severity helpers ──────────────────────────────────────────────────────
  Color _severityColor(String severity) {
    return switch (severity) {
      'Critical' => AppColors.red,
      'High'     => AppColors.amber,
      'Moderate' => const Color(0xFF2563EB),
      _          => AppColors.green,
    };
  }

  IconData _severityIcon(String severity) {
    return switch (severity) {
      'Critical' => Icons.warning_rounded,
      'High'     => Icons.report_problem_outlined,
      'Moderate' => Icons.info_outline,
      _          => Icons.check_circle_outline,
    };
  }

  Color _statusColor(String status) {
    return switch (status) {
      'Resolved'  => AppColors.green,
      'Responded' => AppColors.blue,
      _           => const Color(0xFF64748B),
    };
  }

  // ── Counters ──────────────────────────────────────────────────────────────
  int get _pendingCount   => _mockReports.where((r) => r.status == 'Pending').length;
  int get _criticalCount  => _mockReports.where((r) => r.severity == 'Critical').length;
  int get _resolvedCount  => _mockReports.where((r) => r.status == 'Resolved').length;

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TriageNaga'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_outlined),
            tooltip: 'Notifications',
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            tooltip: 'Sign out',
            onPressed: _logout,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async => setState(() {}),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Greeting ──────────────────────────────────────────
                    _GreetingCard(username: _username, fullName: _fullName),
                    const SizedBox(height: 20),

                    // ── Stats row ─────────────────────────────────────────
                    _SectionLabel(label: 'Live Overview'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _StatCard(
                          label: 'Pending',
                          value: '$_pendingCount',
                          icon: Icons.pending_outlined,
                          color: AppColors.amber,
                        ),
                        const SizedBox(width: 10),
                        _StatCard(
                          label: 'Critical',
                          value: '$_criticalCount',
                          icon: Icons.warning_rounded,
                          color: AppColors.red,
                        ),
                        const SizedBox(width: 10),
                        _StatCard(
                          label: 'Resolved',
                          value: '$_resolvedCount',
                          icon: Icons.check_circle_outline,
                          color: AppColors.green,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // ── ML Model status card ───────────────────────────────
                    _MLStatusCard(),
                    const SizedBox(height: 24),

                    // ── Recent reports ────────────────────────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const _SectionLabel(label: 'Recent Reports'),
                        TextButton(
                          onPressed: () {},
                          child: const Text(
                            'View all',
                            style: TextStyle(color: AppColors.blue, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ..._mockReports.map((r) => _ReportCard(
                          report: r,
                          severityColor: _severityColor(r.severity),
                          severityIcon: _severityIcon(r.severity),
                          statusColor: _statusColor(r.status),
                          timeAgo: _timeAgo(r.submittedAt),
                        )),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),

      // ── FAB: submit new report ─────────────────────────────────────────────
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // TODO: navigate to SubmitReport screen
        },
        backgroundColor: AppColors.navy,
        icon: const Icon(Icons.add_circle_outline, color: Colors.white),
        label: const Text(
          'Submit Report',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

// ─── Sub-widgets ──────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) => Text(
        label.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Color(0xFF94A3B8),
          letterSpacing: 1.4,
        ),
      );
}

class _GreetingCard extends StatelessWidget {
  final String username;
  final String fullName;
  const _GreetingCard({required this.username, required this.fullName});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: Colors.white12,
            child: Text(
              username.isNotEmpty ? username[0].toUpperCase() : 'U',
              style: const TextStyle(
                fontSize: 22,
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, @$username',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (fullName.isNotEmpty)
                  Text(
                    fullName,
                    style: const TextStyle(color: Colors.white60, fontSize: 13),
                  ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.amber.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.amber.withOpacity(0.5)),
                  ),
                  child: const Text(
                    'Brgy. Triangulo · BDRRMC',
                    style: TextStyle(fontSize: 11, color: AppColors.amber, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _MLStatusCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.psychology_outlined, color: AppColors.blue, size: 20),
              SizedBox(width: 8),
              Text(
                'ML TRIAGE MODEL',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF64748B),
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              _StatusDot(color: AppColors.green),
              SizedBox(width: 6),
              Text(
                'Active — Classifying Reports',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.navy),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _ModelStat(label: 'Accuracy', value: '—')),
              const SizedBox(width: 10),
              Expanded(child: _ModelStat(label: 'Avg. Triage Time', value: '—')),
              const SizedBox(width: 10),
              Expanded(child: _ModelStat(label: 'Reports Today', value: '${_mockReports.length}')),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  final Color color;
  const _StatusDot({required this.color});

  @override
  Widget build(BuildContext context) => Container(
        width: 9, height: 9,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

class _ModelStat extends StatelessWidget {
  final String label;
  final String value;
  const _ModelStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.navy)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final _ReportSummary report;
  final Color  severityColor;
  final IconData severityIcon;
  final Color  statusColor;
  final String timeAgo;

  const _ReportCard({
    required this.report,
    required this.severityColor,
    required this.severityIcon,
    required this.statusColor,
    required this.timeAgo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                children: [
                  // Severity badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: severityColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: severityColor.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(severityIcon, size: 12, color: severityColor),
                        const SizedBox(width: 4),
                        Text(
                          report.severity.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: severityColor,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Category chip
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      report.category,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    timeAgo,
                    style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Description
              Text(
                report.description,
                style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B), height: 1.4),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),
              // Footer row
              Row(
                children: [
                  Text(
                    report.id,
                    style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontFamily: 'monospace'),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      report.status.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}