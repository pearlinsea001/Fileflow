import 'dart:io';
import 'package:flutter/material.dart';
import '../models/file_entry.dart';
import '../services/preferences_service.dart';
import '../services/storage_service.dart';
import '../widgets/file_tile.dart';
import '../utils/formatters.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final storage = StorageService.instance;
  final prefs = PreferencesService.instance;
  String? currentPath;
  List<FileEntry> entries = [];
  bool loading = true;
  bool hasAccess = false;
  String? error;
  String searchQuery = '';
  final searchController = TextEditingController();
  final selected = <String>{};

  @override
  void initState() {
    super.initState();
    currentPath = storage.rootDirectory.path;
    _initialize();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    final granted = await storage.requestAccess();
    if (!mounted) return;
    setState(() => hasAccess = granted);
    if (granted) await _loadDirectory(currentPath!);
  }

  Future<void> _loadDirectory(String path) async {
    setState(() {
      loading = true;
      error = null;
      selected.clear();
    });
    try {
      final result = await storage.listDirectory(path, showHidden: prefs.showHidden);
      result.sort((a, b) {
        if (prefs.foldersFirst && a.isDirectory != b.isDirectory) {
          return a.isDirectory ? -1 : 1;
        }
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
      if (!mounted) return;
      setState(() {
        currentPath = path;
        entries = result;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  Future<void> _requestAccessAgain() async {
    final granted = await storage.requestAccess();
    if (!mounted) return;
    setState(() => hasAccess = granted);
    if (granted) await _loadDirectory(storage.rootDirectory.path);
  }

  Future<void> _create(bool folder) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(folder ? 'New folder' : 'New text file'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: folder ? 'Folder name' : 'File name',
            hintText: folder ? 'My folder' : 'notes.txt',
          ),
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Create')),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.trim().isEmpty) return;
    try {
      if (folder) {
        await storage.createFolder(currentPath!, name);
      } else {
        await storage.createTextFile(currentPath!, name);
      }
      await _loadDirectory(currentPath!);
    } catch (e) {
      _showMessage('Could not create item: $e');
    }
  }

  Future<void> _rename(FileEntry entry) async {
    final controller = TextEditingController(text: entry.name);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename'),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Save')),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.trim().isEmpty || name == entry.name) return;
    try {
      await storage.rename(entry.path, name);
      await _loadDirectory(currentPath!);
    } catch (e) {
      _showMessage('Rename failed: $e');
    }
  }

  Future<void> _delete(FileEntry entry) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete permanently?'),
        content: Text('Delete "${entry.name}" and its contents? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await storage.delete(entry.path);
      await _loadDirectory(currentPath!);
    } catch (e) {
      _showMessage('Delete failed: $e');
    }
  }

  Future<void> _showProperties(FileEntry entry) async {
    final size = entry.isDirectory
        ? await storage.calculateDirectorySize(entry.path)
        : entry.size;
    if (!mounted) return;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(entry.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            _property('Type', entry.isDirectory ? 'Folder' : 'File'),
            _property('Size', formatBytes(size)),
            _property('Location', entry.path),
            _property('Modified', entry.modified.toLocal().toString()),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _property(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 90, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
      Expanded(child: SelectableText(value)),
    ]),
  );

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<bool> _onBack() async {
    if (selected.isNotEmpty) {
      setState(selected.clear);
      return false;
    }
    final path = currentPath;
    if (path == null || path == storage.rootDirectory.path) return true;
    final parent = Directory(path).parent.path;
    await _loadDirectory(parent);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final visibleEntries = entries.where((e) =>
      e.name.toLowerCase().contains(searchQuery.toLowerCase())).toList();

    return AnimatedBuilder(
      animation: prefs,
      builder: (context, _) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (!didPop) {
            final shouldPop = await _onBack();
            if (shouldPop && mounted) Navigator.of(context).maybePop();
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(selected.isEmpty ? 'FileFlow' : '${selected.length} selected'),
            actions: [
              IconButton(
                tooltip: 'Settings',
                onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen())),
                icon: const Icon(Icons.settings_outlined),
              ),
              if (selected.isNotEmpty)
                IconButton(
                  tooltip: 'Clear selection',
                  onPressed: () => setState(selected.clear),
                  icon: const Icon(Icons.close),
                ),
            ],
          ),
          floatingActionButton: hasAccess
              ? FloatingActionButton(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    showDragHandle: true,
                    builder: (context) => SafeArea(
                      child: Wrap(children: [
                        ListTile(leading: const Icon(Icons.create_new_folder_outlined),
                          title: const Text('New folder'), onTap: () {
                            Navigator.pop(context); _create(true);
                          }),
                        ListTile(leading: const Icon(Icons.note_add_outlined),
                          title: const Text('New text file'), onTap: () {
                            Navigator.pop(context); _create(false);
                          }),
                      ]),
                    ),
                  ),
                  child: const Icon(Icons.add),
                )
              : null,
          body: !hasAccess
              ? _permissionView()
              : Column(children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: TextField(
                      controller: searchController,
                      onChanged: (value) => setState(() => searchQuery = value),
                      decoration: InputDecoration(
                        hintText: 'Search this folder',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: searchQuery.isEmpty ? null : IconButton(
                          onPressed: () {
                            searchController.clear();
                            setState(() => searchQuery = '');
                          },
                          icon: const Icon(Icons.clear),
                        ),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                        isDense: true,
                      ),
                    ),
                  ),
                  _breadcrumb(),
                  Expanded(
                    child: loading
                      ? const Center(child: CircularProgressIndicator())
                      : error != null
                        ? Center(child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(error!, textAlign: TextAlign.center)))
                        : visibleEntries.isEmpty
                          ? Center(child: Text(searchQuery.isEmpty ? 'This folder is empty' : 'No matching files'))
                          : prefs.gridView
                            ? GridView.builder(
                                padding: const EdgeInsets.all(12),
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3, childAspectRatio: .9,
                                ),
                                itemCount: visibleEntries.length,
                                itemBuilder: (context, index) => _gridItem(visibleEntries[index]),
                              )
                            : ListView.builder(
                                itemCount: visibleEntries.length,
                                itemBuilder: (context, index) => _listItem(visibleEntries[index]),
                              ),
                  ),
                ]),
        ),
      ),
    );
  }

  Widget _permissionView() => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.folder_off_outlined, size: 64),
        const SizedBox(height: 16),
        Text('Storage access required', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        const Text(
          'FileFlow needs Android "All files access" to browse and manage shared internal storage. '
          'You will be taken to Android settings to grant this permission.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 18),
        FilledButton(onPressed: _requestAccessAgain, child: const Text('Grant access')),
      ]),
    ),
  );

  Widget _breadcrumb() {
    final path = currentPath ?? '';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(path, maxLines: 1, overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodySmall),
    );
  }

  Widget _listItem(FileEntry entry) => GestureDetector(
    onLongPress: () => _showItemMenu(entry),
    child: FileTile(
      entry: entry,
      onTap: () async {
        if (entry.isDirectory) {
          await _loadDirectory(entry.path);
        } else {
          await _showProperties(entry);
        }
      },
      onLongPress: () => _showItemMenu(entry),
    ),
  );

  Widget _gridItem(FileEntry entry) => InkWell(
    onTap: () async {
      if (entry.isDirectory) {
        await _loadDirectory(entry.path);
      } else {
        await _showProperties(entry);
      }
    },
    onLongPress: () => _showItemMenu(entry),
    borderRadius: BorderRadius.circular(14),
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(entry.isDirectory ? Icons.folder_rounded : Icons.insert_drive_file_outlined,
          size: 48, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 8),
        Text(entry.name, maxLines: 2, textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis),
      ]),
    ),
  );

  void _showItemMenu(FileEntry entry) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(child: Wrap(children: [
        ListTile(leading: const Icon(Icons.info_outline), title: const Text('Properties'),
          onTap: () { Navigator.pop(context); _showProperties(entry); }),
        ListTile(leading: const Icon(Icons.drive_file_rename_outline), title: const Text('Rename'),
          onTap: () { Navigator.pop(context); _rename(entry); }),
        ListTile(leading: const Icon(Icons.delete_outline), title: const Text('Delete'),
          onTap: () { Navigator.pop(context); _delete(entry); }),
      ])),
    );
  }
}
