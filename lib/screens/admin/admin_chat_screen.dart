import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:doan_lttdd/provider/chat_provider.dart';
import 'package:doan_lttdd/provider/auth_provider.dart';
import 'package:doan_lttdd/models/message_model.dart';
import 'package:intl/intl.dart';

class AdminChatScreen extends StatefulWidget {
  const AdminChatScreen({super.key});

  @override
  State<AdminChatScreen> createState() => _AdminChatScreenState();
}

class _AdminChatScreenState extends State<AdminChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String? _selectedUserId;
  String? _selectedUserName;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ChatProvider>(context, listen: false).listenConversations();
    });
  }

  void _selectUser(String userId, String userName) {
    setState(() {
      _selectedUserId = userId;
      _selectedUserName = userName;
    });
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    chatProvider.listenAdminMessages(userId);
    _scrollToBottom(isDelayed: true);
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _selectedUserId == null) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);

    // Xác định thông tin Admin hiện tại đăng nhập để gán vào cổng Realtime
    final adminId = authProvider.user?.id ?? 'admin';
    final adminName = authProvider.user?.name ?? 'Quản trị viên';

    _messageController.clear();

    await chatProvider.sendAdminMessage(
      userId: _selectedUserId!,
      adminId: adminId,
      adminName: adminName,
      content: text,
    );

    _scrollToBottom();
  }

  void _scrollToBottom({bool isDelayed = false}) {
    Future.delayed(Duration(milliseconds: isDelayed ? 300 : 50), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = Provider.of<ChatProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    // Tự động cuốn khu vực chat chi tiết khi nhận tin nhắn phản hồi của khách hàng
    if (_selectedUserId != null) {
      _scrollToBottom();
    }

    return Scaffold(
      body: Row(
        children: [
          // 1. Phân vùng bên trái: Danh sách khách hàng đã từng gửi tin nhắn
          Container(
            width: 320,
            decoration: const BoxDecoration(
              color: Color(0xFF151126),
              border: Border(right: BorderSide(color: Color(0xFF2E2A44), width: 1)),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  width: double.infinity,
                  color: const Color(0xFF1E1A33),
                  child: const Text(
                    'Cuộc hội thoại của khách',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                Expanded(
                  child: chatProvider.conversations.isEmpty
                      ? const Center(child: Text('Chưa có hội thoại', style: TextStyle(color: Colors.white38)))
                      : ListView.builder(
                    itemCount: chatProvider.conversations.length,
                    itemBuilder: (context, index) {
                      final conv = chatProvider.conversations[index];
                      final isSelected = _selectedUserId == conv['userId'];

                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        tileColor: isSelected ? const Color(0xFF1E1A33) : Colors.transparent,
                        leading: CircleAvatar(
                          backgroundColor: isSelected ? const Color(0xFFD946EF) : const Color(0xFF2E2A44),
                          child: const Icon(Icons.person, color: Colors.white),
                        ),
                        title: Text(
                          conv['userName'] ?? 'Ẩn danh',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                        subtitle: Text(
                          conv['lastMessage'] ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white38, fontSize: 12),
                        ),
                        trailing: Text(
                          DateFormat('HH:mm').format(conv['lastMessageTime']),
                          style: const TextStyle(fontSize: 10, color: Colors.white30),
                        ),
                        onTap: () => _selectUser(conv['userId'], conv['userName'] ?? 'Khách hàng'),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // 2. Phân vùng bên phải: Vùng hiển thị chi tiết tin nhắn của Client được chọn
          Expanded(
            child: _selectedUserId == null
                ? const Center(
              child: Text(
                'Vui lòng chọn một cuộc trò chuyện để bắt đầu trả lời khách hàng.',
                style: TextStyle(color: Colors.white38),
              ),
            )
                : Column(
              children: [
                // Header thanh điều hướng chat
                Container(
                  padding: const EdgeInsets.all(16),
                  color: const Color(0xFF1E1A33),
                  child: Row(
                    children: [
                      const Icon(Icons.account_circle, color: Color(0xFF8B5CF6), size: 30),
                      const SizedBox(width: 10),
                      Text(
                        _selectedUserName ?? 'Khách hàng',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 15),
                      ),
                    ],
                  ),
                ),

                // Danh sách tin nhắn chi tiết
                Expanded(
                  child: chatProvider.messages.isEmpty
                      ? const Center(child: Text('Chưa có tin nhắn nào', style: TextStyle(color: Colors.white38)))
                      : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(20),
                    itemCount: chatProvider.messages.length,
                    itemBuilder: (context, index) {
                      final message = chatProvider.messages[index];

                      // ĐỒNG BỘ LOGIC: Cứ tin nhắn nào gắn cờ isFromAdmin == true thì hiện bên phải Admin
                      final isAdmin = message.isFromAdmin;

                      return Align(
                        alignment: isAdmin ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.45,
                          ),
                          decoration: BoxDecoration(
                            color: isAdmin ? const Color(0xFF8B5CF6) : const Color(0xFF1E1A33),
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(14),
                              topRight: const Radius.circular(14),
                              bottomLeft: Radius.circular(isAdmin ? 14 : 0),
                              bottomRight: Radius.circular(isAdmin ? 0 : 14),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                message.content,
                                style: const TextStyle(color: Colors.white, fontSize: 14),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                DateFormat('HH:mm').format(message.timestamp),
                                style: TextStyle(
                                  fontSize: 9,
                                  color: isAdmin ? Colors.white70 : Colors.white38,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Thanh Bottom soạn thảo tin nhắn phản hồi khách
                Container(
                  padding: const EdgeInsets.all(16),
                  color: const Color(0xFF151126),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Nhập tin nhắn trả lời...',
                            hintStyle: const TextStyle(color: Colors.white24),
                            filled: true,
                            fillColor: const Color(0xFF1E1A33),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          ),
                          onSubmitted: (_) => _sendMessage(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      CircleAvatar(
                        backgroundColor: const Color(0xFF8B5CF6),
                        child: IconButton(
                          icon: const Icon(Icons.send, color: Colors.white, size: 16),
                          onPressed: _sendMessage,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}