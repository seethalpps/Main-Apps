import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:admin_app/complaint.dart';
import 'package:admin_app/district.dart';
import 'package:admin_app/feedback.dart';
import 'package:admin_app/place.dart';
import 'package:admin_app/psychologistlist.dart';
import 'package:admin_app/parentlist.dart';

// ─── Supabase client shorthand ─────────────────────────────────────────────
final _supabase = Supabase.instance.client;

// ─── Palette ──────────────────────────────────────────────────────────────────
const _bgDark = Color(0xFF0D0F14);
const _bgLight = Color(0xFFF0F4FC);
const _surfaceDark = Color(0xFF161B27);
const _surfaceLight = Color(0xFFFFFFFF);
const _surfaceAltDark = Color(0xFF1E2535);
const _surfaceAltLight = Color(0xFFF4F6FB);
const _borderDark = Color(0xFF252D3D);
const _borderLight = Color(0xFFE2E8F0);
const _accent = Color(0xFF7C6FFF);
const _green = Color(0xFF00D4AA);
const _red = Color(0xFFFF5A6E);
const _amber = Color(0xFFFFB347);
const _blue = Color(0xFF38BDF8);
const _textWhite = Color(0xFFF0F2F8);
const _textDark = Color(0xFF1A202C);
const _subDark = Color(0xFF7A8499);
const _subLight = Color(0xFF64748B);

// ─── Helpers ──────────────────────────────────────────────────────────────────
const _avatarPalette = [
  _accent,
  _green,
  _amber,
  _red,
  _blue,
  Color(0xFFE879F9),
  Color(0xFF34D399),
  Color(0xFFFBBF24),
];

Color _avatarColor(int i) => _avatarPalette[i % _avatarPalette.length];

String _initials(String? name) {
  if (name == null || name.trim().isEmpty) return '?';
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  return parts[0][0].toUpperCase();
}

// ─── Data models ──────────────────────────────────────────────────────────────
class _DashStats {
  final int psychologists, parents, children, feedbacks;
  const _DashStats({
    required this.psychologists,
    required this.parents,
    required this.children,
    required this.feedbacks,
  });
}

class _LoginPoint {
  final String day;
  final int parents, psychologists;
  const _LoginPoint(this.day, this.parents, this.psychologists);
}

class _LeavePoint {
  final String month;
  final int leaves;
  const _LeavePoint(this.month, this.leaves);
}

class _PsyRow {
  final String name, qualification, status, initials;
  final int sessions;
  final Color color;
  const _PsyRow({
    required this.name,
    required this.qualification,
    required this.status,
    required this.sessions,
    required this.initials,
    required this.color,
  });
}

class _ParentRow {
  final String name, childName, joined, status, initials;
  final Color color;
  const _ParentRow({
    required this.name,
    required this.childName,
    required this.joined,
    required this.status,
    required this.initials,
    required this.color,
  });
}

class _ApptSeg {
  final String label;
  final int count;
  final Color color;
  const _ApptSeg(this.label, this.count, this.color);
}

// ─── Nav item ─────────────────────────────────────────────────────────────────
class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem(this.icon, this.label);
}

// ─── Dashboard ────────────────────────────────────────────────────────────────
class Dashboard extends StatefulWidget {
  const Dashboard({super.key});
  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int _selectedNav = 0;
  bool _darkMode = true;
  bool _loading = true;
  String? _error;

  _DashStats _stats = const _DashStats(
    psychologists: 0,
    parents: 0,
    children: 0,
    feedbacks: 0,
  );
  List<_LoginPoint> _loginData = [];
  List<_LeavePoint> _leaveData = [];
  List<_PsyRow> _recentPsy = [];
  List<_ParentRow> _recentPar = [];
  List<_ApptSeg> _apptSegs = [];
  int _totalAppt = 0;
  int _totalLeaves = 0;

