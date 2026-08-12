import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/network/api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../viewmodels/chat_viewmodel.dart';
import '../../common/widgets/fullscreen_image_viewer.dart';

class ChatScreen extends StatelessWidget {
  final void Function(String msg, {bool error}) showToast;
  final bool isFullScreen;
  final VoidCallback onToggleFullScreen;

  const ChatScreen({
    super.key,
    required this.showToast,
    required this.isFullScreen,
    required this.onToggleFullScreen,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ChatViewModel()..init(),
      child: _ChatView(
        showToast: showToast,
        isFullScreen: isFullScreen,
        onToggleFullScreen: onToggleFullScreen,
      ),
    );
  }
}

class _ChatView extends StatefulWidget {
  final void Function(String msg, {bool error}) showToast;
  final bool isFullScreen;
  final VoidCallback onToggleFullScreen;

  const _ChatView({
    required this.showToast,
    required this.isFullScreen,
    required this.onToggleFullScreen,
  });

  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  final _messageCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  late ChatViewModel _vm;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _vm = context.read<ChatViewModel>();
      _vm.onNewMessage = _scrollToBottom;
      _vm.onSendError = (err) => widget.showToast(err, error: true);
      _vm.onMessageSent = () => _messageCtrl.clear();
      if (_vm.loadFailed) {
        widget.showToast("Could not load chat history", error: true);
      }
    });
  }

  @override
  void dispose() {
    _messageCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _uploadImage(ChatViewModel vm) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    final bytes = await image.readAsBytes();
    final err = await vm.uploadAndSendImage(bytes, image.name);
    if (err != null && mounted) {
      widget.showToast(err, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatViewModel>(
      builder: (ctx, vm, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            titleSpacing: 0,
            title: Row(
              children: [
                const SizedBox(width: 15),
                const Text("Support Chat"),
                const SizedBox(width: 120),
                _statusPill(vm.socketConnected),
              ],
            ),
            actions: [
              IconButton(
                icon: Icon(
                  widget.isFullScreen
                      ? Icons.fullscreen_exit
                      : Icons.fullscreen,
                ),
                onPressed: widget.onToggleFullScreen,
                tooltip: widget.isFullScreen
                    ? "Exit full screen"
                    : "Full screen",
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: vm.messages.isEmpty
                    ? _EmptyChat()
                    : ListView.builder(
                        controller: _scrollCtrl,
                        padding: const EdgeInsets.all(14),
                        itemCount: vm.messages.length,
                        itemBuilder: (ctx, i) =>
                            _messageBubble(vm, vm.messages[i]),
                      ),
              ),
              Container(
                padding: widget.isFullScreen
                    ? const EdgeInsets.fromLTRB(12, 10, 12, 47)
                    : const EdgeInsets.fromLTRB(12, 10, 12, 10),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: const Border(
                    top: BorderSide(color: AppColors.divider),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.image_outlined,
                        color: AppColors.primary,
                      ),
                      onPressed: () => _uploadImage(vm),
                      tooltip: "Send image",
                    ),
                    Expanded(
                      child: Container(
                        constraints: const BoxConstraints(maxHeight: 120),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: TextField(
                          controller: _messageCtrl,
                          maxLines: null,
                          style: AppTextStyles.body,
                          decoration: const InputDecoration(
                            hintText: "Type a message...",
                            isDense: true,
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 44,
                      height: 44,
                      child: ElevatedButton(
                        onPressed: (vm.socketConnected && !vm.sending)
                            ? () =>
                                  vm.sendMessage(text: _messageCtrl.text.trim())
                            : null,
                        style: ElevatedButton.styleFrom(
                          shape: const CircleBorder(),
                          padding: EdgeInsets.zero,
                        ),
                        child: vm.sending
                            ? const SizedBox(
                                height: 16,
                                width: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.send, size: 18),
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

  Widget _statusPill(bool connected) {
    final color = connected ? AppColors.success : AppColors.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            connected ? "Online" : "Offline",
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _messageBubble(ChatViewModel vm, dynamic m) {
    final mine = m["senderId"] == vm.currentUserId;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: mine ? AppColors.primary : AppColors.surfaceMuted,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(mine ? 16 : 4),
            bottomRight: Radius.circular(mine ? 4 : 16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (m["text"] != null && m["text"].toString().isNotEmpty)
              Text(
                m["text"],
                style: AppTextStyles.body.copyWith(
                  color: mine ? Colors.white : AppColors.textPrimary,
                ),
              ),
            if (m["imageUrl"] != null && m["imageUrl"].toString().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: GestureDetector(
                  onTap: () => FullscreenImageViewer.open(
                    context,
                    imageUrls: [m["imageUrl"]],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      m["imageUrl"],
                      width: 200,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => Container(
                        width: 200,
                        height: 140,
                        color: AppColors.surfaceMuted,
                        child: const Icon(
                          Icons.broken_image_outlined,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 4),
            Text(
              fmtDate(m["createdAt"]),
              style: TextStyle(
                fontSize: 10,
                color: mine
                    ? Colors.white.withValues(alpha: 0.75)
                    : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyChat extends StatelessWidget {
  const _EmptyChat();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.chat_bubble_outline,
                color: AppColors.primary,
                size: 26,
              ),
            ),
            const SizedBox(height: 14),
            Text("No messages yet", style: AppTextStyles.title),
            const SizedBox(height: 4),
            Text(
              "Start a conversation with our team",
              style: AppTextStyles.bodyMuted,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
