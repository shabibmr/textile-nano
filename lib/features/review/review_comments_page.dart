import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'review_comment.dart';
import 'review_repository.dart';

class ReviewCommentsPage extends StatefulWidget {
  const ReviewCommentsPage({super.key, required this.repository});

  final ReviewRepository repository;

  @override
  State<ReviewCommentsPage> createState() => _ReviewCommentsPageState();
}

class _ReviewCommentsPageState extends State<ReviewCommentsPage> {
  late Future<List<ReviewComment>> _comments = widget.repository.list();

  void _reload() => setState(() {
    _comments = widget.repository.list();
  });

  Future<void> _setDone(ReviewComment comment, bool done) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.repository.setDone(comment.id, done);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Not updated: $e')));
    }
    if (mounted) _reload();
  }

  Future<void> _copy(List<ReviewComment> comments) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(
      ClipboardData(text: comments.map((c) => c.toMarkdown()).join('\n')),
    );
    messenger.showSnackBar(
      SnackBar(content: Text('Copied ${comments.length} comments')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ReviewComment>>(
      future: _comments,
      builder: (context, snapshot) {
        final loading = snapshot.connectionState != ConnectionState.done;
        final comments = snapshot.data ?? const <ReviewComment>[];
        return Scaffold(
          appBar: AppBar(
            title: const Text('Review comments'),
            actions: [
              IconButton(
                tooltip: 'Reload',
                onPressed: _reload,
                icon: const Icon(Icons.refresh),
              ),
              IconButton(
                tooltip: 'Copy as Markdown',
                onPressed: comments.isEmpty ? null : () => _copy(comments),
                icon: const Icon(Icons.copy),
              ),
            ],
          ),
          body: loading
              ? const Center(child: CircularProgressIndicator())
              : snapshot.hasError
              ? Center(child: Text('Could not load: ${snapshot.error}'))
              : comments.isEmpty
              ? const Center(child: Text('No comments yet'))
              : ListView.builder(
                  itemCount: comments.length,
                  itemBuilder: (context, i) => _tile(comments[i]),
                ),
        );
      },
    );
  }

  Widget _tile(ReviewComment c) {
    return ExpansionTile(
      key: ValueKey(c.id),
      leading: Checkbox(value: c.done, onChanged: (done) => _setDone(c, done!)),
      title: Text(c.text),
      subtitle: Text('${c.reviewer} · ${c.widgetPath}'),
      childrenPadding: const EdgeInsets.all(16),
      children: [
        if (c.visibleText.isNotEmpty) Text('Shows: ${c.visibleText}'),
        Text('${c.platform} ${c.screenSize} · ${c.createdAt}'),
        if (c.screenshot != null) Image.memory(c.screenshot!),
      ],
    );
  }
}
