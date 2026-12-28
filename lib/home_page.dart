import 'package:flutter/material.dart';

import 'db_helper.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  List<Map<String, dynamic>> _items = [];

  @override
  void initState() {
    super.initState();
    _refreshItems();
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _refreshItems() async {
    final data = await DBHelper.getItems();
    if (!mounted) return;
    setState(() => _items = data);
  }

  Future<void> _addItem() async {
    await DBHelper.createItem(
      titleController.text.trim(),
      descriptionController.text.trim(),
    );
    await _refreshItems();
  }

  Future<void> _updateItem(int id) async {
    await DBHelper.updateItem(
      id,
      titleController.text.trim(),
      descriptionController.text.trim(),
    );
    await _refreshItems();
  }

  Future<void> _deleteItem(int id) async {
    await DBHelper.deleteItem(id);
    await _refreshItems();
  }

  // Confirmation Dialog sebelum menghapus
  Future<void> _confirmDelete(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Data'),
        content: const Text('Apakah kamu yakin ingin menghapus data ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _deleteItem(id);
    }
  }

  // ModalBottomSheet untuk Add (id == null) dan Edit (id != null)
  void _showForm(int? id) {
    if (id != null) {
      // Isi form dengan data lama
      final existing = _items.firstWhere((item) => item['id'] == id);
      titleController.text = existing['title'] ?? '';
      descriptionController.text = existing['description'] ?? '';
    } else {
      titleController.clear();
      descriptionController.clear();
    }

    String? titleError;
    String? saveError;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                id == null ? 'Add Data' : 'Edit Data',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: 'Title',
                  errorText: titleError,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
              if (saveError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    saveError!,
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF3F5B96),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () async {
                  if (titleController.text.trim().isEmpty) {
                    setSheetState(() => titleError = 'Title wajib diisi');
                    return;
                  }

                  try {
                    if (id == null) {
                      await _addItem();
                    } else {
                      await _updateItem(id);
                    }
                  } catch (e) {
                    debugPrint('Gagal menyimpan: $e');
                    setSheetState(() => saveError = 'Gagal menyimpan: $e');
                    return;
                  }

                  titleController.clear();
                  descriptionController.clear();

                  if (!sheetContext.mounted) return;
                  Navigator.of(sheetContext).pop();
                },
                child: Text(id == null ? 'Simpan' : 'Update'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jurnal 11 - SQFlite'),
        centerTitle: true,
        backgroundColor: const Color(0xFFF4F5FA),
      ),
      body: _items.isEmpty
          ? const Center(child: Text('Belum ada data'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                return Card(
                  color: Colors.white,
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['title'] ?? '',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item['description'] ?? '',
                                style: const TextStyle(color: Colors.black54),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item['createdAt'].toString(),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.black38,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _showForm(item['id']),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _confirmDelete(item['id']),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(null),
        child: const Icon(Icons.add),
      ),
    );
  }
}
