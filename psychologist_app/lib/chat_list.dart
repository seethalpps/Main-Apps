import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'chat_page.dart';

class ChatList extends StatefulWidget {
  const ChatList({super.key});

  @override
  State<ChatList> createState() => _ChatListState();
}

<<<<<<< HEAD
class _ChatListState extends State<ChatList>
    with SingleTickerProviderStateMixin {
=======
class _ChatListState extends State<ChatList> {
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
  final SupabaseClient supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _chats = [];
  bool _isLoading = true;

<<<<<<< HEAD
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
  // ────────────────────────────────────────────────────────────────────────────

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _fetchChats();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

=======
  @override
  void initState() {
    super.initState();
    _fetchChats();
  }

>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
  Future<void> _fetchChats() async {
    setState(() => _isLoading = true);
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

<<<<<<< HEAD
=======
      // Get unique parents from appointments
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
      final response = await supabase
          .from('tbl_appointment')
          .select('parent_id, tbl_parent(*)')
          .eq('psychologist_id', user.id)
          .eq('appointment_status', 1);

<<<<<<< HEAD
      final Map<String, Map<String, dynamic>> uniqueParents = {};
      for (var item in response as List<dynamic>) {
=======
      final List<dynamic> data = response;
      final Map<String, Map<String, dynamic>> uniqueParents = {};

      for (var item in data) {
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
        final parent = item['tbl_parent'] as Map<String, dynamic>?;
        if (parent != null) {
          uniqueParents[parent['parent_id'].toString()] = parent;
        }
      }

      setState(() {
        _chats = uniqueParents.values.toList();
        _isLoading = false;
      });
<<<<<<< HEAD
      _animController.forward(from: 0);
=======
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
    } catch (e) {
      debugPrint("Error fetching chats: $e");
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
<<<<<<< HEAD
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
          "Messages",
          style: GoogleFonts.playfairDisplay(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: inkDark,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: GestureDetector(
              onTap: _fetchChats,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: rule),
                ),
                child: const Icon(
                  Icons.refresh_rounded,
                  color: primary,
                  size: 17,
                ),
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: primary, strokeWidth: 2),
            )
          : _chats.isEmpty
          ? _buildEmptyState()
          : FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: RefreshIndicator(
                  onRefresh: _fetchChats,
                  color: primary,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(22, 16, 22, 32),
                    itemCount: _chats.length + 1, // +1 for header
                    itemBuilder: (context, index) {
                      if (index == 0) return _buildListHeader();
                      return _buildChatCard(_chats[index - 1], index - 1);
                    },
                  ),
                ),
              ),
            ),
    );
  }

  // ─── LIST HEADER ─────────────────────────────────────────────────────────────

  Widget _buildListHeader() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Text(
            "ACTIVE CHATS",
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: inkMuted,
              letterSpacing: 2.5,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(child: Divider(color: rule, thickness: 1)),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: soft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              "${_chats.length}",
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── CHAT CARD ───────────────────────────────────────────────────────────────

  Widget _buildChatCard(Map<String, dynamic> chat, int index) {
    final name = chat['parent_name'] ?? "Parent";
    final photo = chat['parent_photo'];
    final initials = name
        .toString()
        .trim()
        .split(' ')
        .map((e) => e.isNotEmpty ? e[0] : '')
        .take(2)
        .join()
        .toUpperCase();

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChatPage(
            receiverId: chat['parent_id'].toString(),
            receiverName: name,
            receiverPhoto: photo,
          ),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: rule),
          boxShadow: [
            BoxShadow(
              color: primary.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              padding: const EdgeInsets.all(2.5),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [medium, primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: CircleAvatar(
                radius: 24,
                backgroundColor: soft,
                backgroundImage: photo != null ? NetworkImage(photo) : null,
                child: photo == null
                    ? Text(
                        initials,
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: primary,
                        ),
                      )
                    : null,
              ),
            ),
            const SizedBox(width: 14),

            // Name + subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14.5,
                      color: inkDark,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: primary.withOpacity(0.5),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Text(
                        "Active conversation",
                        style: TextStyle(
                          fontSize: 12,
                          color: inkMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Chevron pill
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 13,
                color: inkMuted,
              ),
            ),
          ],
        ),
=======
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: const Text("Chat List", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color.fromRGBO(61, 14, 86, 1), size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color.fromRGBO(61, 14, 86, 1)))
          : _chats.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: _chats.length,
                  itemBuilder: (context, index) {
                    final chat = _chats[index];
                    return _buildChatCard(chat);
                  },
                ),
    );
  }

  Widget _buildChatCard(Map<String, dynamic> chat) {
    final name = chat['parent_name'] ?? "Parent";
    final photo = chat['parent_photo'];

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: const Color.fromRGBO(61, 14, 86, 0.1),
          backgroundImage: photo != null ? NetworkImage(photo) : null,
          child: photo == null ? const Icon(Icons.person, color: Color.fromRGBO(61, 14, 86, 1)) : null,
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: const Text("Tap to view messages", style: TextStyle(fontSize: 12, color: Colors.grey)),
        trailing: const Icon(Icons.chevron_right, color: Color.fromRGBO(61, 14, 86, 1)),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatPage(
                receiverId: chat['parent_id'].toString(),
                receiverName: name,
                receiverPhoto: photo,
              ),
            ),
          );
        },
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
      ),
    );
  }

<<<<<<< HEAD
  // ─── EMPTY STATE ─────────────────────────────────────────────────────────────

=======
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
<<<<<<< HEAD
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: soft.withOpacity(0.4),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.chat_bubble_outline_rounded,
              size: 40,
              color: primary,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            "No active chats yet",
            style: TextStyle(
              color: inkMuted,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            "Accepted appointments will appear here",
            style: TextStyle(color: inkMuted, fontSize: 12),
          ),
=======
          Icon(Icons.chat_bubble_outline_rounded, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text("No active chats yet", style: TextStyle(color: Colors.grey, fontSize: 16)),
>>>>>>> de52abd6181ab7260189b8888d348e911d0bd281
        ],
      ),
    );
  }
}
