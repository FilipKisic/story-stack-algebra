import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:story_stack/di.dart';
import 'package:story_stack/domain/entity/comment.dart';
import 'package:story_stack/presentation/stories/details/screen/story_details_screen.dart';

class CommentList extends ConsumerStatefulWidget {
  final List<Comment> comments;

  const CommentList({super.key, required this.comments});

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
      // trigger load next page of comments
      ref.read(commentListControllerProvider.notifier).getNextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: widget.comments.length,
      itemBuilder: (context, index) => CommentThread(comment: widget.comments[index]),
      separatorBuilder: (_, _) => const SizedBox(height: 10),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
