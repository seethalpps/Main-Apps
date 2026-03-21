import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:url_launcher/url_launcher.dart';

class Childprofile extends StatefulWidget {
  final String childId;
  final String childName; // Add this field

  const Childprofile({
    super.key,
    required this.childId,
    required this.childName, // Make this required
  });

  @override
  State<Childprofile> createState() => _ChildprofileState();
}

class _ChildprofileState extends State<Childprofile>
    with SingleTickerProviderStateMixin {
  final SupabaseClient supabase = Supabase.instance.client;

  // ── Soft Lavender Palette ──────────────────────────────────────────────────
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
  static const Color success = Color(0xFF4CAF50);

  Map<String, dynamic>? childData;
  List<BarChartGroupData> barGroups = [];
  Map<int, String> activityLabels = {};
  Map<String, int> rawStats = {};
  bool _isLoading = true;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _fetchFullChildData();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _fetchFullChildData() async {
    setState(() => _isLoading = true);
    try {
      // 1. Fetch Child Profile details
      final childResp = await supabase
          .from('tbl_child')
          .select()
          .eq('child_id', widget.childId)
          .single();

      // 2. Fetch Activity Data for Bar Chart
      final activityResp = await supabase
          .from('tbl_activity')
          .select('activity_category, activity_duration')
          .eq('child_id', widget.childId);

      // 3. Process data for Bar Chart (Category-wise grouping)
      Map<String, int> stats = {};
      for (var row in activityResp) {
        String cat = row['activity_category'] ?? "Other";
        // Safe parsing: String/Int to Int
        int dur = int.tryParse(row['activity_duration'].toString()) ?? 0;
        stats[cat] = (stats[cat] ?? 0) + dur;
      }

      Map<int, String> tempLabels = {};
      int i = 0;
      stats.forEach((name, _) {
        tempLabels[i] = name;
        i++;
      });

      setState(() {
        childData = childResp;
        rawStats = stats;
        activityLabels = tempLabels;
        _isLoading = false;
      });

      _rebuildBarGroups();
      _animController.forward(from: 0);
    } catch (e) {
      debugPrint("Fetch Error: $e");
      setState(() => _isLoading = false);
    }
  }

  void _rebuildBarGroups() {
    if (rawStats.isEmpty) return;

    double maxRaw = rawStats.values.reduce((a, b) => a > b ? a : b).toDouble();
    List<BarChartGroupData> tempGroups = [];
    int index = 0;

    rawStats.forEach((name, totalMinutes) {
      tempGroups.add(
        BarChartGroupData(
          x: index,
          barRods: [
            BarChartRodData(
              toY: totalMinutes.toDouble(),
              gradient: const LinearGradient(
                colors: [medium, primary],
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
              ),
              width: 20,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(8),
              ),
              backDrawRodData: BackgroundBarChartRodData(
                show: true,
                toY: maxRaw * 1.25,
                color: soft.withOpacity(0.3),
              ),
            ),
          ],
        ),
      );
      index++;
    });

    setState(() => barGroups = tempGroups);
  }

  @override
  Widget build(BuildContext context) {
    final name = childData?['child_name'] ?? "Child Profile";
    final initials = name
        .split(' ')
        .map((e) => e.isNotEmpty ? e[0] : '')
        .take(2)
        .join()
        .toUpperCase();

    return Scaffold(
      backgroundColor: background,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: primary))
          : FadeTransition(
              opacity: _fadeAnim,
              child: CustomScrollView(
                slivers: [
                  _buildSliverAppBar(name, initials),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 28),
                          _buildSectionRule("ACTIVITY BREAKDOWN"),
                          const SizedBox(height: 16),
                          _buildBarChartContainer(),
                          const SizedBox(height: 32),
                          _buildSectionRule("CLINICAL PROFILE"),
                          const SizedBox(height: 16),
                          _buildDetailsCard(),
                          const SizedBox(height: 60),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSliverAppBar(String name, String initials) {
    return SliverAppBar(
      expandedHeight: 240,
      pinned: true,
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new_rounded,
          color: primary,
          size: 20,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [medium, primary]),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: primary.withOpacity(0.2),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  initials,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              name,
              style: GoogleFonts.playfairDisplay(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: inkDark,
              ),
            ),
            Text(
              childData?['child_gender'] ?? "Profile",
              style: const TextStyle(
                color: inkMuted,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBarChartContainer() {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: rule),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: barGroups.isEmpty
          ? const Center(
              child: Text(
                "No activity data found",
                style: TextStyle(color: inkMuted),
              ),
            )
          : BarChart(
              BarChartData(
                barGroups: barGroups,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (val, meta) => Text(
                        val.toInt().toString(),
                        style: const TextStyle(fontSize: 10, color: inkMuted),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (val, meta) => Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          activityLabels[val.toInt()] ?? '',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: inkMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildDetailsCard() {
    final docUrl = childData?['medical_docs'] ?? childData?['child_docs'];

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: rule),
      ),
      child: Column(
        children: [
          _detailRow(
            Icons.cake_outlined,
            "Birthday",
            childData?['child_dob'] ?? "N/A",
          ),
          const Divider(color: rule, height: 28),
          _detailRow(
            Icons.description_outlined,
            "Health Notes",
            childData?['child_notes'] ?? "No clinical notes.",
          ),

          if (docUrl != null && docUrl.toString().isNotEmpty) ...[
            const Divider(color: rule, height: 28),
            _buildDocButton(docUrl.toString()),
          ],
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: primary, size: 22),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: inkMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: inkDark,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDocButton(String url) {
    return GestureDetector(
      onTap: () async {
        final uri = Uri.parse(url.trim());
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F5E9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: success.withOpacity(0.2)),
        ),
        child: const Row(
          children: [
            Icon(Icons.description_rounded, color: success, size: 24),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Medical Document",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: inkDark,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    "Tap to view report",
                    style: TextStyle(
                      color: success,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.open_in_new_rounded, color: success, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionRule(String label) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w900,
            color: inkMuted,
            letterSpacing: 2.0,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(child: Divider(color: rule)),
      ],
    );
  }
}
