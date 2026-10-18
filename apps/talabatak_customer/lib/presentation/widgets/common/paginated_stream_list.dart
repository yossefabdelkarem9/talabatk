import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Generic infinite-scroll list over a paginated Firestore stream.
/// Grows [limit] by [step] as the user approaches the bottom of the list.
class PaginatedStreamList extends StatefulWidget {
  const PaginatedStreamList({
    super.key,
    required this.buildStream,
    required this.itemBuilder,
    this.step = 20,
    this.initialLimit = 20,
  });

  /// Called with the current limit; should return a widestream for that size.
  final Query Function(int limit) buildStream;
  final Widget Function(QueryDocumentSnapshot doc) itemBuilder;
  final int step;
  final int initialLimit;

  @override
  State<PaginatedStreamList> createState() => _PaginatedStreamListState();
}

class _PaginatedStreamListState extends State<PaginatedStreamList> {
  late int _limit = widget.initialLimit;
  final ScrollController _scrollController = ScrollController();
  bool _loadingMore = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _growLimit();
    }
  }

  void _growLimit() {
    if (_loadingMore) return;
    _loadingMore = true;
    setState(() => _limit += widget.step);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: widget.buildStream(_limit).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('خطأ: ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data!.docs;
        // New data arrived from the stream — allow further growth on scroll.
        if (_loadingMore && docs.length <= _limit) {
          _loadingMore = false;
        }
        if (docs.isEmpty) {
          return const Center(child: Text('لا توجد بيانات'));
        }
        return ListView.builder(
          controller: _scrollController,
          itemCount: docs.length + 1,
          itemBuilder: (context, index) {
            if (index == docs.length) {
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: docs.length >= _limit
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('— نهاية القائمة —'),
                ),
              );
            }
            return widget.itemBuilder(docs[index]);
          },
        );
      },
    );
  }
}
