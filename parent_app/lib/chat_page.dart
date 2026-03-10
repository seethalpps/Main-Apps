import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:timeago/timeago.dart' as timeago;

class ChatPage extends StatefulWidget {
  final String receiverId;
  final String receiverName;
  final String? receiverPhoto;

  const ChatPage({
    super.key,
    required this.receiverId,
    required this.receiverName,
    this.receiverPhoto,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final SupabaseClient supabase = Supabase.instance.client;
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final AudioRecorder _audioRecorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();
<<<<<<< HEAD

=======
  
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
  List<Map<String, dynamic>> _messages = [];
  bool _isLoading = true;
  bool _isRecording = false;
  String? _replyToId;
  Map<String, dynamic>? _replyingToMessage;

  late final RealtimeChannel _chatChannel;

  // ── Soft Lavender Palette ────────────────────────────────────────────────────
  static const Color deep = Color(0xFF2D1B5E);
  static const Color primary = Color(0xFF7B5EA7);
  static const Color soft = Color(0xFFD4C4EE);
  static const Color background = Color(0xFFF0EBF9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color inkDark = Color(0xFF2D1B5E);
  static const Color inkMuted = Color(0xFF7B6A9A);

  @override
  void initState() {
    super.initState();
    _fetchMessages();
    _subscribeToMessages();
    _markAsRead();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    supabase.removeChannel(_chatChannel);
    super.dispose();
  }

  void _subscribeToMessages() {
    final myId = supabase.auth.currentUser!.id;
    _chatChannel = supabase
        .channel('public:tbl_chat')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'tbl_chat',
          callback: (payload) {
            if (payload.eventType == PostgresChangeEvent.insert) {
              final newMessage = payload.newRecord;
              // Check if message is between these two
              bool isRelevant = false;
<<<<<<< HEAD
              if (newMessage['from_parentid'] == myId &&
                  newMessage['to_psychologistid'] == widget.receiverId)
                isRelevant = true;
              if (newMessage['from_psychologistid'] == widget.receiverId &&
                  newMessage['to_parentid'] == myId)
                isRelevant = true;
=======
              if (newMessage['from_parentid'] == myId && newMessage['to_psychologistid'] == widget.receiverId) isRelevant = true;
              if (newMessage['from_psychologistid'] == widget.receiverId && newMessage['to_parentid'] == myId) isRelevant = true;
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281

              if (isRelevant) {
                setState(() {
                  _messages.insert(0, newMessage);
                });
                if (newMessage['from_psychologistid'] == widget.receiverId) {
                  _markAsRead();
                }
              }
            } else if (payload.eventType == PostgresChangeEvent.delete) {
<<<<<<< HEAD
              setState(() {
                _messages.removeWhere(
                  (m) => m['chat_id'] == payload.oldRecord['chat_id'],
                );
              });
=======
               setState(() {
                 _messages.removeWhere((m) => m['chat_id'] == payload.oldRecord['chat_id']);
               });
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
            }
          },
        )
        .subscribe();
  }

  Future<void> _fetchMessages() async {
    final myId = supabase.auth.currentUser!.id;
    try {
      final response = await supabase
          .from('tbl_chat')
          .select()
<<<<<<< HEAD
          .or(
            'and(from_parentid.eq.$myId,to_psychologistid.eq.${widget.receiverId}),and(from_psychologistid.eq.${widget.receiverId},to_parentid.eq.$myId)',
          )
=======
          .or('and(from_parentid.eq.$myId,to_psychologistid.eq.${widget.receiverId}),and(from_psychologistid.eq.${widget.receiverId},to_parentid.eq.$myId)')
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
          .order('created_at', ascending: false);

      setState(() {
        _messages = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error fetching messages: $e");
      setState(() => _isLoading = false);
    }
  }

  Future<void> _markAsRead() async {
    try {
      final myId = supabase.auth.currentUser!.id;
      await supabase
          .from('tbl_chat')
          .update({'chat_isread': true})
          .eq('from_psychologistid', widget.receiverId)
          .eq('to_parentid', myId)
          .eq('chat_isread', false);
    } catch (e) {
      debugPrint("Error marking as read: $e");
    }
  }

  Future<void> _sendMessage({String? text, String? fileUrl}) async {
    if ((text == null || text.trim().isEmpty) && fileUrl == null) return;

    final myId = supabase.auth.currentUser!.id;
    final messageData = {
      'from_parentid': myId,
      'to_psychologistid': widget.receiverId,
      'chat_content': text,
      'chat_file': fileUrl,
      'chat_replyto': _replyToId,
      'created_at': DateTime.now().toIso8601String(),
      'chat_isread': false,
    };

    try {
      await supabase.from('tbl_chat').insert(messageData);
      _messageController.clear();
      setState(() {
        _replyToId = null;
        _replyingToMessage = null;
      });
    } catch (e) {
<<<<<<< HEAD
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error sending message: $e")));
=======
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error sending message: $e")));
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
    }
  }

  Future<void> _pickFile(FileType type) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(type: type);
    if (result != null) {
      File file = File(result.files.single.path!);
      String extension = result.files.single.extension ?? '';
      String fileName = "${DateTime.now().millisecondsSinceEpoch}.$extension";
<<<<<<< HEAD

      try {
        await supabase.storage
            .from('chat_files')
            .upload(
              fileName,
              file,
              fileOptions: const FileOptions(
                cacheControl: '3600',
                upsert: false,
              ),
            );

        final String publicUrl = supabase.storage
            .from('chat_files')
            .getPublicUrl(fileName);
=======
      
      try {
        await supabase.storage.from('chat_files').upload(
          fileName,
          file,
          fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
        );
        
        final String publicUrl = supabase.storage.from('chat_files').getPublicUrl(fileName);
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
        _sendMessage(fileUrl: publicUrl);
      } catch (e) {
        debugPrint("Upload error: $e");
      }
    }
  }

  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final directory = await getTemporaryDirectory();
<<<<<<< HEAD
        final path =
            '${directory.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';

=======
        final path = '${directory.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
        
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
        const config = RecordConfig();
        await _audioRecorder.start(config, path: path);
        setState(() => _isRecording = true);
      }
    } catch (e) {
      debugPrint("Recording error: $e");
    }
  }

  Future<void> _stopRecording() async {
    try {
      final path = await _audioRecorder.stop();
      setState(() => _isRecording = false);
<<<<<<< HEAD

      if (path != null) {
        File file = File(path);
        String fileName = "voice_${DateTime.now().millisecondsSinceEpoch}.m4a";

        await supabase.storage.from('chat_files').upload(fileName, file);

        final String publicUrl = supabase.storage
            .from('chat_files')
            .getPublicUrl(fileName);
=======
      
      if (path != null) {
        File file = File(path);
        String fileName = "voice_${DateTime.now().millisecondsSinceEpoch}.m4a";
        
        await supabase.storage.from('chat_files').upload(
          fileName,
          file,
        );
        
        final String publicUrl = supabase.storage.from('chat_files').getPublicUrl(fileName);
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
        _sendMessage(fileUrl: publicUrl);
      }
    } catch (e) {
      debugPrint("Stop recording error: $e");
    }
  }

  Future<void> _deleteMessage(String chatId) async {
    try {
      await supabase.from('tbl_chat').delete().eq('chat_id', chatId);
    } catch (e) {
      debugPrint("Delete error: $e");
    }
  }

  Future<void> _clearChat() async {
    final myId = supabase.auth.currentUser!.id;
    try {
      await supabase
          .from('tbl_chat')
          .delete()
<<<<<<< HEAD
          .or(
            'and(from_parentid.eq.$myId,to_psychologistid.eq.${widget.receiverId}),and(from_psychologistid.eq.${widget.receiverId},to_parentid.eq.$myId)',
          );
=======
          .or('and(from_parentid.eq.$myId,to_psychologistid.eq.${widget.receiverId}),and(from_psychologistid.eq.${widget.receiverId},to_parentid.eq.$myId)');
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
      setState(() {
        _messages.clear();
      });
    } catch (e) {
      debugPrint("Clear chat error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: surface,
        elevation: 0.5,
        leading: IconButton(
<<<<<<< HEAD
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: primary,
            size: 20,
          ),
=======
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: primary, size: 20),
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: soft,
<<<<<<< HEAD
              backgroundImage: widget.receiverPhoto != null
                  ? NetworkImage(widget.receiverPhoto!)
                  : null,
              child: widget.receiverPhoto == null
                  ? const Icon(Icons.person, color: primary, size: 20)
                  : null,
=======
              backgroundImage: widget.receiverPhoto != null ? NetworkImage(widget.receiverPhoto!) : null,
              child: widget.receiverPhoto == null ? const Icon(Icons.person, color: primary, size: 20) : null,
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.receiverName,
<<<<<<< HEAD
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: inkDark,
                    ),
                  ),
                  const Text(
                    "Online",
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
=======
                    style: GoogleFonts.playfairDisplay(fontSize: 16, fontWeight: FontWeight.bold, color: inkDark),
                  ),
                  const Text("Online", style: TextStyle(fontSize: 10, color: Colors.green, fontWeight: FontWeight.w600)),
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.call_outlined, color: primary),
            onPressed: () {
<<<<<<< HEAD
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Calling feature coming soon...")),
              );
=======
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Calling feature coming soon...")));
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'clear') _clearChat();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'clear', child: Text("Clear Chat")),
            ],
            icon: const Icon(Icons.more_vert, color: primary),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: primary))
                : ListView.builder(
<<<<<<< HEAD
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 20,
                    ),