  static const _navItems = [
    _NavItem(Icons.dashboard_rounded, 'Overview'),
    _NavItem(Icons.psychology_rounded, 'Psychologists'),
    _NavItem(Icons.people_alt_rounded, 'Parents'),
    _NavItem(Icons.location_city_rounded, 'Districts'),
    _NavItem(Icons.place_rounded, 'Places'),
    _NavItem(Icons.feedback_rounded, 'Feedback'),
    _NavItem(Icons.report_problem_rounded, 'Complaints'),
  ];

  // ── Theme getters ──────────────────────────────────────────────────────────
  Color get _bg => _darkMode ? _bgDark : _bgLight;
  Color get _surface => _darkMode ? _surfaceDark : _surfaceLight;
  Color get _surfaceAlt => _darkMode ? _surfaceAltDark : _surfaceAltLight;
  Color get _border => _darkMode ? _borderDark : _borderLight;
  Color get _text => _darkMode ? _textWhite : _textDark;
  Color get _sub => _darkMode ? _subDark : _subLight;

  // ── Sidebar theme ──────────────────────────────────────────────────────────
  Color get _sidebarBg =>
      _darkMode ? const Color(0xFF111420) : const Color(0xFFEEF1F8);
  Color get _sidebarBord =>
      _darkMode ? const Color(0xFF1E2535) : const Color(0xFFD0D7E8);
  Color get _navInactive =>
      _darkMode ? const Color(0xFF7A8499) : const Color(0xFF64748B);
  Color get _userCard =>
      _darkMode ? const Color(0xFF1E2535) : const Color(0xFFDDE3F0);
  Color get _userName => _darkMode ? Colors.white : const Color(0xFF1A202C);

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  // ── Load all data ──────────────────────────────────────────────────────────
  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await Future.wait([
        _loadStats(),
        _loadApptSegments(),
        _loadLoginData(),
        _loadLeaveData(),
        _loadRecentPsy(),
        _loadRecentParents(),
      ]);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Count rows from each table
  Future<void> _loadStats() async {
    final r = await Future.wait([
      _supabase
          .from('tbl_psychologist')
          .select('psychologist_id')
          .count(CountOption.exact),
      _supabase.from('tbl_parent').select('parent_id').count(CountOption.exact),
      _supabase.from('tbl_child').select('child_id').count(CountOption.exact),
      _supabase
          .from('tbl_feedback')
          .select('feedback_id')
          .count(CountOption.exact),
    ]);
    setState(
      () => _stats = _DashStats(
        psychologists: r[0].count ?? 0,
        parents: r[1].count ?? 0,
        children: r[2].count ?? 0,
        feedbacks: r[3].count ?? 0,
      ),
    );
  }

  // Appointment status breakdown
  // status: 0=Pending, 1=Active/Confirmed, 2=Completed, 3=Cancelled
  Future<void> _loadApptSegments() async {
    final data = await _supabase
        .from('tbl_appointment')
        .select('appointment_status');

    int pending = 0, active = 0, completed = 0, cancelled = 0;
    for (final row in data as List) {
      switch (row['appointment_status'] ?? 0) {
        case 0:
          pending++;
          break;
        case 1:
          active++;
          break;
        case 2:
          completed++;
          break;
        case 3:
          cancelled++;
          break;
      }
    }
    final total = pending + active + completed + cancelled;
    setState(() {
      _totalAppt = total;
      _apptSegs = total == 0
          ? [const _ApptSeg('No Data', 1, _subDark)]
          : [
              _ApptSeg('Active', active, _accent),
              _ApptSeg('Completed', completed, _green),
              _ApptSeg('Pending', pending, _amber),
              _ApptSeg('Cancelled', cancelled, _red),
            ];
    });
  }

