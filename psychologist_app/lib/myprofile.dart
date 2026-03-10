import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart'; // Required for the wheel picker
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

// Ensure these match your actual file paths
import 'package:psychologist_app/availabledate_time.dart';
import 'package:psychologist_app/myappointments.dart';
import 'package:psychologist_app/editavailability.dart';
import 'package:psychologist_app/settings.dart';
import 'package:psychologist_app/editprofile.dart';

class Myprofile extends StatefulWidget {
  const Myprofile({super.key});

  @override
  State<Myprofile> createState() => _MyprofileState();
}

class _MyprofileState extends State<Myprofile> {
  final SupabaseClient supabase = Supabase.instance.client;
  Map<String, dynamic>? psychData;
  Map<String, dynamic>? nextAppointment;
  bool _isLoading = true;

  int patientCount = 0;
  int onlineCount = 0;
  int offlineCount = 0;

  DateTime _selectedOverviewDate =
      DateTime.now(); // Date used for Monthly Analytics
  List<DateTime> leaveDates = [];

  final Color primaryPurple = const Color(0xFF673AB7);
  final Color leaveRed = const Color(0xFFE57373);

  @override
  void initState() {
    super.initState();
    fetchInitialData();
  }

  Future<void> fetchInitialData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      await Future.wait([
        fetchProfile(),
        fetchAnalytics(),
        fetchLeaves(),
        fetchUpcomingAppointment(),
      ]);
    } catch (e) {
      debugPrint("Initialization Error: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> fetchProfile() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;
      final data = await supabase
          .from('tbl_psychologist')
          .select()
          .eq('psychologist_id', user.id)
          .maybeSingle();
      if (data != null) setState(() => psychData = data);
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  Future<void> fetchUpcomingAppointment() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;
      final data = await supabase
          .from('tbl_appointment')
          .select('*, tbl_parent(parent_name)')
          .eq('psychologist_id', user.id)
          .gte('appointment_date', DateTime.now().toIso8601String())
          .order('appointment_date', ascending: true)
          .limit(1)
          .maybeSingle();
      setState(() => nextAppointment = data);
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  Future<void> fetchAnalytics() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final firstDay = DateTime(
        _selectedOverviewDate.year,
        _selectedOverviewDate.month,
        1,
      );
      final lastDay = DateTime(
        _selectedOverviewDate.year,
        _selectedOverviewDate.month + 1,
        0,
        23,
        59,
        59,
      );

      final response = await supabase
          .from('tbl_appointment')
          .select('appointment_type')
          .eq('psychologist_id', user.id)
          .gte('appointment_date', firstDay.toIso8601String())
          .lte('appointment_date', lastDay.toIso8601String());

      final List data = response as List;
      int online = 0;
      int offline = 0;

      for (var item in data) {
        final typeValue = int.tryParse(item['appointment_type'].toString());
        if (typeValue == 1)
          online++;
        else if (typeValue == 0)
          offline++;
      }

      setState(() {
        onlineCount = online;
        offlineCount = offline;
        patientCount = online + offline;
      });
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  Future<void> fetchLeaves() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;
      final response = await supabase
          .from('tbl_leave')
          .select('leave_date')
          .eq('psychologist_id', user.id);
      final List data = response as List;
      setState(() {
        leaveDates = data
            .map((item) => DateTime.parse(item['leave_date']))
            .toList();
      });
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  /// Custom Month & Year Picker (Scroll style, No calendar)
  void _showMonthYearPicker() {
    int tempMonth = _selectedOverviewDate.month;
    int tempYear = _selectedOverviewDate.year;

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          height: 300,
          color: Colors.white,
          child: Column(
            children: [
              Container(
                color: Colors.grey[100],
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Cancel"),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(
                          () => _selectedOverviewDate = DateTime(
                            tempYear,
                            tempMonth,
                          ),
                        );
                        fetchAnalytics();
                        Navigator.pop(context);
                      },
                      child: const Text("Done"),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    // Month Picker
                    Expanded(
                      child: CupertinoPicker(
                        scrollController: FixedExtentScrollController(
                          initialItem: tempMonth - 1,
                        ),
                        itemExtent: 40,
                        onSelectedItemChanged: (index) => tempMonth = index + 1,
                        children: List.generate(
                          12,
                          (index) => Center(
                            child: Text(
                              DateFormat(
                                'MMMM',
                              ).format(DateTime(2022, index + 1)),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Year Picker
                    Expanded(
                      child: CupertinoPicker(
                        scrollController: FixedExtentScrollController(
                          initialItem: tempYear - 2024,
                        ),
                        itemExtent: 40,
                        onSelectedItemChanged: (index) =>
                            tempYear = 2024 + index,
                        children: List.generate(
                          7,
                          (index) =>
                              Center(child: Text((2024 + index).toString())),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
        ),
        title: const Text(
          "My Profile",
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.black),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const Settings()),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: primaryPurple))
          : RefreshIndicator(
              onRefresh: fetchInitialData,
              color: primaryPurple,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 25),
                    _buildEarningsCard(),
                    const SizedBox(height: 25),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildSectionTitle(
                          "${DateFormat('MMMM yyyy').format(_selectedOverviewDate)} Overview",
                        ),
                        GestureDetector(
                          onTap: _showMonthYearPicker,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: primaryPurple.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  "Change",
                                  style: TextStyle(
                                    color: primaryPurple,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Icon(
                                  Icons.keyboard_arrow_down,
                                  color: primaryPurple,
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    _buildAnalyticsGrid(),
                    const SizedBox(height: 30),
                    _buildAvailabilityHeader(),
                    const SizedBox(height: 15),
                    _buildAvailabilityPicker(),
                    const SizedBox(height: 30),
                    _buildSessionsHeader(),
                    const SizedBox(height: 10),
                    _buildUpcomingCard(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHeader() {
    String? photoUrl = psychData?['psychologist_photo'];
    return Row(
      children: [
        CircleAvatar(
          radius: 35,
          backgroundColor: const Color(0xFFEDE7F6),
          backgroundImage: (photoUrl != null && photoUrl.isNotEmpty)
              ? NetworkImage(photoUrl)
              : null,
          child: (photoUrl == null || photoUrl.isEmpty)
              ? Icon(Icons.psychology, color: primaryPurple, size: 30)
              : null,
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                psychData?['psychologist_name'] ?? "Name",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                psychData?['psychologist_email'] ?? "Email",
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const Editprofile()),
          ).then((_) => fetchInitialData()),
        ),
      ],
    );
  }

  Widget _buildAnalyticsGrid() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildStatItem(
              "Patients",
              patientCount.toString(),
              Icons.people_outline,
              Colors.blue,
            ),
          ),
          _buildStatDivider(),
          Expanded(
            child: _buildStatItem(
              "Online",
              onlineCount.toString(),
              Icons.videocam_outlined,
              Colors.orange,
            ),
          ),
          _buildStatDivider(),
          Expanded(
            child: _buildStatItem(
              "Offline",
              offlineCount.toString(),
              Icons.location_on_outlined,
              Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _buildStatDivider() => Container(
    height: 30,
    width: 1,
    color: Colors.grey.shade300,
    margin: const EdgeInsets.symmetric(horizontal: 5),
  );

  Widget _buildEarningsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryPurple, Colors.deepPurple.shade400],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Total Earnings",
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              Icon(
                Icons.account_balance_wallet,
                color: Colors.white54,
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            "₹ ${psychData?['earnings'] ?? '0.00'}",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingCard() {
    if (nextAppointment == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(15),
        ),
        child: const Text(
          "No upcoming appointments",
          style: TextStyle(color: Colors.grey),
          textAlign: TextAlign.center,
        ),
      );
    }
    DateTime appDate = DateTime.parse(nextAppointment!['appointment_date']);
    String parentName =
        nextAppointment!['tbl_parent']?['parent_name'] ?? "Patient";
    bool isOnline = nextAppointment!['appointment_type'].toString() == "1";
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: primaryPurple.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isOnline ? Icons.videocam : Icons.location_on,
              color: primaryPurple,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  parentName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "${DateFormat('MMM dd').format(appDate)} • ${DateFormat('hh:mm a').format(appDate)}",
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildAvailabilityHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildSectionTitle("My Availability"),
        IconButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const Editavailability()),
          ).then((_) => fetchInitialData()),
          icon: Icon(
            Icons.arrow_circle_right_outlined,
            color: primaryPurple,
            size: 28,
          ),
        ),
      ],
    );
  }

  Widget _buildAvailabilityPicker() {
    return SizedBox(
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 14,
        itemBuilder: (context, index) {
          DateTime date = DateTime.now().add(Duration(days: index));
          bool isLeave = leaveDates.any(
            (d) =>
                d.year == date.year &&
                d.month == date.month &&
                d.day == date.day,
          );
          return Container(
            width: 65,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: isLeave ? leaveRed : const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  isLeave ? "OFF" : DateFormat('EEE').format(date),
                  style: TextStyle(
                    color: isLeave ? Colors.white : Colors.grey,
                    fontSize: 11,
                  ),
                ),
                Text(
                  date.day.toString(),
                  style: TextStyle(
                    color: isLeave ? Colors.white : Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSessionsHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildSectionTitle("Sessions"),
        IconButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const Myappointments()),
          ),
          icon: Icon(
            Icons.arrow_circle_right_outlined,
            color: primaryPurple,
            size: 28,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) => Text(
    title,
    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
  );
}