=======
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
                    reverse: true,
                    controller: _scrollController,
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final msg = _messages[index];
                      // Check sender type
<<<<<<< HEAD
                      final isMe = msg['from_parentid'] != null;
=======
                      final isMe = msg['from_parentid'] != null; 
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
                      return _buildMessageBubble(msg, isMe);
                    },
                  ),
          ),
          if (_replyingToMessage != null) _buildReplyPreview(),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> msg, bool isMe) {
    final timestamp = DateTime.parse(msg['created_at']);
    final timeStr = DateFormat('hh:mm a').format(timestamp);
    final fileUrl = msg['chat_file']?.toString() ?? "";
<<<<<<< HEAD
    final isImage = fileUrl.toLowerCase().contains(
      RegExp(r'\.(jpg|jpeg|png|gif)'),
    );
=======
    final isImage = fileUrl.toLowerCase().contains(RegExp(r'\.(jpg|jpeg|png|gif)'));
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
    final isVoice = fileUrl.toLowerCase().contains('.m4a');
    final isFile = fileUrl.isNotEmpty && !isImage && !isVoice;

    return GestureDetector(
      onLongPress: () {
        _showOptions(msg, isMe);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Column(
<<<<<<< HEAD
          crossAxisAlignment: isMe
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            if (msg['chat_replyto'] != null) ...[
              _buildRepliedMessageHeader(msg['chat_replyto'].toString(), isMe),
            ],
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
=======
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (msg['chat_replyto'] != null) ...[
               _buildRepliedMessageHeader(msg['chat_replyto'].toString(), isMe),
            ],
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
              decoration: BoxDecoration(
                color: isMe ? primary : surface,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: isMe ? const Radius.circular(16) : Radius.zero,
                  bottomRight: isMe ? Radius.zero : const Radius.circular(16),
                ),
                boxShadow: [
<<<<<<< HEAD
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
=======
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isImage)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CachedNetworkImage(
                        imageUrl: fileUrl,
<<<<<<< HEAD
                        placeholder: (context, url) =>
                            Container(height: 150, color: Colors.grey[200]),
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.error),
                      ),
                    ),
                  if (isVoice) _VoicePlayer(url: fileUrl, isMe: isMe),
=======
                        placeholder: (context, url) => Container(height: 150, color: Colors.grey[200]),
                        errorWidget: (context, url, error) => const Icon(Icons.error),
                      ),
                    ),
                  if (isVoice)
                    _VoicePlayer(url: fileUrl, isMe: isMe),
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
                  if (isFile)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
