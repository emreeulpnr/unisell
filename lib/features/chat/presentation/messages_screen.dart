import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import 'chat_screen.dart';

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Mesajlar",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: _mockConversations.length,
        itemBuilder: (context, index) {
          final conversation = _mockConversations[index];
          return _ConversationTile(conversation: conversation);
        },
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  final Conversation conversation;

  const _ConversationTile({required this.conversation});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      leading: Stack(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundImage: NetworkImage(conversation.imageUrl),
            backgroundColor: Colors.grey.shade200,
          ),
          if (conversation.isOnline)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
        ],
      ),
      title: Text(
        conversation.name,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          conversation.lastMessage,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: conversation.unreadCount > 0 ? Colors.black87 : Colors.grey,
            fontWeight: conversation.unreadCount > 0
                ? FontWeight.bold
                : FontWeight.normal,
          ),
        ),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            conversation.time,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
              fontWeight: conversation.unreadCount > 0
                  ? FontWeight.bold
                  : FontWeight.normal,
            ),
          ),
          if (conversation.unreadCount > 0) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: AppTheme.primaryColor,
                shape: BoxShape.circle,
              ),
              child: Text(
                conversation.unreadCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatScreen(sellerName: conversation.name),
          ),
        );
      },
    );
  }
}

class Conversation {
  final String id;
  final String name;
  final String imageUrl;
  final String lastMessage;
  final String time;
  final int unreadCount;
  final bool isOnline;

  const Conversation({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.lastMessage,
    required this.time,
    this.unreadCount = 0,
    this.isOnline = false,
  });
}

// Mock Data
const List<Conversation> _mockConversations = [
  Conversation(
    id: '1',
    name: 'Ahmet Yılmaz',
    imageUrl: 'https://i.pravatar.cc/150?u=a',
    lastMessage: 'Tamamdır, yarın okulda görüşürüz.',
    time: '14:30',
    unreadCount: 2,
    isOnline: true,
  ),
  Conversation(
    id: '2',
    name: 'Zeynep Kaya',
    imageUrl: 'https://i.pravatar.cc/150?u=z',
    lastMessage: 'Kitabın durumu nasıl?',
    time: 'Dün',
    unreadCount: 0,
  ),
  Conversation(
    id: '3',
    name: 'Mehmet Demir',
    imageUrl: 'https://i.pravatar.cc/150?u=m',
    lastMessage: 'Fiyatta son ne olur?',
    time: 'Pzt',
    unreadCount: 0,
  ),
];