  // Weekly activity proxy: parent bookings + psychologist availability creation
  Future<void> _loadLoginData() async {
    final cutoff = DateTime.now()
        .subtract(const Duration(days: 30))
        .toIso8601String()
        .substring(0, 10);

    final apptData = await _supabase
        .from('tbl_appointment')
        .select('booking_date')
        .gte('booking_date', cutoff);
    final availData = await _supabase
        .from('tbl_availability')
        .select('created_at')
        .gte('created_at', cutoff);

    final parDow = List<int>.filled(7, 0);
    final psyDow = List<int>.filled(7, 0);

    for (final row in apptData as List) {
      final d = DateTime.tryParse(row['booking_date'] ?? '');
      if (d != null) parDow[d.weekday - 1]++;
    }
    for (final row in availData as List) {
      final d = DateTime.tryParse(row['created_at'] ?? '');
      if (d != null) psyDow[d.weekday - 1]++;
    }

    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    setState(
      () => _loginData = List.generate(
        7,
        (i) => _LoginPoint(days[i], parDow[i], psyDow[i]),
      ),
    );
  }

  // Leave requests grouped by month
  Future<void> _loadLeaveData() async {
    final data = await _supabase.from('tbl_leave').select('leave_date');

    final counts = <int, int>{};
    for (final row in data as List) {
      final d = DateTime.tryParse(row['leave_date'] ?? '');
      if (d != null) counts[d.month] = (counts[d.month] ?? 0) + 1;
    }

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    List<_LeavePoint> pts = [
      for (int m = 1; m <= 12; m++)
        if (counts.containsKey(m)) _LeavePoint(months[m - 1], counts[m]!),
    ];
    if (pts.isEmpty) pts = List.generate(8, (i) => _LeavePoint(months[i], 0));

    setState(() {
      _totalLeaves = (data as List).length;
      _leaveData = pts.length > 8 ? pts.sublist(pts.length - 8) : pts;
    });
  }

  // 4 most recently added psychologists + their appointment count
  Future<void> _loadRecentPsy() async {
    final data = await _supabase
        .from('tbl_psychologist')
        .select(
          'psychologist_id, psychologist_name, psychologist_qualification, psychologist_status',
        )
        .order('created_at', ascending: false)
        .limit(4);

    final rows = <_PsyRow>[];
    for (int i = 0; i < (data as List).length; i++) {
      final p = data[i];
      final id = p['psychologist_id'] as String;

      final apptResp = await _supabase
          .from('tbl_appointment')
          .select('appointment_id')
          .eq('psychologist_id', id)
          .count(CountOption.exact);

      rows.add(
        _PsyRow(
          name: p['psychologist_name'] ?? 'Unknown',
          qualification: p['psychologist_qualification'] ?? 'N/A',
          status: (p['psychologist_status'] ?? 0) == 1 ? 'Active' : 'Inactive',
          sessions: apptResp.count ?? 0,
          initials: _initials(p['psychologist_name']),
          color: _avatarColor(i),
        ),
      );
    }
    setState(() => _recentPsy = rows);
  }

