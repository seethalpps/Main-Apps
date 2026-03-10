import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:psychologist_app/viewparent.dart';
import 'chat_page.dart';

class Myappointments extends StatefulWidget {
  const Myappointments({super.key});

  @override
  State<Myappointments> createState() => _MyappointmentsState();
}

class _MyappointmentsState extends State<Myappointments>
    with TickerProviderStateMixin {
  final SupabaseClient supabase = Supabase.instance.client;

  List<Map<String, dynamic>> upcomingAppointments = [];
  List<Map<String, dynamic>> previousAppointments = [];
  bool _isLoading = true;

  late TabController _tabController;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  // ── Soft Lavender Palette ────────────────────────────────────────────────────
  static const Color deep = Color(0xFF2D1B5E);
  static const Color primary = Color(0xFF7B5EA7);
  static const Color medium = Color(0xFFA688D4);
  static const Color soft = Color(0xFFD4C4EE);
  static const Color background = Color(0xFFF0EBF9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color inkDark = Color(0xFF2D1B5E);
  static const Color inkMuted = Color(0xFF7B6A9A);
  static const Color rule = Color(0xFFE6DDF5);
  static const Color danger = Color(0xFF9B3A5A);
  static const Color success = Color(0xFF3D9A6B);
  // ────────────────────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    fetchAppointments();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> fetchAppointments() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;
      final response = await supabase
          .from('tbl_appointment')
          .select('*, parent:tbl_parent(*)')
          .eq('psychologist_id', user.id)
          .order('appointment_date', ascending: true);

      final now = DateTime.now();
      final todayStr = DateFormat('yyyy-MM-dd').format(now);
      final data = response as List<dynamic>;

      if (mounted) {
        setState(() {
          upcomingAppointments = data
              .where((a) {
                final d = a['appointment_date'];
                return DateTime.parse(d).isAfter(now) || d == todayStr;
              })
              .cast<Map<String, dynamic>>()
              .toList();
          previousAppointments = data
              .where((a) {
                final d = a['appointment_date'];
                return DateTime.parse(d).isBefore(now) && d != todayStr;
              })
              .cast<Map<String, dynamic>>()
              .toList();
          _isLoading = false;
        });
        _animController.forward(from: 0);
      }
    } catch (e) {
      debugPrint("Error fetching appointments: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteAppointment(String id) async {
    try {
      await supabase.from('tbl_appointment').delete().eq('appointment_id', id);
      if (mounted) {
        _showSnackBar("Session removed");
        fetchAppointments();
      }
    } catch (e) {
      debugPrint("Error deleting: $e");
    }
  }

  void _showSnackBar(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: isError ? danger : primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(10),
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              decoration: BoxDecoration(
                color: surface,
                shape: BoxShape.circle,
                border: Border.all(color: rule),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: primary,
                size: 15,
              ),
            ),
          ),
        ),
        title: Text(
          "My Sessions",
          style: GoogleFonts.playfairDisplay(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: inkDark,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
            child: Container(
              height: 44,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: rule),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [deep, primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: primary.withOpacity(0.22),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                labelColor: Colors.white,
                unselectedLabelColor: inkMuted,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                tabs: const [
                  Tab(text: "Upcoming"),
                  Tab(text: "Past"),
                ],
              ),
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: primary, strokeWidth: 2),
            )
          : FadeTransition(
              opacity: _fadeAnim,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildListView(
                    upcomingAppointments,
                    "No upcoming sessions",
                    true,
                  ),
                  _buildListView(
                    previousAppointments,
                    "No past sessions",
                    false,
                  ),
                ],
              ),
            ),
    );
  }

  // ─── LIST VIEW ───────────────────────────────────────────────────────────────

  Widget _buildListView(
    List<Map<String, dynamic>> list,
    String emptyMsg,
    bool canDelete,
  ) {
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: soft.withOpacity(0.4),
                shape: BoxShape.circle,
              ),
              child: Icon(
                canDelete
                    ? Icons.calendar_today_outlined
                    : Icons.history_rounded,
                size: 34,
                color: primary,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              emptyMsg,
              style: const TextStyle(
                color: inkMuted,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: fetchAppointments,
      color: primary,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 32),
        itemCount: list.length,
        itemBuilder: (context, index) {
          final appt = list[index];
          final parentData = appt['parent'];
          final appointmentId = appt['appointment_id'].toString();

          final card = GestureDetector(
            onTap: () async {
              if (parentData != null) {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => Viewparent(
                      parentData: parentData,
                      appointmentId: appointmentId,
                    ),
                  ),
                );
                if (result == true) fetchAppointments();
              }
            },
            child: _buildAppointmentCard(appt: appt, parentData: parentData),
          );

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: canDelete
                ? Dismissible(
                    key: Key(appointmentId),
                    direction: DismissDirection.endToStart,
                    confirmDismiss: (_) => _showConfirmDialog(),
                    onDismissed: (_) => _deleteAppointment(appointmentId),
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 22),
                      decoration: BoxDecoration(
                        color: danger,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.event_busy_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                          SizedBox(height: 4),
                          Text(
                            "Remove",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    child: card,
                  )
                : card,
          );
        },
      ),
    );
  }

  // ─── APPOINTMENT CARD ────────────────────────────────────────────────────────

  Widget _buildAppointmentCard({
    required Map<String, dynamic> appt,
    required Map<String, dynamic>? parentData,
  }) {
    final parentName = parentData?['parent_name'] ?? "Parent";
    final parentPhoto = parentData?['parent_photo'];
    final status = appt['appointment_status']?.toString() ?? '0';
    final type = appt['appointment_type']?.toString() ?? '0';
    final token = appt['token_number']?.toString() ?? "—";
    final date = DateFormat(
      'EEE, MMM d',
    ).format(DateTime.parse(appt['appointment_date']));
    final time = appt['appointment_time'] ?? "—";

    final initials = parentName
        .toString()
        .trim()
        .split(' ')
        .map((e) => e.isNotEmpty ? e[0] : '')
        .take(2)
        .join()
        .toUpperCase();

    // Status
    final statusMap = {
      '1': ('Accepted', success, const Color(0xFFDFF5EC)),
      '2': ('Rejected', danger, const Color(0xFFFDE8EE)),
      '0': ('Pending', const Color(0xFFB07D2A), const Color(0xFFFFF3DC)),
    };
    final (statusText, statusColor, statusBg) =
        statusMap[status] ??
        ('Pending', const Color(0xFFB07D2A), const Color(0xFFFFF3DC));

    // Type
    final isOnline = type == '1' || type.toLowerCase() == 'online';

    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: rule),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date block
            Container(
              width: 52,
              height: 58,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [deep, primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat(
                      'd',
                    ).format(DateTime.parse(appt['appointment_date'])),
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1,
                    ),
                  ),
                  Text(
                    DateFormat(
                      'MMM',
                    ).format(DateTime.parse(appt['appointment_date'])),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
<<<<<<< HEAD
            const SizedBox(width: 14),

            // Avatar
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [medium, primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(13),
              ),
              child: parentPhoto != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: Image.network(parentPhoto, fit: BoxFit.cover),
                    )
                  : Center(
                      child: Text(
                        initials,
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: surface,
                        ),
                      ),
                    ),
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    parentName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14.5,
                      color: inkDark,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.schedule_rounded,
                        size: 11,
                        color: inkMuted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "$date · $time",
                        style: const TextStyle(color: inkMuted, fontSize: 11.5),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      // Status badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(
                          statusText,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Type badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isOnline ? soft : const Color(0xFFDCEEF6),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isOnline
                                  ? Icons.videocam_outlined
                                  : Icons.location_on_outlined,
                              size: 10,
                              color: isOnline
                                  ? primary
                                  : const Color(0xFF3A7CA5),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              isOnline ? "Online" : "Offline",
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: isOnline
                                    ? primary
                                    : const Color(0xFF3A7CA5),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Right panel: token + chat
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: rule),
                  ),
                  child: Text(
                    token,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: inkDark,
                    ),
                  ),
                ),
                if (status == '1') ...[
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatPage(
                          receiverId: appt['parent_id'].toString(),
                          receiverName: parentName,
                          receiverPhoto: parentData?['parent_photo'],
                        ),
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: soft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.chat_bubble_outline_rounded,
                        color: primary,
                        size: 16,
                      ),
                    ),
                  ),
                ],
