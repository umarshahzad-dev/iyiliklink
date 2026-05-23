import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/task_feed_provider.dart';
import '../../widgets/task_card.dart';
import '../../widgets/empty_state.dart';
import 'volunteer_task_detail_screen.dart';

class TaskDiscoverScreen extends StatefulWidget {
  const TaskDiscoverScreen({super.key});

  @override
  State<TaskDiscoverScreen> createState() => _TaskDiscoverScreenState();
}

class _TaskDiscoverScreenState extends State<TaskDiscoverScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScrollingViewportMutated);

    // Defer initialization to run smoothly post structural painting routines
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskFeedProvider>().initialRefreshFeed();
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScrollingViewportMutated);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScrollingViewportMutated() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<TaskFeedProvider>().fetchNextTaskBatchSegment();
    }
  }

  @override
  Widget build(BuildContext context) {
    final feedProvider = context.watch<TaskFeedProvider>();

    if (feedProvider.globalTasks.isEmpty && feedProvider.isLoadingNextPage) {
      return const Center(child: CircularProgressIndicator());
    }

    if (feedProvider.globalTasks.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => feedProvider.initialRefreshFeed(),
        child: ListView(
          children: const [
            SizedBox(height: 100),
            EmptyState(
              displayIcon: Icons.search_off,
              textTitle: "No Operational Tasks Listed Yet",
              textSubtitle:
                  "Pull down to refresh tracking systems context structures manually.",
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => feedProvider.initialRefreshFeed(),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.only(bottom: 16, top: 8),
        itemCount:
            feedProvider.globalTasks.length + (feedProvider.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == feedProvider.globalTasks.length) {
            return const Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            );
          }

          final task = feedProvider.globalTasks[index];
          return TaskCard(
            task: task,
            onTapCallback: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => VolunteerTaskDetailScreen(task: task),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
