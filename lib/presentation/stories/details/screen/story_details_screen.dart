import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:story_stack/di.dart';
import 'package:story_stack/domain/entity/comment.dart';
import 'package:story_stack/domain/entity/story.dart';
import 'package:story_stack/presentation/core/style/colors.dart';
import 'package:story_stack/presentation/core/style/text_styles.dart';
import 'package:story_stack/presentation/stories/details/controller/state/comment_list_state.dart';
import 'package:story_stack/presentation/stories/details/widget/comment_list.dart';
import 'package:story_stack/presentation/stories/details/widget/primary_action_button.dart';
import 'package:story_stack/utils.dart';
import 'package:url_launcher/url_launcher.dart';

class StoryDetailsScreen extends ConsumerWidget {
  final Story story;

  const StoryDetailsScreen({super.key, required this.story});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(commentListControllerProvider);
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text(story.title, style: AppTextStyles.cardTitleTextStyle),
              const SizedBox(height: 15),
              Row(
                children: [
                  Text('Author: ', style: AppTextStyles.detailsTextStyle),
                  Text(story.by, style: AppTextStyles.detailsAuthorTextStyle),
                  Spacer(),

                  HugeIcon(
                    icon: HugeIcons.strokeRoundedCalendar02,
                    color: AppColors.accentColor,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    story.time.toDateTimeFormat(),
                    style: AppTextStyles.detailsTextStyle,
                  ),

                  const SizedBox(width: 20),

                  HugeIcon(
                    icon: HugeIcons.strokeRoundedThumbsUp,
                    color: AppColors.accentColor,
                  ),
                  const SizedBox(width: 5),
                  Text(story.score.toString(), style: AppTextStyles.detailsTextStyle),
                ],
              ),
              const SizedBox(height: 10),
              Divider(),
              CommentListPlaceholder(state: state),
              if (story.url != null)
                PrimaryActionButton(
                  label: 'Open full story',
                  onPressed: () => _openInBrowser(story.url!),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _openInBrowser(String url) async {
    url = url.replaceAll('twitter', 'x');
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      print("There was an error while opening: $url");
    }
  }
}

class CommentListPlaceholder extends StatelessWidget {
  final CommentListState state;

  const CommentListPlaceholder({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: switch (state) {
        LoadingState() => Center(child: CircularProgressIndicator()),
        LoadingMoreState(commentList: final comments) => CommentList(comments: comments, status: .loading),
        EmptyState() => Center(child: Text('Empty...')),
        LoadedState(commentList: final comments) => CommentList(comments: comments, status: .success),
        ErrorLoadingMoreState(commentList: final comments) => CommentList(comments: comments, status: .error),
        ErrorState() => Center(child: Text('Error')),
      },
    );
  }
}

class CommentThread extends StatelessWidget {
  final Comment comment;

  const CommentThread({super.key, required this.comment});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: .start,
          children: [
            Text(comment.author, style: AppTextStyles.commentAuthorTextStyle),
            Text(" | ", style: AppTextStyles.commentTimeTextStyle),
            Text(comment.time.toTimePassed(), style: AppTextStyles.commentTimeTextStyle),
          ],
        ),
        Html(
          data: comment.text,
          style: {
            "body": Style(
              color: AppColors.textColor,
              fontFamily: "ChakraPetch",
              fontSize: FontSize(16),
            ),
          },
        ),
        if (comment.replies != null && comment.replies!.isNotEmpty)
          Padding(
            padding: const .only(left: 10),
            child: ListView.separated(
              itemCount: comment.replies!.length,
              separatorBuilder: (context, index) => const SizedBox(height: 5),
              itemBuilder: (context, index) => Container(
                padding: const .only(left: 7),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: AppColors.threadIndicatorColor,
                      width: 1,
                    ),
                  ),
                ),
                child: CommentThread(comment: comment.replies![index]),
              ),
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
            ),
          ),
      ],
    );
  }
}

class ThreadIndicator extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = Colors.orange
      ..strokeWidth = 8.0
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(50, size.height * 0.7),
      Offset(size.width - 50, size.height * 0.7),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