=======
            ),
            // Right Section with Actions
            Column(
              children: [
                Container(
                  width: 75,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F6FD),
                    border: const Border(left: BorderSide(color: rule)),
                  ),
                  child: Center(
                    child: Text(
                      tokenData, // Shows "TKN 10" exactly as in data
                      textAlign: TextAlign.center,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: deepPurple,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
                if (status == '1') // Accepted
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ChatPage(
                              receiverId: appt['parent_id'].toString(),
                              receiverName: parentData?['parent_name'] ?? "Parent",
                              receiverPhoto: parentData?['parent_photo'],
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.chat_bubble_outline_rounded, color: primaryPurple),
                      tooltip: "Chat with Parent",
                    ),
                  ),
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ─── CONFIRM DIALOG ──────────────────────────────────────────────────────────

  Future<bool?> _showConfirmDialog() {
    return showDialog<bool>(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: surface,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(
                  color: Color(0xFFFDE8EE),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.event_busy_rounded,
                  color: danger,
                  size: 26,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "Remove Session?",
                style: GoogleFonts.playfairDisplay(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: inkDark,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "This will permanently remove this appointment record.",
                textAlign: TextAlign.center,
                style: TextStyle(color: inkMuted, fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context, false),
                      child: Container(
                        height: 46,
                        decoration: BoxDecoration(
                          color: background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: rule),
                        ),
                        child: const Center(
                          child: Text(
                            "Keep",
                            style: TextStyle(
                              color: inkMuted,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context, true),
                      child: Container(
                        height: 46,
                        decoration: BoxDecoration(
                          color: danger,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Text(
                            "Remove",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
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