<<<<<<< HEAD
                        Icon(
                          Icons.insert_drive_file,
                          color: isMe ? Colors.white : primary,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            "Attachment",
                            style: TextStyle(
                              color: isMe ? Colors.white : inkDark,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  if (msg['chat_content'] != null &&
                      msg['chat_content'].toString().isNotEmpty)
                    Text(
                      msg['chat_content'],
                      style: TextStyle(
                        color: isMe ? Colors.white : inkDark,
                        fontSize: 14,
                      ),
=======
                        Icon(Icons.insert_drive_file, color: isMe ? Colors.white : primary),
                        const SizedBox(width: 8),
                        Flexible(child: Text("Attachment", style: TextStyle(color: isMe ? Colors.white : inkDark, fontSize: 13))),
                      ],
                    ),
                  if (msg['chat_content'] != null && msg['chat_content'].toString().isNotEmpty)
                    Text(
                      msg['chat_content'],
                      style: TextStyle(color: isMe ? Colors.white : inkDark, fontSize: 14),
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
                    ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
<<<<<<< HEAD
                      Text(
                        timeStr,
                        style: TextStyle(
                          color: isMe ? Colors.white70 : inkMuted,
                          fontSize: 9,
                        ),
                      ),
                      if (isMe) ...[
                        const SizedBox(width: 4),
                        Icon(
                          msg['chat_isread'] == true
                              ? Icons.done_all
                              : Icons.done,
                          size: 12,
                          color: Colors.white70,
                        ),
                      ],
=======
                      Text(timeStr, style: TextStyle(color: isMe ? Colors.white70 : inkMuted, fontSize: 9)),
                      if (isMe) ...[
                        const SizedBox(width: 4),
                        Icon(msg['chat_isread'] == true ? Icons.done_all : Icons.done, size: 12, color: Colors.white70),
                      ]
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRepliedMessageHeader(String replyId, bool isMe) {
<<<<<<< HEAD
    final repliedMsg = _messages.firstWhere(
      (m) => m['chat_id'].toString() == replyId,
      orElse: () => {},
    );
    if (repliedMsg.isEmpty) return const SizedBox();

=======
    final repliedMsg = _messages.firstWhere((m) => m['chat_id'].toString() == replyId, orElse: () => {});
    if (repliedMsg.isEmpty) return const SizedBox();
    
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: soft.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border(left: BorderSide(color: primary, width: 3)),
      ),
      child: Text(
        repliedMsg['chat_content'] ?? "Attachment",
<<<<<<< HEAD
        style: const TextStyle(
          fontSize: 11,
          color: inkMuted,
          fontStyle: FontStyle.italic,
        ),
=======
        style: const TextStyle(fontSize: 11, color: inkMuted, fontStyle: FontStyle.italic),
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildReplyPreview() {
    return Container(
      padding: const EdgeInsets.all(12),
      color: surface,
      child: Row(
        children: [
          Container(width: 4, height: 40, color: primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
<<<<<<< HEAD
                const Text(
                  "Replying to",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: primary,
                  ),
                ),
                Text(
                  _replyingToMessage?['chat_content'] ?? "Attachment",
                  style: const TextStyle(fontSize: 13, color: inkMuted),
                  maxLines: 1,
                ),
=======
                const Text("Replying to", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: primary)),
                Text(_replyingToMessage?['chat_content'] ?? "Attachment", style: const TextStyle(fontSize: 13, color: inkMuted), maxLines: 1),
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 20),
<<<<<<< HEAD
            onPressed: () => setState(() {
              _replyingToMessage = null;
              _replyToId = null;
            }),
=======
            onPressed: () => setState(() { _replyingToMessage = null; _replyToId = null; }),
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
          ),
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: surface,
      child: SafeArea(
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.add_circle_outline, color: primary),
              onPressed: () {
                _showAttachmentSheet();
              },
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: _messageController,
                  maxLines: 4,
                  minLines: 1,
                  decoration: const InputDecoration(
                    hintText: "Type a message...",
                    border: InputBorder.none,
                    hintStyle: TextStyle(fontSize: 14, color: inkMuted),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onLongPress: _startRecording,
              onLongPressUp: _stopRecording,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primary,
                  shape: BoxShape.circle,
<<<<<<< HEAD
                  boxShadow: _isRecording
                      ? [
                          BoxShadow(
                            color: Colors.red.withOpacity(0.5),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ]
                      : [],
=======
                  boxShadow: _isRecording ? [BoxShadow(color: Colors.red.withOpacity(0.5), blurRadius: 10, spreadRadius: 2)] : [],
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
                ),
                child: Center(
                  child: IconButton(
                    constraints: BoxConstraints(),
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      if (_messageController.text.trim().isNotEmpty) {
                        _sendMessage(text: _messageController.text);
                      }
                    },
<<<<<<< HEAD
                    icon: Icon(
                      _isRecording
                          ? Icons.mic
                          : (_messageController.text.isEmpty
                                ? Icons.mic
                                : Icons.send),
                      color: Colors.white,
                      size: 20,
                    ),
=======
                    icon: Icon(_isRecording ? Icons.mic : (_messageController.text.isEmpty ? Icons.mic : Icons.send), color: Colors.white, size: 20),
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAttachmentSheet() {
    showModalBottomSheet(
      context: context,
<<<<<<< HEAD
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
=======
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
<<<<<<< HEAD
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 3,
              children: [
                _buildSheetItem(Icons.image, "Gallery", () {
                  Navigator.pop(context);
                  _pickFile(FileType.image);
                }),
                _buildSheetItem(Icons.insert_drive_file, "Document", () {
                  Navigator.pop(context);
                  _pickFile(FileType.any);
                }),
                _buildSheetItem(Icons.camera_alt, "Camera", () async {
                  Navigator.pop(context);
                  final ImagePicker picker = ImagePicker();
                  final XFile? image = await picker.pickImage(
                    source: ImageSource.camera,
                  );
                  if (image != null) {
                    // Upload and send...
                  }
                }),
              ],
            ),
=======
             GridView.count(
               shrinkWrap: true,
               crossAxisCount: 3,
               children: [
                 _buildSheetItem(Icons.image, "Gallery", () {
                   Navigator.pop(context);
                   _pickFile(FileType.image);
                 }),
                 _buildSheetItem(Icons.insert_drive_file, "Document", () {
                    Navigator.pop(context);
                    _pickFile(FileType.any);
                 }),
                 _buildSheetItem(Icons.camera_alt, "Camera", () async {
                    Navigator.pop(context);
                    final ImagePicker picker = ImagePicker();
                    final XFile? image = await picker.pickImage(source: ImageSource.camera);
                    if (image != null) {
                       // Upload and send...
                    }
                 }),
               ],
             )
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
          ],
        ),
      ),
    );
  }

  Widget _buildSheetItem(IconData icon, String label, VoidCallback onTap) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(16),
<<<<<<< HEAD
            decoration: BoxDecoration(
              color: soft.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
=======
            decoration: BoxDecoration(color: soft.withOpacity(0.3), shape: BoxShape.circle),
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
            child: Icon(icon, color: primary),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 12, color: inkDark)),
      ],
    );
  }

  void _showOptions(Map<String, dynamic> msg, bool isMe) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.reply),
              title: const Text("Reply"),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  _replyToId = msg['chat_id'].toString();
                  _replyingToMessage = msg;
                });
              },
            ),
            if (isMe)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
