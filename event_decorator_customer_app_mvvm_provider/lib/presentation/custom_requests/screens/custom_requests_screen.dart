import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/network/api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../viewmodels/custom_requests_list_viewmodel.dart';
import '../viewmodels/custom_request_form_viewmodel.dart';

class CustomRequestsScreen extends StatefulWidget {
  final void Function(String msg, {bool error}) showToast;
  const CustomRequestsScreen({super.key, required this.showToast});

  @override
  State<CustomRequestsScreen> createState() => _CustomRequestsScreenState();
}

enum RequestTab { list, create }

class _CustomRequestsScreenState extends State<CustomRequestsScreen> {
  RequestTab _tab = RequestTab.list;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Custom Requests")),
      body: _tab == RequestTab.list
          ? ChangeNotifierProvider(
              create: (_) => CustomRequestsListViewModel()..load(),
              child: _CustomRequestsList(
                showToast: widget.showToast,
                onCreateTab: () => setState(() => _tab = RequestTab.create),
              ),
            )
          : ChangeNotifierProvider(
              create: (_) => CustomRequestFormViewModel(),
              child: _CustomRequestForm(
                showToast: widget.showToast,
                onBack: () => setState(() => _tab = RequestTab.list),
              ),
            ),
    );
  }
}

// LIST TAB
class _CustomRequestsList extends StatelessWidget {
  final void Function(String msg, {bool error}) showToast;
  final VoidCallback onCreateTab;
  const _CustomRequestsList({
    required this.showToast,
    required this.onCreateTab,
  });

  static const _statusOptions = ["", "pending", "accepted", "rejected"];

