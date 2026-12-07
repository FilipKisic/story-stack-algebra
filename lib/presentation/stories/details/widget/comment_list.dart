import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:story_stack/di.dart';
import 'package:story_stack/domain/entity/comment.dart';
import 'package:story_stack/presentation/stories/details/screen/story_details_screen.dart';

enum CommentListStatus { loading, success, error }

class CommentList extends ConsumerStatefulWidget {
  final List<Comment> comments;
  final CommentListStatus status;

  const CommentList({
    super.key,
    required this.comments,
    required this.status,
  });

  @override
  ConsumerState<CommentList> createState() => _CommentListState();
}

class _CommentListState extends ConsumerState<CommentList> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  void _onScroll() {
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300) {
      ref.read(commentListControllerProvider.notifier).getNextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final showFooter = widget.status != CommentListStatus.success;
    return ListView.separated(
      controller: _scrollController,
      itemCount: showFooter ? widget.comments.length + 1 : widget.comments.length,
      itemBuilder: (context, index) {
        if (index == widget.comments.length && widget.status == CommentListStatus.loading) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 15),
            child: const Center(child: CircularProgressIndicator()),
          );
        }
        if (index == widget.comments.length && widget.status == CommentListStatus.error) {
          return const Center(child: Text("There was an error loading more..."));
        }
        return CommentThread(comment: widget.comments[index]);
      },
      separatorBuilder: (_, _) => const SizedBox(height: 10),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