<<<<<<< HEAD
                title: const Text(
                  "Delete",
                  style: TextStyle(color: Colors.red),
                ),
=======
                title: const Text("Delete", style: TextStyle(color: Colors.red)),
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
                onTap: () {
                  Navigator.pop(context);
                  _deleteMessage(msg['chat_id'].toString());
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _VoicePlayer extends StatefulWidget {
  final String url;
  final bool isMe;
  const _VoicePlayer({required this.url, required this.isMe});

  @override
  State<_VoicePlayer> createState() => _VoicePlayerState();
}

class _VoicePlayerState extends State<_VoicePlayer> {
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  @override
  void initState() {
    super.initState();
    _player.onDurationChanged.listen((d) => setState(() => _duration = d));
    _player.onPositionChanged.listen((p) => setState(() => _position = p));
    _player.onPlayerComplete.listen((_) => setState(() => _isPlaying = false));
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
<<<<<<< HEAD
          icon: Icon(
            _isPlaying ? Icons.pause : Icons.play_arrow,
            color: widget.isMe ? Colors.white : const Color(0xFF7B5EA7),
          ),
=======
          icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow, color: widget.isMe ? Colors.white : const Color(0xFF7B5EA7)),
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
          onPressed: () async {
            if (_isPlaying) {
              await _player.pause();
              setState(() => _isPlaying = false);
            } else {
              await _player.play(UrlSource(widget.url));
              setState(() => _isPlaying = true);
            }
          },
        ),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 2,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 10),
            ),
            child: Slider(
              value: _position.inSeconds.toDouble(),
<<<<<<< HEAD
              max: _duration.inSeconds.toDouble() > 0
                  ? _duration.inSeconds.toDouble()
                  : 1.0,
=======
              max: _duration.inSeconds.toDouble() > 0 ? _duration.inSeconds.toDouble() : 1.0,
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
              onChanged: (v) => _player.seek(Duration(seconds: v.toInt())),
              activeColor: widget.isMe ? Colors.white : const Color(0xFF7B5EA7),
              inactiveColor: widget.isMe ? Colors.white24 : Colors.grey[300],
            ),
          ),
        ),
        Text(
          _formatDuration(_duration - _position),
<<<<<<< HEAD
          style: TextStyle(
            color: widget.isMe ? Colors.white70 : const Color(0xFF7B6A9A),
            fontSize: 10,
          ),
=======
          style: TextStyle(color: widget.isMe ? Colors.white70 : const Color(0xFF7B6A9A), fontSize: 10),
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
        ),
      ],
    );
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(d.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(d.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }
}
