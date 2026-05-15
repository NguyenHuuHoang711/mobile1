import 'package:flutter/material.dart';
import '../core/constants.dart';
import 'add_friend.dart';
import 'package:provider/provider.dart';
import '../services/api_client.dart';
import '../services/conversation_service.dart';
import '../models/index.dart';

class ChatDetailScreen extends StatefulWidget {
  final String name;
  final String avatar;
  final String? conversationId;

  const ChatDetailScreen({
    super.key,
    required this.name,
    required this.avatar,
    this.conversationId,
  });

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  List<Message> _messages = [];
  bool _isLoading = false;
  String? _error;
  final TextEditingController _controller = TextEditingController();

  ConversationService? _conversationService;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final apiClient = Provider.of<ApiClient>(context, listen: false);
      _conversationService = ConversationService(apiClient);
      if (widget.conversationId != null) {
        _fetchMessages();
      }
    });
  }

  Future<void> _fetchMessages() async {
    if (widget.conversationId == null) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final msgs = await _conversationService!.getMessages(
        widget.conversationId!,
      );
      print('[FETCH MESSAGES] $msgs');
      setState(() {
        _messages = msgs;
        _isLoading = false;
      });
    } catch (e) {
      print('[API ERROR] $e');
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty || widget.conversationId == null) return;
    try {
      print('[SEND MESSAGE] $text');
      final msg = await _conversationService!.sendMessage(
        conversationId: widget.conversationId!,
        content: text,
      );
      print('[NEW MESSAGE RESPONSE] $msg');
      setState(() {
        _messages.add(msg);
        _controller.clear();
      });
    } catch (e) {
      print('[API ERROR] $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundImage: NetworkImage(widget.avatar),
            ),
            const SizedBox(width: 10),
            Text(
              widget.name,
              style: const TextStyle(
                color: textColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.add_circle_outline,
              color: primaryColor,
              size: 28,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddFriendScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                ? Center(child: Text('Error: $_error'))
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: _messages.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return const Center(
                          child: Text(
                            'Messages',
                            style: TextStyle(color: hintColor, fontSize: 12),
                          ),
                        );
                      }
                      final m = _messages[index - 1];
                      final currentUserId = '';
                      final isMe =
                          m.senderId ==
                          currentUserId; // determine if message is from current user (no auth context available)
                      if (isMe) {
                        return _buildOutgoingMessage(m.content);
                      } else {
                        final avatarUrl = m.sender?.avatarUrl ?? widget.avatar;
                        final time = m.createdAt
                            .toIso8601String()
                            .split('T')
                            .last
                            .split('.')
                            .first;
                        return _buildIncomingMessage(
                          m.content,
                          time,
                          avatarUrl,
                        );
                      }
                    },
                  ),
          ),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildIncomingMessage(
    String text,
    String time,
    String avatarUrl, {
    bool hideAvatar = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          hideAvatar
              ? const SizedBox(width: 30)
              : CircleAvatar(
                  radius: 15,
                  backgroundImage: NetworkImage(avatarUrl),
                ),
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!hideAvatar && time.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Text(
                      '${widget.name}  $time',
                      style: const TextStyle(fontSize: 11, color: hintColor),
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 12,
                  ),
                  decoration: const BoxDecoration(
                    color: primaryColor,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(5),
                      topRight: Radius.circular(15),
                      bottomLeft: Radius.circular(15),
                      bottomRight: Radius.circular(15),
                    ),
                  ),
                  child: Text(
                    text,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 50),
        ],
      ),
    );
  }

  Widget _buildOutgoingMessage(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          const SizedBox(width: 50),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(15),
                  topRight: Radius.circular(5),
                  bottomLeft: Radius.circular(15),
                  bottomRight: Radius.circular(15),
                ),
              ),
              child: Text(
                text,
                style: const TextStyle(
                  color: textColor,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            const Icon(Icons.mic_none, color: hintColor, size: 28),
            const SizedBox(width: 15),
            const Icon(Icons.image_outlined, color: hintColor, size: 28),
            const SizedBox(width: 15),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    hintText: 'Type message',
                    hintStyle: TextStyle(color: hintColor),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 15),
            GestureDetector(
              onTap: _sendMessage,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: primaryColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.send, color: Colors.white, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