  Color _statusColor(String status) {
    switch (status) {
      case "pending":
        return AppColors.warning;
      case "accepted":
        return AppColors.primary;
      case "completed":
        return AppColors.success;
      case "rejected":
      case "cancelled":
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  Widget _statusBadge(String status) {
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.isEmpty ? "-" : status,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Future<void> _cancel(
    BuildContext context,
    CustomRequestsListViewModel vm,
    String id,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text("Cancel request?", style: AppTextStyles.h2),
        content: Text(
          "This can't be undone. Are you sure you want to cancel this request?",
          style: AppTextStyles.bodyMuted,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Keep it"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text("Cancel request"),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final err = await vm.cancelRequest(id);
    if (err == null) {
      showToast("Request cancelled");
    } else {
      showToast(err, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CustomRequestsListViewModel>(
      builder: (ctx, vm, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _statusOptions.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (ctx, i) {
                          final s = _statusOptions[i];
                          final selected = vm.statusFilter == s;
                          return _chip(
                            label: s.isEmpty ? "All" : s,
                            selected: selected,
                            onTap: () => vm.setStatusFilter(s),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: onCreateTab,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text("New"),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (vm.loading)
                const Padding(
                  padding: EdgeInsets.only(top: 60),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                )
              else if (vm.error != null)
                _ErrorState(message: vm.error!, onRetry: vm.load)
              else if (vm.requests.isEmpty)
                const _EmptyState()
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: vm.requests.length,
                  itemBuilder: (ctx, i) =>
                      _requestCard(context, vm, vm.requests[i]),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _chip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? AppColors.primary : AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Center(
            child: Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: selected ? Colors.white : AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _requestCard(
    BuildContext context,
    CustomRequestsListViewModel vm,
    dynamic r,
  ) {
    final images = (r["images"] as List?) ?? [];
    final status = r["status"] ?? "";
    final id = r["id"];
    final busy = vm.isCancelling(id);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r["eventType"] ?? "-", style: AppTextStyles.title),
                    const SizedBox(height: 4),
                    Text(
                      fmtDate(r["eventDate"]),
                      style: AppTextStyles.bodyMuted,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _statusBadge(status),
            ],
          ),
          const SizedBox(height: 10),
          if (r["budget"] != null)
            _infoLine(
              Icons.payments_outlined,
              "Budget: ৳${r["budget"]}",
              color: AppColors.success,
              bold: true,
            ),
          if (r["venue"] != null) ...[
            const SizedBox(height: 4),
            _infoLine(Icons.location_on_outlined, "Venue: ${r["venue"]}"),
          ],
          if (r["description"] != null &&
              r["description"].toString().isNotEmpty) ...[
            const SizedBox(height: 4),
            _infoLine(
              Icons.edit_note_outlined,
              "Description: ${r["description"]}",
              maxLines: 2,
            ),
          ],
          if (images.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 56,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: images.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (ctx, i) => ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    images[i]["imageUrl"],
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, stack) => Container(
                      width: 56,
                      height: 56,
                      color: AppColors.surfaceMuted,
                      child: const Icon(
                        Icons.broken_image_outlined,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
          if (status == "pending") ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton(
                onPressed: busy ? null : () => _cancel(context, vm, id),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                ),
                child: busy
                    ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.error,
                        ),
                      )
                    : const Text("Cancel Request"),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoLine(
    IconData icon,
    String text, {
    int maxLines = 1,
    Color? color,
    bool bold = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: color ?? AppColors.textSecondary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodyMuted.copyWith(
              color: color ?? AppColors.textSecondary,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
            ),
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

// CREATE FORM TAB
class _CustomRequestForm extends StatefulWidget {
  final void Function(String msg, {bool error}) showToast;
  final VoidCallback onBack;
  const _CustomRequestForm({required this.showToast, required this.onBack});

  @override
  State<_CustomRequestForm> createState() => __CustomRequestFormState();
}

class __CustomRequestFormState extends State<_CustomRequestForm> {
  final _budgetCtrl = TextEditingController();
  final _eventDateCtrl = TextEditingController();
  final _venueCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  List<XFile> _pickedImages = [];
  String? _selectedCategory;
  DateTime? _selectedEventDateTime;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadCategories());
  }

  Future<void> _loadCategories() async {
    final vm = context.read<CustomRequestFormViewModel>();
    final err = await vm.loadCategories();
    if (err != null && mounted) {
      widget.showToast(err, error: true);
    }
  }

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final images = await picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() => _pickedImages = images);
    }
  }

  String _fmtPicked(DateTime dt) {
    final date =
        "${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}";
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final ampm = dt.hour >= 12 ? "PM" : "AM";
    final minute = dt.minute.toString().padLeft(2, '0');
    return "$date $hour:$minute $ampm";
  }

  Future<void> _submit() async {
    if (_selectedEventDateTime == null) {
      widget.showToast("Select event date & time", error: true);
      return;
    }
    final vm = context.read<CustomRequestFormViewModel>();
    final err = await vm.submit(
      eventType: _selectedCategory,
      budget: _budgetCtrl.text,
      eventDate: _selectedEventDateTime!.toUtc().toIso8601String(),
      venue: _venueCtrl.text,
      description: _descriptionCtrl.text,
      images: _pickedImages,
    );
    if (!mounted) return;
    if (err == null) {
      widget.showToast("Request submitted successfully");
      widget.onBack();
    } else {
      widget.showToast(err, error: true);
    }
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: AppTextStyles.caption),
  );

  @override
  Widget build(BuildContext context) {
    return Consumer<CustomRequestFormViewModel>(
      builder: (ctx, vm, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextButton.icon(
                onPressed: widget.onBack,
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text("Back to Requests"),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.05),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Create Custom Request", style: AppTextStyles.h2),
                    const SizedBox(height: 4),
                    Text(
                      "Tell us what you have in mind and we'll get back to you",
                      style: AppTextStyles.bodyMuted,
                    ),
                    const SizedBox(height: 18),

                    _label("Event Type *"),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedCategory,
                      style: AppTextStyles.body,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(
                          Icons.celebration_outlined,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      items: vm.categories
                          .map(
                            (c) => DropdownMenuItem(
                              value: c["value"],
                              child: Text(c["label"]!),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _selectedCategory = v),
                    ),
                    const SizedBox(height: 14),

                    _label("Budget (৳) *"),
                    TextField(
                      controller: _budgetCtrl,
                      keyboardType: TextInputType.number,
                      style: AppTextStyles.body,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(
                          Icons.payments_outlined,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    _label("Event Date *"),
                    TextField(
                      controller: _eventDateCtrl,
                      readOnly: true,
                      style: AppTextStyles.body,
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365),
                          ),
                        );
                        if (date == null) return;
                        if (!context.mounted) return;

                        final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.now(),
                        );
                        if (time == null) return;

                        final combined = DateTime(
                          date.year,
                          date.month,
                          date.day,
                          time.hour,
                          time.minute,
                        );
                        setState(() {
                          _selectedEventDateTime = combined;
                          _eventDateCtrl.text = _fmtPicked(combined);
                        });
                      },
                      decoration: const InputDecoration(
                        hintText: "Select date & time",
                        prefixIcon: Icon(
                          Icons.event_outlined,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    _label("Venue *"),
                    TextField(
                      controller: _venueCtrl,
                      style: AppTextStyles.body,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(
                          Icons.location_on_outlined,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    _label("Description"),
                    TextField(
                      controller: _descriptionCtrl,
                      maxLines: 3,
                      style: AppTextStyles.body,
                      decoration: const InputDecoration(
                        hintText:
                            "A few details about what you're picturing...",
                      ),
                    ),
                    const SizedBox(height: 14),

                    _label("Inspiration Images (optional)"),
                    OutlinedButton.icon(
                      onPressed: _pickImages,
                      icon: const Icon(Icons.image_outlined, size: 18),
                      label: Text(
                        _pickedImages.isEmpty
                            ? "Choose images"
                            : "${_pickedImages.length} image(s) selected",
                      ),
                    ),
                    if (_pickedImages.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: _pickedImages
                            .map<Widget>(
                              (f) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceMuted,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  f.name,
                                  style: AppTextStyles.caption.copyWith(
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: vm.submitting ? null : _submit,
                        child: vm.submitting
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text("Submit Request"),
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
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.request_quote_outlined,
            color: AppColors.textSecondary,
            size: 30,
          ),
          const SizedBox(height: 10),
          Text("No requests yet", style: AppTextStyles.bodyMuted),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 34),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(color: AppColors.error),
            ),
            const SizedBox(height: 14),
            OutlinedButton(onPressed: onRetry, child: const Text("Retry")),
          ],
        ),
      ),
    );
  }
}
