import 'package:flutter/material.dart';
import 'package:psychologist_app/childprofile.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class Viewparent extends StatefulWidget {
  final Map<String, dynamic> parentData;
  final String appointmentId;

  const Viewparent({
    super.key,
    required this.parentData,
    required this.appointmentId,
  });

  @override
  State<Viewparent> createState() => _ViewparentState();
}

class _ViewparentState extends State<Viewparent> {
  final SupabaseClient supabase = Supabase.instance.client;

  Map<String, dynamic>? child;
  List<dynamic> pastAppointments = [];

  bool _isLoading = true;
  bool _isUpdating = false;

  final Color primaryPurple = const Color(0xFF673AB7);

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    try {
      final parentId = widget.parentData['parent_id'].toString();

      final results = await Future.wait([
        supabase
            .from('tbl_appointment')
            .select('*')
            .eq('appointment_id', widget.appointmentId)
            .maybeSingle(),
        supabase
            .from('tbl_appointment')
            .select('appointment_date, appointment_time')
            .eq('parent_id', parentId)
            .eq('appointment_status', '1')
            .lt('appointment_date', DateTime.now().toIso8601String())
            .order('appointment_date', ascending: false),
      ]);

      if (mounted) {
        setState(() {
          child = results[0] as Map<String, dynamic>?;
          pastAppointments = results[1] as List<dynamic>;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Fetch Error: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _sendNotification(String status) async {
    try {
      final parentId = widget.parentData['parent_id'];
      String title = status == '1' ? "Booking Accepted! 🎉" : "Booking Update";
      String message = status == '1'
          ? "Your appointment has been accepted by the psychologist."
          : "Your appointment has been rejected by the psychologist.";

      await supabase.from('tbl_notification').insert({
        'parent_id': parentId,
        'notification_title': title,
        'notification_message': message,
        'is_read': false,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint("Notification error: $e");
    }
  }

  Future<void> _updateStatus(String status) async {
    setState(() => _isUpdating = true);
    try {
      await supabase
          .from('tbl_appointment')
          .update({'appointment_status': status})
          .eq('appointment_id', widget.appointmentId);
      await _sendNotification(status);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(status == '1' ? "Accepted" : "Declined")),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      debugPrint("Update error: $e");
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Appointment Details",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: primaryPurple))
          : RefreshIndicator(
              onRefresh: _fetchDetails,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildProfileHeader(),
                    const Divider(height: 40),
                    _buildSectionTitle("Contact Information"),
                    _buildInfoTile(
                      Icons.email_outlined,
                      "Email",
                      widget.parentData['parent_email'],
                    ),
                    _buildInfoTile(
                      Icons.phone_outlined,
                      "Contact",
                      widget.parentData['parent_contact'],
                    ),
                    const SizedBox(height: 30),
                    _buildSectionTitle("Appointment For"),
                    _buildTargetChildCard(),
                    const SizedBox(height: 30),
                    _buildSectionTitle("Previous Appointments"),
                    _buildPastAppointments(),
                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ),
      bottomSheet: _buildActionButtons(),
    );
  }

  Widget _buildTargetChildCard() {
    if (child == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.amber.shade50,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text(
          "Error: Could not find appointment details.",
          style: TextStyle(color: Colors.orange),
        ),
      );
    }

    final String name = child!['child_name'] ?? "Unknown Child";

    return Card(
      color: const Color(0xFFFBF9FF),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => Childprofile(
                childId: child!['child_id']?.toString() ?? '',
                childName: child!['child_name'] ?? 'Unknown',
              ),
            ),
          );
        },
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: primaryPurple.withOpacity(0.1),
            child: Icon(Icons.child_care, color: primaryPurple),
          ),
          title: Text(
            name,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          subtitle: Text(child!['appointment_notes'] ?? "No notes provided"),
          trailing: const Icon(
            Icons.arrow_forward_ios,
            size: 14,
            color: Colors.grey,
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    final photo = widget.parentData['parent_photo'];
    return Center(
      child: Column(
        children: [
          CircleAvatar(
            radius: 45,
            backgroundColor: const Color(0xFFF1EEFA),
            backgroundImage:
                (photo != null && photo.toString().startsWith('http'))
                ? NetworkImage(photo)
                : null,
            child: photo == null
                ? Icon(Icons.person, size: 40, color: primaryPurple)
                : null,
          ),
          const SizedBox(height: 12),
          Text(
            widget.parentData['parent_name'] ?? "Parent",
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String? value) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: primaryPurple, size: 20),
      title: Text(
        label,
        style: const TextStyle(color: Colors.grey, fontSize: 12),
      ),
      subtitle: Text(value ?? "N/A"),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildPastAppointments() {
    if (pastAppointments.isEmpty) {
      return const Text(
        "No previous history.",
        style: TextStyle(color: Colors.grey),
      );
    }
    return Column(
      children: pastAppointments.map((appt) {
        return Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: Colors.grey.shade100),
          ),
          child: ListTile(
            leading: const Icon(Icons.history, size: 20),
            title: Text(appt['appointment_date'].toString()),
            subtitle: Text("Time: ${appt['appointment_time']}"),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.black12)),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _isUpdating ? null : () => _updateStatus('2'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: const Text("Decline"),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: ElevatedButton(
              onPressed: _isUpdating ? null : () => _updateStatus('1'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: _isUpdating
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text("Accept", style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}
