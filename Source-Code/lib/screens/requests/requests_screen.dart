import 'package:material_ui/material_ui.dart';

import '../../constants/app_constants.dart';
import '../../models/community_request.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/error_state_view.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/request_card.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({
    super.key,
    required this.requests,
    required this.currentUserId,
    required this.isLoading,
    this.errorMessage,
    required this.onCreateRequest,
    required this.onStatusChanged,
    required this.onDeleteRequest,
    this.onRefresh,
  });

  final List<CommunityRequest> requests;
  final String? currentUserId;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onCreateRequest;
  final void Function(CommunityRequest request, RequestStatus status) onStatusChanged;
  final ValueChanged<CommunityRequest> onDeleteRequest;
  final Future<void> Function()? onRefresh;

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final filterLabels = ['All', 'Mine', ...RequestStatus.values.map((s) => s.label)];
    final filtered = widget.requests.where((req) {
      if (_selectedFilter == 'All') return true;
      if (_selectedFilter == 'Mine') return req.isOwnedBy(widget.currentUserId);
      return req.status.label == _selectedFilter;
    }).toList(growable: false);

    Widget content;
    if (widget.isLoading && widget.requests.isEmpty) {
      content = const LoadingIndicator(message: 'Loading community requests...');
    } else if (widget.errorMessage != null && widget.requests.isEmpty) {
      content = ErrorStateView(
        message: widget.errorMessage!,
        onRetry: widget.onRefresh != null ? () => widget.onRefresh!() : null,
      );
    } else if (filtered.isEmpty) {
      content = EmptyStateView(
        icon: Icons.forum_outlined,
        title: _selectedFilter == 'All' ? 'No community requests yet' : 'No matching requests',
        message: 'Post a request when you need help with a task or want to learn a new skill.',
        actionLabel: 'New Request',
        onAction: widget.onCreateRequest,
      );
    } else {
      final list = ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppConstants.pagePadding,
          4,
          AppConstants.pagePadding,
          96,
        ),
        itemCount: filtered.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final request = filtered[index];
          final isOwner = request.isOwnedBy(widget.currentUserId);
          return RequestCard(
            request: request,
            isOwner: isOwner,
            onStatusChanged: isOwner
                ? (status) => widget.onStatusChanged(request, status)
                : null,
            onDelete: isOwner
                ? () async {
                    final confirmed = await ConfirmDialog.show(
                      context,
                      title: 'Delete request?',
                      message: 'Remove "${request.title}" from the community board?',
                      confirmLabel: 'Delete',
                      isDestructive: true,
                    );
                    if (confirmed) {
                      widget.onDeleteRequest(request);
                    }
                  }
                : null,
          );
        },
      );
      content = widget.onRefresh != null
          ? RefreshIndicator(onRefresh: widget.onRefresh!, child: list)
          : list;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Community Requests')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.onCreateRequest,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Request'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 46,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: AppConstants.pagePadding),
                scrollDirection: Axis.horizontal,
                itemCount: filterLabels.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final label = filterLabels[index];
                  return FilterChip(
                    label: Text(label),
                    selected: _selectedFilter == label,
                    onSelected: (_) => setState(() => _selectedFilter = label),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }
}
