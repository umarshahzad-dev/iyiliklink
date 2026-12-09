import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/task_feed_provider.dart';
import '../../widgets/task_card.dart';
import '../../widgets/empty_state.dart';
import 'volunteer_task_detail_screen.dart';

class TaskDiscoverScreen extends ConsumerStatefulWidget {
  const TaskDiscoverScreen({super.key});

  @override
  ConsumerState<TaskDiscoverScreen> createState() => _TaskDiscoverScreenState();
}

class _TaskDiscoverScreenState extends ConsumerState<TaskDiscoverScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScrollingViewportMutated);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(taskFeedProvider.notifier).refreshFeed();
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
      ref.read(taskFeedProvider.notifier).fetchNextBatch();
    }
  }

  @override
  Widget build(BuildContext context) {
    final feedState = ref.watch(taskFeedProvider);

    if (feedState.tasks.isEmpty && feedState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (feedState.tasks.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => ref.read(taskFeedProvider.notifier).refreshFeed(),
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
      onRefresh: () => ref.read(taskFeedProvider.notifier).refreshFeed(),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.only(bottom: 16, top: 8),
        itemCount: feedState.tasks.length + (feedState.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == feedState.tasks.length) {
            return const Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            );
          }

          final task = feedState.tasks[index];
          return TaskCard(
            task: task,
            onTapCallback: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => VolunteerTaskDetailScreen(task: task),
              ),
            ),
          );
        },
      ),
    );
  }
}