  // 4 most recently registered parents + first child name
  Future<void> _loadRecentParents() async {
    final data = await _supabase
        .from('tbl_parent')
        .select('parent_id, parent_name, parent_status, created_at')
        .order('created_at', ascending: false)
        .limit(4);

    final rows = <_ParentRow>[];
    for (int i = 0; i < (data as List).length; i++) {
      final p = data[i];
      final pid = p['parent_id'] as String;

      final childData = await _supabase
          .from('tbl_child')
          .select('child_name')
          .eq('parent_id', pid)
          .limit(1);

      final childName = (childData as List).isNotEmpty
          ? (childData[0]['child_name'] ?? 'No child')
          : 'No child';

      String joined = '';
      final d = DateTime.tryParse(p['created_at'] ?? '');
      if (d != null) {
        const ms = [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec',
        ];
        joined = '${ms[d.month - 1]} ${d.day}';
      }

      rows.add(
        _ParentRow(
          name: p['parent_name'] ?? 'Unknown',
          childName: childName,
          joined: joined,
          status: (p['parent_status'] ?? 0) == 1 ? 'Active' : 'Inactive',
          initials: _initials(p['parent_name']),
          color: _avatarColor(i),
        ),
      );
    }
    setState(() => _recentPar = rows);
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  BUILD
  // ══════════════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Row(
        children: [
          _buildSidebar(),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  // ── Content router ─────────────────────────────────────────────────────────
  Widget _buildContent() {
    switch (_selectedNav) {
      case 1:
        return const Psychologistlist();
      case 2:
        return const Parentlist();
      case 3:
        return const District();
      case 4:
        return const Place();
      case 5:
        return const FeedbackPage();
      case 6:
        return const Complaint();
      default:
        return _buildMain();
    }
  }

  // ── SIDEBAR ────────────────────────────────────────────────────────────────
  Widget _buildSidebar() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 210,
      decoration: BoxDecoration(
        color: _sidebarBg,
        border: Border(right: BorderSide(color: _sidebarBord, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 26, 20, 28),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [_accent, _red],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x557C6FFF),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text('⚡', style: TextStyle(fontSize: 16)),
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MindBridge',
                      style: TextStyle(
                        color: _userName,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                      ),
                    ),
                    Text(
                      'ADMIN CONSOLE',
                      style: TextStyle(
                        color: _navInactive,
                        fontSize: 8.5,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Nav items
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _navItems.length,
              itemBuilder: (_, i) {
                final active = i == _selectedNav;
                return GestureDetector(
                  onTap: () => setState(() => _selectedNav = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: const EdgeInsets.only(bottom: 3),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: active
                          ? _accent.withOpacity(0.13)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: active
                            ? _accent.withOpacity(0.3)
                            : Colors.transparent,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _navItems[i].icon,
                          size: 17,
                          color: active ? _accent : _navInactive,
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Text(
                            _navItems[i].label,
                            style: TextStyle(
                              color: active ? _accent : _navInactive,
                              fontSize: 13,
                              fontWeight: active
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                        if (active)
                          Container(
                            width: 5,
                            height: 5,
                            decoration: const BoxDecoration(
                              color: _accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // User card
          Padding(
            padding: const EdgeInsets.all(14),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: _userCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(colors: [_accent, _red]),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Text(
                        'AK',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Alex Kim',
                          style: TextStyle(
                            color: _userName,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Super Admin',
                          style: TextStyle(color: _navInactive, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.more_vert_rounded, color: _navInactive, size: 15),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── MAIN SHELL ─────────────────────────────────────────────────────────────
  Widget _buildMain() {
    return Column(
      children: [
        _buildTopBar(),
        Expanded(
          child: _loading
              ? Center(child: CircularProgressIndicator(color: _accent))
              : _error != null
              ? _buildErrorView()
              : _buildBody(),
        ),
      ],
    );
  }

  Widget _buildErrorView() => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline_rounded, color: _red, size: 52),
          const SizedBox(height: 14),
          Text(
            'Failed to load data',
            style: TextStyle(
              color: _text,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _error!,
            style: TextStyle(color: _sub, fontSize: 12),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _loadAll,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _accent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildBody() => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(26, 22, 26, 30),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title row
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dashboard Overview',
                    style: TextStyle(
                      color: _text,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Live data · Supabase',
                    style: TextStyle(color: _sub, fontSize: 12),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: _loadAll,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: _accent.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _accent.withOpacity(0.3), width: 1),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.refresh_rounded, color: _accent, size: 15),
                    SizedBox(width: 6),
                    Text(
                      'Refresh',
                      style: TextStyle(
                        color: _accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),

        _buildStatCards(),
        const SizedBox(height: 20),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 3, child: _buildLoginChart()),
            const SizedBox(width: 16),
            Expanded(flex: 2, child: _buildDonutChart()),
          ],
        ),
        const SizedBox(height: 18),

        _buildLeaveChart(),
        const SizedBox(height: 18),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildRecentPsyWidget()),
            const SizedBox(width: 16),
            Expanded(child: _buildRecentParentsWidget()),
          ],
        ),
      ],
    ),
  );

  // ── TOP BAR ────────────────────────────────────────────────────────────────
  Widget _buildTopBar() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 26),
      decoration: BoxDecoration(
        color: _surface,
        border: Border(bottom: BorderSide(color: _border, width: 1)),
      ),
      child: Row(
        children: [
          // Search bar
          Expanded(
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: _surfaceAlt,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _border, width: 1),
              ),
              child: Row(
                children: [
                  Icon(Icons.search_rounded, color: _sub, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'Search anything...',
                    style: TextStyle(color: _sub, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),

          // Notification bell
          Stack(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: _surfaceAlt,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _border, width: 1),
                ),
                child: Icon(
                  Icons.notifications_none_rounded,
                  color: _sub,
                  size: 18,
                ),
              ),
              Positioned(
                right: 7,
                top: 7,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: _red,
                    shape: BoxShape.circle,
                    border: Border.all(color: _surface, width: 1.5),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),

          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _surfaceAlt,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _border, width: 1),
            ),
            child: Icon(Icons.help_outline_rounded, color: _sub, size: 18),
          ),
          const SizedBox(width: 12),

          // Dark / Light toggle
          GestureDetector(
            onTap: () => setState(() => _darkMode = !_darkMode),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: _darkMode
                    ? const Color(0xFF1E2535)
                    : const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _border, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 32,
                    height: 18,
                    decoration: BoxDecoration(
                      color: _darkMode ? _accent : const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Stack(
                      children: [
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 250),
                          left: _darkMode ? 17 : 3,
                          top: 3,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _darkMode ? '🌙  Dark' : '☀️  Light',
                    style: TextStyle(
                      color: _text,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── STAT CARDS ─────────────────────────────────────────────────────────────
  Widget _buildStatCards() {
    final cards = [
      (
        title: 'Psychologists',
        value: _stats.psychologists,
        emoji: '🧠',
        color: _accent,
        max: 200,
      ),
      (
        title: 'Parents',
        value: _stats.parents,
        emoji: '👨‍👩‍👧',
        color: _green,
        max: 1000,
      ),
      (
        title: 'Children',
        value: _stats.children,
        emoji: '🧒',
        color: _amber,
        max: 1000,
      ),
      (
        title: 'Feedbacks',
        value: _stats.feedbacks,
        emoji: '💬',
        color: _red,
        max: 500,
      ),
    ];

    return Row(
      children: cards.asMap().entries.map((e) {
        final c = e.value;
        final isLast = e.key == cards.length - 1;
        final progress = (c.value / c.max).clamp(0.0, 1.0);
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: isLast ? 0 : 14),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _border, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        c.title,
                        style: TextStyle(
                          color: _sub,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: c.color.withOpacity(0.13),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            c.emoji,
                            style: const TextStyle(fontSize: 18),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${c.value}',
                    style: TextStyle(
                      color: _text,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: _surfaceAlt,
                      valueColor: AlwaysStoppedAnimation(c.color),
                      minHeight: 3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ── LOGIN / ACTIVITY BAR CHART ─────────────────────────────────────────────
  Widget _buildLoginChart() {
    if (_loginData.isEmpty)
      return _emptyCard('Weekly Activity', 'No data available');

    final maxVal = _loginData
        .map(
          (d) => [d.parents, d.psychologists].reduce((a, b) => a > b ? a : b),
        )
        .reduce((a, b) => a > b ? a : b)
        .toDouble();
    final safeMax = maxVal == 0 ? 1.0 : maxVal;
    const barH = 150.0;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Weekly Activity',
                    style: TextStyle(
                      color: _text,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Parent bookings & psychologist slots (30 days)',
                    style: TextStyle(color: _sub, fontSize: 11),
                  ),
                ],
              ),
              Row(
                children: [
                  _Legend(color: _green, label: 'Parents'),
                  const SizedBox(width: 12),
                  _Legend(color: _accent, label: 'Psychologists'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: barH + 24,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: _loginData
                  .map(
                    (d) => Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                // Parents bar
                                Expanded(
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 700),
                                    height: (d.parents / safeMax) * barH,
                                    constraints: const BoxConstraints(
                                      minHeight: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        begin: Alignment.bottomCenter,
                                        end: Alignment.topCenter,
                                        colors: [_green, Color(0x8800D4AA)],
                                      ),
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(4),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 2),
                                // Psychologists bar
                                Expanded(
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 700),
                                    height: (d.psychologists / safeMax) * barH,
                                    constraints: const BoxConstraints(
                                      minHeight: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        begin: Alignment.bottomCenter,
                                        end: Alignment.topCenter,
                                        colors: [_accent, Color(0x887C6FFF)],
                                      ),
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(4),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              d.day,
                              style: TextStyle(color: _sub, fontSize: 10.5),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ── APPOINTMENT DONUT ──────────────────────────────────────────────────────
  Widget _buildDonutChart() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Appointment Status',
            style: TextStyle(
              color: _text,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'From tbl_appointment',
            style: TextStyle(color: _sub, fontSize: 11),
          ),
          const SizedBox(height: 20),
          Center(
            child: SizedBox(
              width: 130,
              height: 130,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size(130, 130),
                    painter: _DonutPainter(
                      segments: _totalAppt == 0
                          ? [(1.0, _surfaceAlt)]
                          : _apptSegs
                                .map((s) => (s.count / _totalAppt, s.color))
                                .toList(),
                      bg: _surface,
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Total',
                        style: TextStyle(color: _sub, fontSize: 10),
                      ),
                      Text(
                        '$_totalAppt',
                        style: TextStyle(
                          color: _text,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          ..._apptSegs.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Row(
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: s.color,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      s.label,
                      style: TextStyle(color: _sub, fontSize: 12),
                    ),
                  ),
                  Text(
                    _totalAppt == 0
                        ? '0%'
                        : '${(s.count / _totalAppt * 100).toStringAsFixed(0)}%',
                    style: TextStyle(
                      color: _text,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── LEAVE CHART ────────────────────────────────────────────────────────────
  Widget _buildLeaveChart() {
    if (_leaveData.isEmpty)
      return _emptyCard('Leave Frequency', 'No leave data found');

    final maxVal = _leaveData
        .map((d) => d.leaves)
        .reduce((a, b) => a > b ? a : b)
        .toDouble();
    final safeMax = maxVal == 0 ? 1.0 : maxVal;
    const barH = 120.0;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Psychologist Leave Frequency',
                    style: TextStyle(
                      color: _text,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'From tbl_leave · grouped by month',
                    style: TextStyle(color: _sub, fontSize: 11),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _amber.withOpacity(0.13),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _amber.withOpacity(0.3), width: 1),
                ),
                child: Text(
                  '$_totalLeaves Total',
                  style: const TextStyle(
                    color: _amber,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: barH + 36,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: _leaveData
                  .map(
                    (d) => Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '${d.leaves}',
                              style: const TextStyle(
                                color: _amber,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 700),
                              height: (d.leaves / safeMax) * barH,
                              constraints: const BoxConstraints(minHeight: 4),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [_amber, Color(0x88FF5A6E)],
                                ),
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(5),
                                ),
                              ),
                            ),
                            const SizedBox(height: 7),
                            Text(
                              d.month,
                              style: TextStyle(color: _sub, fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ── RECENT PSYCHOLOGISTS ───────────────────────────────────────────────────
  Widget _buildRecentPsyWidget() {
    return Container(
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border, width: 1),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 16, 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Psychologists',
                  style: TextStyle(
                    color: _text,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => _selectedNav = 1),
                  child: _ViewAllBtn(color: _accent),
                ),
              ],
            ),
          ),
          Divider(color: _border, height: 1),
          if (_recentPsy.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'No data',
                style: TextStyle(color: _sub, fontSize: 12),
              ),
            )
          else
            ..._recentPsy.asMap().entries.map((e) {
              final p = e.value;
              final last = e.key == _recentPsy.length - 1;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        // Avatar
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: p.color.withOpacity(0.15),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: p.color.withOpacity(0.4),
                              width: 1.5,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              p.initials,
                              style: TextStyle(
                                color: p.color,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.name,
                                style: TextStyle(
                                  color: _text,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                p.qualification,
                                style: TextStyle(color: _sub, fontSize: 11),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: (p.status == 'Active' ? _green : _amber)
                                    .withOpacity(0.13),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                p.status,
                                style: TextStyle(
                                  color: p.status == 'Active' ? _green : _amber,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${p.sessions} appts',
                              style: TextStyle(color: _sub, fontSize: 10),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (!last) Divider(color: _border, height: 1),
                ],
              );
            }),
        ],
      ),
    );
  }

  // ── RECENT PARENTS ─────────────────────────────────────────────────────────
  Widget _buildRecentParentsWidget() {
    return Container(
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border, width: 1),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 16, 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Parents',
                  style: TextStyle(
                    color: _text,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => _selectedNav = 2),
                  child: _ViewAllBtn(color: _green),
                ),
              ],
            ),
          ),
          Divider(color: _border, height: 1),
          if (_recentPar.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'No data',
                style: TextStyle(color: _sub, fontSize: 12),
              ),
            )
          else
            ..._recentPar.asMap().entries.map((e) {
              final p = e.value;
              final last = e.key == _recentPar.length - 1;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: p.color.withOpacity(0.15),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: p.color.withOpacity(0.4),
                              width: 1.5,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              p.initials,
                              style: TextStyle(
                                color: p.color,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.name,
                                style: TextStyle(
                                  color: _text,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                'Child: ${p.childName}',
                                style: TextStyle(color: _sub, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: (p.status == 'Active' ? _green : _red)
                                    .withOpacity(0.13),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                p.status,
                                style: TextStyle(
                                  color: p.status == 'Active' ? _green : _red,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Joined ${p.joined}',
                              style: TextStyle(color: _sub, fontSize: 10),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (!last) Divider(color: _border, height: 1),
                ],
              );
            }),
        ],
      ),
    );
  }

  // ── Shared empty card ──────────────────────────────────────────────────────
  Widget _emptyCard(String title, String message) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: _surface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: _border, width: 1),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: _text,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: Text(message, style: TextStyle(color: _sub, fontSize: 12)),
        ),
        const SizedBox(height: 20),
      ],
    ),
  );
}

// ─── Shared helper widgets ────────────────────────────────────────────────────
class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(color: _subDark, fontSize: 11)),
    ],
  );
}

