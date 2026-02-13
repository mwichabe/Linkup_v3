import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/app_controllers.dart';
import '../../services/socket_service.dart';
import '../../theme/app_theme.dart';

class MessagesView extends StatelessWidget {
  const MessagesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LinkUpColors.bg,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShaderMask(
              shaderCallback: (b) => LinkUpColors.logoGradient.createShader(b),
              child: const Text('Messages',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: Consumer<MessagesController>(
        builder: (_, ctrl, __) {
          if (ctrl.isLoading) {
            return _LoadingSkeleton();
          }
          if (ctrl.conversations.isEmpty) {
            return _EmptyMessages();
          }
          return Column(
            children: [
              _SearchBar(),
              Expanded(
                child: RefreshIndicator(
                  color: LinkUpColors.primary,
                  backgroundColor: LinkUpColors.surface,
                  onRefresh: ctrl.loadConversations,
                  child: ListView.builder(
                    itemCount: ctrl.conversations.length,
                    itemBuilder: (_, i) => _ConversationTile(conv: ctrl.conversations[i]),
                  ),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: LinkUpColors.primary,
        onPressed: () {},
        child: const Icon(Icons.add_comment_outlined, color: Colors.white),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: LinkUpColors.surfaceVariant,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const TextField(
          style: TextStyle(color: LinkUpColors.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            hintText: 'Search conversations...',
            hintStyle: TextStyle(color: LinkUpColors.textTertiary),
            prefixIcon: Icon(Icons.search, color: LinkUpColors.textTertiary, size: 20),
            border: InputBorder.none,
            isDense: true,
            contentPadding: EdgeInsets.symmetric(vertical: 10),
          ),
        ),
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  final Map<String, dynamic> conv;
  const _ConversationTile({required this.conv});

  @override
  Widget build(BuildContext context) {
    final participants = List.from(conv['participants'] ?? []);
    // Find the other participant (not current user)
    final other = participants.length > 1 ? participants.last : participants.first;
    final avatar = other['avatar']?['url'] as String? ?? '';
    final username = other['username'] as String? ?? '';
    final isOnline = other['isOnline'] == true;
    final lastMessage = conv['lastMessage'] as Map<String, dynamic>?;
    final unread = (conv['myUnreadCount'] ?? 0) as int;
    final isGroup = conv['isGroup'] == true;

    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => ChatView(conversation: conv))),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundImage: avatar.isNotEmpty ? NetworkImage(avatar) : null,
                  backgroundColor: LinkUpColors.surfaceVariant,
                  child: avatar.isEmpty
                      ? Text(username.isNotEmpty ? username[0].toUpperCase() : '?',
                          style: const TextStyle(color: LinkUpColors.textPrimary, fontWeight: FontWeight.w700))
                      : null,
                ),
                if (isOnline)
                  Positioned(
                    bottom: 2,
                    right: 2,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: LinkUpColors.success,
                        shape: BoxShape.circle,
                        border: Border.all(color: LinkUpColors.bg, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isGroup ? (conv['groupName'] ?? 'Group') : username,
                    style: TextStyle(
                      color: LinkUpColors.textPrimary,
                      fontWeight: unread > 0 ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    lastMessage?['text'] ?? lastMessage?['type'] ?? 'Say hello!',
                    style: TextStyle(
                      color: unread > 0 ? LinkUpColors.textPrimary : LinkUpColors.textSecondary,
                      fontSize: 13,
                      fontWeight: unread > 0 ? FontWeight.w600 : FontWeight.normal,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (lastMessage != null)
                  Text(
                    Lu.timeAgo(DateTime.tryParse(lastMessage['createdAt'] ?? '') ?? DateTime.now()),
                    style: const TextStyle(color: LinkUpColors.textTertiary, fontSize: 11),
                  ),
                const SizedBox(height: 4),
                if (unread > 0)
                  Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [LinkUpColors.primary, LinkUpColors.gradientB],
                      ),
                    ),
                    child: Center(
                      child: Text(
                        unread > 9 ? '9+' : '$unread',
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Chat View ────────────────────────────────────────────────────────────────
class ChatView extends StatefulWidget {
  final Map<String, dynamic> conversation;
  const ChatView({super.key, required this.conversation});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final _textCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _showAISuggestions = false;
  List<String> _suggestions = [];

  String get _convId => widget.conversation['_id'];

  @override
  void initState() {
    super.initState();
    final msgCtrl = context.read<MessagesController>();
    msgCtrl.loadMessages(_convId);

    // Socket listeners
    final socket = context.read<SocketService>();
    socket.joinConversation(_convId);
    socket.on('new_message', _onNewMessage);
    socket.on('typing', _onTyping);
    socket.on('stopped_typing', _onStopTyping);
  }

  @override
  void dispose() {
    final socket = context.read<SocketService>();
    socket.leaveConversation(_convId);
    socket.off('new_message', _onNewMessage);
    socket.off('typing', _onTyping);
    socket.off('stopped_typing', _onStopTyping);
    _textCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onNewMessage(data) {
    context.read<MessagesController>().addIncomingMessage(_convId, Map<String, dynamic>.from(data));
    _scrollToBottom();
  }

  void _onTyping(data) {
    context.read<MessagesController>().setTyping(_convId, true);
  }

  void _onStopTyping(data) {
    context.read<MessagesController>().setTyping(_convId, false);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send() async {
    final text = _textCtrl.text.trim();
    if (text.isEmpty) return;
    _textCtrl.clear();
    context.read<SocketService>().stopTyping(_convId);

    await context.read<MessagesController>().sendMessage(_convId, text);
    _scrollToBottom();
  }

  Future<void> _loadSuggestions() async {
    final api = context.read<MessagesController>();
    // TODO: call AI suggestions API
    setState(() {
      _showAISuggestions = !_showAISuggestions;
      _suggestions = ['Sounds good! 👍', 'On my way!', 'Let\'s do it 🎉'];
    });
  }

  @override
  Widget build(BuildContext context) {
    final participants = List.from(widget.conversation['participants'] ?? []);
    final other = participants.length > 1 ? participants.last : participants.first;

    return Scaffold(
      backgroundColor: LinkUpColors.bg,
      appBar: AppBar(
        backgroundColor: LinkUpColors.bg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundImage: (other['avatar']?['url'] as String?)?.isNotEmpty == true
                  ? NetworkImage(other['avatar']['url'] as String)
                  : null,
              backgroundColor: LinkUpColors.surfaceVariant,
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  other['username'] ?? '',
                  style: const TextStyle(
                    color: LinkUpColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  other['isOnline'] == true ? 'Active now' : 'Active recently',
                  style: TextStyle(
                    color: other['isOnline'] == true ? LinkUpColors.success : LinkUpColors.textTertiary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.call_outlined), onPressed: () {}),
          IconButton(icon: const Icon(Icons.videocam_outlined), onPressed: () {}),
          IconButton(icon: const Icon(Icons.info_outlined), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Consumer<MessagesController>(
              builder: (_, ctrl, __) {
                final messages = ctrl.getMessages(_convId);
                final isTyping = ctrl.typing[_convId] == true;

                return ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: messages.length + (isTyping ? 1 : 0),
                  itemBuilder: (_, i) {
                    if (i == messages.length) {
                      return _TypingIndicator();
                    }
                    final msg = messages[i];
                    final isMine = true; // TODO: compare with current user id
                    return _MessageBubble(message: msg, isMine: isMine);
                  },
                );
              },
            ),
          ),
          // AI suggestions
          if (_showAISuggestions && _suggestions.isNotEmpty)
            Container(
              height: 44,
              color: LinkUpColors.surface,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                itemCount: _suggestions.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () {
                    _textCtrl.text = _suggestions[i];
                    setState(() => _showAISuggestions = false);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      border: Border.all(color: LinkUpColors.primary.withOpacity(0.5)),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(_suggestions[i],
                        style: const TextStyle(color: LinkUpColors.primary, fontSize: 13)),
                  ),
                ),
              ),
            ),
          // Input
          _ChatInput(
            controller: _textCtrl,
            onSend: _send,
            onAI: _loadSuggestions,
            onTyping: () {
              context.read<SocketService>().startTyping(_convId);
              Future.delayed(const Duration(seconds: 2), () {
                context.read<SocketService>().stopTyping(_convId);
              });
            },
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final Map<String, dynamic> message;
  final bool isMine;
  const _MessageBubble({required this.message, required this.isMine});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          gradient: isMine
              ? const LinearGradient(
                  colors: [LinkUpColors.primary, LinkUpColors.gradientB],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isMine ? null : LinkUpColors.surfaceVariant,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isMine ? 18 : 4),
            bottomRight: Radius.circular(isMine ? 4 : 18),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              message['text'] ?? '',
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
            const SizedBox(height: 2),
            Text(
              Lu.timeAgo(DateTime.tryParse(message['createdAt'] ?? '') ?? DateTime.now()),
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: LinkUpColors.surfaceVariant,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) => _Dot(delay: i * 200)),
        ),
      ),
    );
  }
}

class _Dot extends StatefulWidget {
  final int delay;
  const _Dot({required this.delay});
  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) => Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: LinkUpColors.textSecondary.withOpacity(0.3 + _ctrl.value * 0.7),
          ),
        ),
      ),
    );
  }
}

class _ChatInput extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback onAI;
  final VoidCallback onTyping;
  const _ChatInput({required this.controller, required this.onSend, required this.onAI, required this.onTyping});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: LinkUpColors.surface,
          border: const Border(top: BorderSide(color: LinkUpColors.divider, width: 0.5)),
        ),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.add_circle_outline, color: LinkUpColors.primary),
              onPressed: () {},
            ),
            Expanded(
              child: Container(
                constraints: const BoxConstraints(maxHeight: 120),
                decoration: BoxDecoration(
                  color: LinkUpColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: controller,
                  onChanged: (_) => onTyping(),
                  maxLines: null,
                  style: const TextStyle(color: LinkUpColors.textPrimary, fontSize: 14),
                  decoration: const InputDecoration(
                    hintText: 'Message...',
                    hintStyle: TextStyle(color: LinkUpColors.textTertiary),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.auto_awesome, color: LinkUpColors.secondary, size: 20),
              tooltip: 'AI suggestions',
              onPressed: onAI,
            ),
            GestureDetector(
              onTap: onSend,
              child: Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [LinkUpColors.primary, LinkUpColors.gradientB],
                  ),
                ),
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyMessages extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ShaderMask(
            shaderCallback: (b) => LinkUpColors.logoGradient.createShader(b),
            child: const Icon(Icons.chat_bubble_outline, size: 64, color: Colors.white),
          ),
          const SizedBox(height: 16),
          const Text('No messages yet',
              style: TextStyle(color: LinkUpColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          const Text('Start a conversation with someone you follow',
              style: TextStyle(color: LinkUpColors.textSecondary, fontSize: 14),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _LoadingSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 8,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            const CircleAvatar(radius: 26, backgroundColor: LinkUpColors.surfaceVariant),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(width: 120, height: 12, color: LinkUpColors.surfaceVariant),
                  const SizedBox(height: 6),
                  Container(width: double.infinity, height: 10, color: LinkUpColors.surfaceVariant),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
