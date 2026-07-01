import '../../models/parsed_task_draft.dart';

/// Arguments handed from the voice screen to the review screen.
class ReviewArgs {
  const ReviewArgs(this.transcript, this.drafts);
  final String transcript;
  final List<ParsedTaskDraft> drafts;
}
