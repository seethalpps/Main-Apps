import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _feedbackData = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchFeedback();
  }

  Future<void> fetchFeedback() async {
    try {
      // Fetching feedback joined with parent and psychologist tables
      final response = await supabase
          .from('tbl_feedback')
          .select('''
            *,
            tbl_parent (parent_name),
            tbl_psychologist (psychologist_name)
          ''')
          .order('feedback_date', ascending: false);

      setState(() {
        _feedbackData = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Fetch Error: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> deleteFeedback(int id) async {
    await supabase.from('tbl_feedback').delete().match({'feedback_id': id});
    fetchFeedback();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Entry Deleted')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Feedback Records'),
        actions: [
          IconButton(onPressed: fetchFeedback, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(10),
              scrollDirection: Axis.vertical,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  border: TableBorder.all(color: Colors.black45), // Matches sketch lines
                  headingRowColor: WidgetStateProperty.all(Colors.grey[300]),
                  columns: const [
                    DataColumn(label: Text('SL NO')),
                    DataColumn(label: Text('Date')),
                    DataColumn(label: Text('Content')),
                    DataColumn(label: Text('Name')),
                    DataColumn(label: Text('Actions')),
                  ],
                  rows: _feedbackData.asMap().entries.map((entry) {
                    int index = entry.key;
                    Map item = entry.value;

                    // Logic to show either Parent or Psychologist name
                    String senderName = item['tbl_parent']?['parent_name'] ?? 
                                       item['tbl_psychologist']?['psychologist_name'] ?? 
                                       'Unknown';
                    
                    String formattedDate = (item['feedback_date'] ?? '').split('T')[0];

                    return DataRow(
                      cells: [
                        DataCell(Text((index + 1).toString())),
                        DataCell(Text(formattedDate)),
                        DataCell(SizedBox(
                          width: 150,
                          child: Text(item['feedback_content'] ?? '', overflow: TextOverflow.ellipsis),
                        )),
                        DataCell(Text(senderName)),
                        DataCell(
                          TextButton(
                            onPressed: () => _confirmDelete(item['feedback_id']),
                            child: const Text('Delete', style: TextStyle(color: Colors.red)),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
    );
  }

  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete"),
        content: const Text("Are you sure?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("No")),
          TextButton(
            onPressed: () {
              deleteFeedback(id);
              Navigator.pop(context);
            },
            child: const Text("Yes"),
          ),
        ],
      ),
    );
  }
}