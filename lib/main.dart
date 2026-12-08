// Keep this import compatible with older Flutter SDKs.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

void main() => runApp(const CampusApp());

enum ItemStatus {
  lost('Lost'),
  found('Found');

  const ItemStatus(this.label);
  final String label;
}

class CampusItem {
  const CampusItem(this.name, this.place, this.notes, this.status);
  final String name;
  final String place;
  final String notes;
  final ItemStatus status;
}

const examples = [
  CampusItem(
    'Graphing calculator',
    'Science Lab 2',
    'Black calculator in a fabric sleeve. Check the lab desk.',
    ItemStatus.found,
  ),
  CampusItem(
    'Blue sketchbook',
    'Design Studio',
    'A5 sketchbook with a blue elastic band.',
    ItemStatus.lost,
  ),
  CampusItem(
    'Water bottle',
    'Sports Hall',
    'Green bottle found near the entrance benches.',
    ItemStatus.found,
  ),
  CampusItem(
    'USB-C charger',
    'Library, first floor',
    'White charger with a short braided cable.',
    ItemStatus.lost,
  ),
  CampusItem(
    'Earbud case',
    'Cafeteria',
    'Grey charging case by the window tables.',
    ItemStatus.found,
  ),
];

class CampusApp extends StatelessWidget {
  const CampusApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Campus Lost & Found',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0A745B)),
          scaffoldBackgroundColor: const Color(0xFFF4F7F5),
        ),
        home: const CampusBoard(),
      );
}

class CampusBoard extends StatefulWidget {
  const CampusBoard({super.key});

  @override
  State<CampusBoard> createState() => _CampusBoardState();
}

class _CampusBoardState extends State<CampusBoard> {
  final _items = [...examples];
  final _search = TextEditingController();
  String _query = '';
  ItemStatus? _filter;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<CampusItem> get _visible {
    final q = _query.trim().toLowerCase();
    return _items.where((item) {
      final text = '${item.name} ${item.place} ${item.notes}'.toLowerCase();
      return (_filter == null || item.status == _filter) && text.contains(q);
    }).toList();
  }

  Future<void> _report() async {
    final item = await Navigator.of(
      context,
    ).push<CampusItem>(MaterialPageRoute(builder: (_) => const ReportPage()));
    if (!mounted || item == null) return;
    setState(() {
      _items.insert(0, item);
      _filter = null;
      _query = '';
      _search.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Report added to this session')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Lost & Found'),
        backgroundColor: const Color(0xFFF4F7F5),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _report,
        icon: const Icon(Icons.add),
        label: const Text('Report item'),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Campus noticeboard',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Search recent reports by item or location.',
                        ),
                        const SizedBox(height: 18),
                        TextField(
                          key: const ValueKey('search'),
                          controller: _search,
                          decoration: const InputDecoration(
                            labelText: 'Search items',
                            prefixIcon: Icon(Icons.search),
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (value) => setState(() => _query = value),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          children: [
                            ChoiceChip(
                              label: const Text('All'),
                              selected: _filter == null,
                              onSelected: (_) => setState(() => _filter = null),
                            ),
                            for (final status in ItemStatus.values)
                              ChoiceChip(
                                label: Text(status.label),
                                selected: _filter == status,
                                onSelected: (selected) => setState(
                                  () => _filter = selected ? status : null,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text('${visible.length} reports'),
                      ],
                    ),
                  ),
                ),
                if (visible.isEmpty)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: Text('No matching reports.')),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final item = visible[index];
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Icon(
                                item.status == ItemStatus.lost
                                    ? Icons.search
                                    : Icons.inventory_2_outlined,
                              ),
                            ),
                            title: Text(item.name),
                            subtitle: Text(item.place),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(item.status.label),
                                const Icon(Icons.chevron_right),
                              ],
                            ),
                            onTap: () => Navigator.of(context).push<void>(
                              MaterialPageRoute(
                                builder: (_) => ItemPage(item: item),
                              ),
                            ),
                          ),
                        );
                      }, childCount: visible.length),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ItemPage extends StatelessWidget {
  const ItemPage({super.key, required this.item});
  final CampusItem item;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Report details')),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              item.status.label.toUpperCase(),
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Text(item.name, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.place_outlined),
              title: Text(item.place),
            ),
            const SizedBox(height: 8),
            Text(item.notes),
          ],
        ),
      );
}

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _place = TextEditingController();
  final _notes = TextEditingController();
  ItemStatus _status = ItemStatus.lost;

  @override
  void dispose() {
    _name.dispose();
    _place.dispose();
    _notes.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      (value ?? '').trim().isEmpty ? 'This field is required' : null;

  void _save() {
    if (!_form.currentState!.validate()) return;
    Navigator.of(context).pop(
      CampusItem(
        _name.text.trim(),
        _place.text.trim(),
        _notes.text.trim(),
        _status,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('New report')),
        body: SafeArea(
          child: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                SegmentedButton<ItemStatus>(
                  segments: [
                    for (final status in ItemStatus.values)
                      ButtonSegment(value: status, label: Text(status.label)),
                  ],
                  selected: {_status},
                  onSelectionChanged: (value) =>
                      setState(() => _status = value.single),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Item name'),
                  textInputAction: TextInputAction.next,
                  validator: _required,
                ),
                TextFormField(
                  controller: _place,
                  decoration:
                      const InputDecoration(labelText: 'Campus location'),
                  textInputAction: TextInputAction.next,
                  validator: _required,
                ),
                TextFormField(
                  controller: _notes,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                  validator: _required,
                ),
                const SizedBox(height: 24),
                FilledButton(
                    onPressed: _save, child: const Text('Save report')),
              ],
            ),
          ),
        ),
      );
}
