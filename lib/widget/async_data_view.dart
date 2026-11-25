import 'package:flutter/material.dart';

class AsyncDataView<T> extends StatefulWidget {
  final Future<List<T>> Function() onFetch;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final String title;

  /// Opsional: kalau diisi, muncul kolom search yang memfilter berdasarkan teks ini.
  final String Function(T item)? searchText;

  const AsyncDataView({
    super.key,
    required this.onFetch,
    required this.itemBuilder,
    required this.title,
    this.searchText,
  });

  @override
  State<AsyncDataView<T>> createState() => _AsyncDataViewState<T>();
}

class _AsyncDataViewState<T> extends State<AsyncDataView<T>> {
  late Future<List<T>> _future;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = widget.onFetch();
  }

  Future<void> _handleRefresh() async {
    final f = widget.onFetch();
    setState(() {
      _future = f;
    });
    try {
      await f;
    } catch (_) {
      // error ditampilkan oleh FutureBuilder
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<T>>(
      future: _future,
      builder: (context, snapshot) {
        // 1. Loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text('Memuat ${widget.title}...'),
              ],
            ),
          );
        }

        // 2. Error
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 52, color: Colors.redAccent),
                  const SizedBox(height: 12),
                  Text(
                    'Gagal memuat ${widget.title}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${snapshot.error}',
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _handleRefresh,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        // 3. Empty
        final all = snapshot.data ?? [];
        if (all.isEmpty) {
          return Center(child: Text('Tidak ada data ${widget.title}.'));
        }

        // 4. Success
        final q = _query.trim().toLowerCase();
        final getText = widget.searchText;
        final items = (q.isEmpty || getText == null)
            ? all
            : all.where((e) => getText(e).toLowerCase().contains(q)).toList();

        return Column(
          children: [
            _buildHeader(all.length, items.length),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _handleRefresh,
                child: items.isEmpty ? _buildNoResult() : _buildGrid(items),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeader(int total, int shown) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  shown == total
                      ? 'Total: $total ${widget.title}'
                      : '$shown dari $total ${widget.title}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Refresh',
                onPressed: _handleRefresh,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          if (widget.searchText != null)
            Padding(
              padding: const EdgeInsets.only(right: 8, top: 4),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Cari ${widget.title.toLowerCase()}...',
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNoResult() {
    // ListView supaya pull-to-refresh tetap jalan
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: const [
        SizedBox(height: 80),
        Center(child: Text('Tidak ada hasil.')),
      ],
    );
  }

  Widget _buildGrid(List<T> items) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // HP: 1 kolom, layar lebar: 2 kolom
        final cols = constraints.maxWidth >= 720 ? 2 : 1;
        final rowCount = (items.length / cols).ceil();
        return ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
          itemCount: rowCount,
          itemBuilder: (context, row) {
            if (cols == 1) {
              return widget.itemBuilder(context, items[row], row);
            }
            final cells = <Widget>[];
            for (var c = 0; c < cols; c++) {
              final i = row * cols + c;
              cells.add(Expanded(
                child: i < items.length
                    ? widget.itemBuilder(context, items[i], i)
                    : const SizedBox.shrink(),
              ));
            }
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: cells,
              ),
            );
          },
        );
      },
    );
  }
}
