import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../viewmodels/chat_viewmodel.dart';
import '../../common/widgets/fullscreen_image_viewer.dart';

class ChatScreen extends StatelessWidget {
  final void Function(String msg, {bool error}) showToast;
  const ChatScreen({super.key, required this.showToast});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ChatViewModel()..init(),
      child: _ChatView(showToast: showToast),
    );
  }
}

class _ChatView extends StatefulWidget {
  final void Function(String msg, {bool error}) showToast;
  const _ChatView({required this.showToast});

  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  final _messageCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _searchCtrl = TextEditingController();
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<ChatViewModel>();
      vm.onNewMessage = _scrollToBottom;
      vm.onSendError = (err) => widget.showToast(err, error: true);
      vm.onMessageSent = () => _messageCtrl.clear();
    });
  }

  @override
  void dispose() {
    _messageCtrl.dispose();
    _scrollCtrl.dispose();
    _searchCtrl.dispose();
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

  List _filteredThreads(List threads) {
    if (_searchQuery.isEmpty) return threads;
    final q = _searchQuery.toLowerCase();
    return threads.where((t) {
      final customer = t["customer"];
      final name = (customer["name"] ?? "").toString().toLowerCase();
      final phone = (customer["phone"] ?? "").toString().toLowerCase();
      return name.contains(q) || phone.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatViewModel>(
      builder: (ctx, vm, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Chat", style: AppTextStyles.pageTitle),
            const SizedBox(height: 4),
            Text(
              "Conversations with customers",
              style: AppTextStyles.bodyMuted,
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 580,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  //  thread list
                  Container(
                    width: 280,
                    height: 580,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.05),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: TextField(
                            controller: _searchCtrl,
                            onChanged: (v) => setState(() => _searchQuery = v),
                            style: AppTextStyles.body,
                            decoration: const InputDecoration(
                              hintText: "Search name or phone...",
                              isDense: true,
                              prefixIcon: Icon(
                                Icons.search,
                                size: 19,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                        const Divider(height: 1, color: AppColors.divider),
                        Expanded(
                          child: vm.loadingThreads
                              ? const Center(
                                  child: CircularProgressIndicator(
                                    color: AppColors.primary,
                                  ),
                                )
                              : vm.error != null
                              ? Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Text(
                                    vm.error!,
                                    style: AppTextStyles.body.copyWith(
                                      color: AppColors.error,
                                    ),
                                  ),
                                )
                              : Builder(
                                  builder: (ctx) {
                                    final filtered = _filteredThreads(
                                      vm.threads,
                                    );
                                    if (filtered.isEmpty) {
                                      return Center(
                                        child: Text(
                                          vm.threads.isEmpty
                                              ? "No conversations yet"
                                              : "No matches found",
                                          style: AppTextStyles.bodyMuted,
                                        ),
                                      );
                                    }
                                    return ListView(
                                      children: filtered.map<Widget>((t) {
                                        final customer = t["customer"];
                                        final lastMessage = t["lastMessage"];
                                        final userId = customer["id"];
                                        final active =
                                            vm.activeThreadUserId == userId;
                                        final lastText =
                                            lastMessage?["text"] ??
                                            (lastMessage?["imageUrl"] != null
                                                ? "[Image]"
                                                : "");
                                        return InkWell(
                                          onTap: () => vm.openThread(userId),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 12,
                                            ),
                                            decoration: BoxDecoration(
                                              color: active
                                                  ? AppColors.primaryLight
                                                  : Colors.transparent,
                                              border: const Border(
                                                bottom: BorderSide(
                                                  color: AppColors.divider,
                                                ),
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                _ChatAvatar(
                                                  avatarUrl:
                                                      customer["avatarUrl"],
                                                  name:
                                                      (customer["name"] ?? "?")
                                                          .toString(),
                                                  radius: 18,
                                                  active: active,
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        customer["name"] ?? "-",
                                                        style: AppTextStyles
                                                            .body
                                                            .copyWith(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                            ),
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                      if (lastText
                                                          .toString()
                                                          .isNotEmpty)
                                                        Text(
                                                          lastText,
                                                          style: AppTextStyles
                                                              .bodyMuted,
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  //  chat window
                  Expanded(
                    child: Container(
                      height: 580,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.05),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          if (vm.activeThreadUserId != null)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              decoration: const BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(color: AppColors.divider),
                                ),
                              ),
                              child: Row(
                                children: [
                                  _ChatAvatar(
                                    avatarUrl: vm.activeCustomer?["avatarUrl"],
                                    name: (vm.activeCustomer?["name"] ?? "?")
                                        .toString(),
                                    radius: 18,
                                  ),
                                  const SizedBox(width: 10),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        vm.activeCustomer?["name"] ?? "-",
                                        style: AppTextStyles.title,
                                      ),
                                      if (vm.activeCustomer?["phone"] != null &&
                                          vm.activeCustomer!["phone"]
                                              .toString()
                                              .isNotEmpty)
                                        Text(
                                          vm.activeCustomer!["phone"],
                                          style: AppTextStyles.bodyMuted,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          Expanded(
                            child: vm.activeThreadUserId == null
                                ? _EmptySelection()
                                : vm.loadingMessages
                                ? const Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.primary,
                                    ),
                                  )
                                : ListView.builder(
                                    controller: _scrollCtrl,
                                    padding: const EdgeInsets.all(14),
                                    itemCount: vm.messages.length,
                                    itemBuilder: (ctx, i) =>
                                        _messageBubble(vm, vm.messages[i]),
                                  ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: const BoxDecoration(
                              border: Border(
                                top: BorderSide(color: AppColors.divider),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _messageCtrl,
                                    enabled: vm.activeThreadUserId != null,
                                    style: AppTextStyles.body,
                                    decoration: const InputDecoration(
                                      hintText: "Type a message...",
                                    ),
                                    onSubmitted: (_) => vm.sendMessage(
                                      _messageCtrl.text.trim(),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                SizedBox(
                                  height: 46,
                                  child: ElevatedButton(
                                    onPressed:
                                        (vm.activeThreadUserId != null &&
                                            !vm.sending)
                                        ? () => vm.sendMessage(
                                            _messageCtrl.text.trim(),
                                          )
                                        : null,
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
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _messageBubble(ChatViewModel vm, dynamic m) {
    final mine = m["senderId"] == vm.currentUserId;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 340),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: mine ? AppColors.primary : AppColors.surfaceMuted,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(14),
            topRight: const Radius.circular(14),
            bottomLeft: Radius.circular(mine ? 14 : 4),
            bottomRight: Radius.circular(mine ? 4 : 14),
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
            if (m["imageUrl"] != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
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
          ],
        ),
      ),
    );
  }
}

class _EmptySelection extends StatelessWidget {
  const _EmptySelection();

  @override
  Widget build(BuildContext context) {
    return Center(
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
          Text("Select a conversation", style: AppTextStyles.title),
          const SizedBox(height: 4),
          Text(
            "Pick a customer from the list to view messages",
            style: AppTextStyles.bodyMuted,
          ),
        ],
      ),
    );
  }
}

//  CHAT AVATAR
class _ChatAvatar extends StatefulWidget {
  final String? avatarUrl;
  final String name;
  final double radius;
  final bool active;

  const _ChatAvatar({
    required this.avatarUrl,
    required this.name,
    this.radius = 18,
    this.active = false,
  });

  @override
  State<_ChatAvatar> createState() => _ChatAvatarState();
}

class _ChatAvatarState extends State<_ChatAvatar> {
  bool _failed = false;

  @override
  void didUpdateWidget(covariant _ChatAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.avatarUrl != widget.avatarUrl) {
      _failed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final url = widget.avatarUrl;
    final hasImage = url != null && url.isNotEmpty && !_failed;
    final bgColor = widget.active ? AppColors.primary : AppColors.surfaceMuted;

    return ClipOval(
      child: Container(
        width: widget.radius * 2,
        height: widget.radius * 2,
        color: bgColor,
        alignment: Alignment.center,
        child: hasImage
            ? Image.network(
                url,
                fit: BoxFit.cover,
                width: widget.radius * 2,
                height: widget.radius * 2,
                errorBuilder: (ctx, err, stack) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) setState(() => _failed = true);
                  });
                  return _initial();
                },
              )
            : _initial(),
      ),
    );
  }

  Widget _initial() {
    return Text(
      widget.name.trim().isNotEmpty
          ? widget.name.trim().characters.first.toUpperCase()
          : "?",
      style: TextStyle(
        color: widget.active ? Colors.white : AppColors.textSecondary,
        fontWeight: FontWeight.w700,
        fontSize: widget.radius * 0.72,
      ),
    );
  }
}
