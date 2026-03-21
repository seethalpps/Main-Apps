import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:file_picker/file_picker.dart';

class ChatPage extends StatefulWidget {
  final String receiverId;
  final String receiverName;
  final String? receiverPhoto;

  const ChatPage({super.key, required this.receiverId, required this.receiverName, this.receiverPhoto});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final SupabaseClient supabase = Supabase.instance.client;
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<Map<String, dynamic>> _messages = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMessages();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetchMessages() async {
    final currentUser = supabase.auth.currentUser;
    if (currentUser == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final response = await supabase
          .from('tbl_chat')
          .select()
          .or('and(from_parentid.eq.${currentUser.id},to_psychologistid.eq.${widget.receiverId}),and(from_psychologistid.eq.${widget.receiverId},to_parentid.eq.${currentUser.id})')
          .order('created_at', ascending: true);

      setState(() {
        _messages = List<Map<String, dynamic>>.from(response as List<dynamic>);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error fetching chat messages: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final currentUser = supabase.auth.currentUser;
    if (currentUser == null) return;

    final messageData = {
      'from_parentid': currentUser.id,
      'to_psychologistid': widget.receiverId,
      'chat_content': text,
      'created_at': DateTime.now().toIso8601String(),
      'chat_isread': false,
    };

    try {
      await supabase.from('tbl_chat').insert(messageData);
      _messageController.clear();
      await _fetchMessages();
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 80,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } catch (e) {
      debugPrint('Error sending message: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error sending message: $e')));
      }
    }
  }

  Future<void> _pickAndUploadFile() async {
    final result = await FilePicker.platform.pickFiles();
    if (result?.files.single.path == null) return;

    final file = File(result!.files.single.path!);
    final fileName = 'chat_${DateTime.now().millisecondsSinceEpoch}_${result.files.single.name}';

    try {
      await supabase.storage.from('chat_files').upload(fileName, file, fileOptions: const FileOptions(upsert: true));
      final publicUrl = supabase.storage.from('chat_files').getPublicUrl(fileName);
      await _sendFileMessage(publicUrl);
    } catch (e) {
      debugPrint('File upload error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('File upload failed: $e')));
      }
    }
  }

  Future<void> _sendFileMessage(String fileUrl) async {
    final currentUser = supabase.auth.currentUser;
    if (currentUser == null) return;

    final messageData = {
      'from_parentid': currentUser.id,
      'to_psychologistid': widget.receiverId,
      'chat_file': fileUrl,
      'created_at': DateTime.now().toIso8601String(),
      'chat_isread': false,
    };

    try {
      await supabase.from('tbl_chat').insert(messageData);
      await _fetchMessages();
    } catch (e) {
      debugPrint('Error sending file message: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.receiverName),
        leading: BackButton(color: Colors.white),
        backgroundColor: const Color(0xFF7B5EA7),
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _messages.isEmpty
                    ? const Center(child: Text('No messages yet'))
                    : ListView.builder(
                        controller: _scrollController,
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final msg = _messages[index];
                          final isMe = msg['from_parentid'] != null;
                          final content = msg['chat_content'] ?? '';
                          final fileUrl = msg['chat_file'];
                          return Align(
                            alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isMe ? const Color(0xFF7B5EA7) : Colors.grey[200],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (fileUrl != null && fileUrl.toString().isNotEmpty)
                                    GestureDetector(
                                      onTap: () {
                                        // open file URL in browser or in-app viewer
                                      },
                                      child: Text('File: $fileUrl', style: const TextStyle(color: Colors.blue, decoration: TextDecoration.underline)),
                                    ),
                                  if (content.isNotEmpty)
                                    Text(content, style: TextStyle(color: isMe ? Colors.white : Colors.black)),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.attach_file),
                  onPressed: _pickAndUploadFile,
                ),
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: const InputDecoration(hintText: 'Type a message...', border: OutlineInputBorder()),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