class _ViewAllBtn extends StatelessWidget {
  final Color color;
  const _ViewAllBtn({required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: color.withOpacity(0.13),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: color.withOpacity(0.3), width: 1),
    ),
    child: Text(
      'View All',
      style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
    ),
  );
}

// ─── Donut painter ────────────────────────────────────────────────────────────
class _DonutPainter extends CustomPainter {
  final List<(double, Color)> segments;
  final Color bg;
  const _DonutPainter({required this.segments, required this.bg});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2, cy = size.height / 2, r = size.width / 2;
    const innerFrac = 0.62;
    double start = -1.5708;

    for (final (frac, color) in segments) {
      final sweep = frac * 6.2832;
      canvas.drawArc(
        Rect.fromCircle(
          center: Offset(cx, cy),
          radius: r * (1 - (1 - innerFrac) / 2),
        ),
        start,
        sweep - 0.05,
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * (1 - innerFrac)
          ..strokeCap = StrokeCap.butt,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => old.segments != segments;
}

// ─── App entry ────────────────────────────────────────────────────────────────
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'YOUR_SUPABASE_URL', // ← replace
    anonKey: 'YOUR_SUPABASE_ANON_KEY', // ← replace
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => const MaterialApp(
    title: 'MindBridge Admin',
    debugShowCheckedModeBanner: false,
    home: Dashboard(),
  );
}
