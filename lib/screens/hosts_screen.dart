import 'package:flutter/material.dart';

import '../models/ssh_host.dart';
import '../services/host_store.dart';
import 'host_edit_screen.dart';
import 'terminal_screen.dart';

/// Home screen: lists saved SSH hosts and lets you connect, add, edit, delete.
class HostsScreen extends StatefulWidget {
  const HostsScreen({super.key});

  @override
  State<HostsScreen> createState() => _HostsScreenState();
}

class _HostsScreenState extends State<HostsScreen> {
  final HostStore _store = HostStore();
  List<SshHost> _hosts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final hosts = await _store.load();
    if (!mounted) return;
    setState(() {
      _hosts = hosts;
      _loading = false;
    });
  }

  Future<void> _addOrEdit([SshHost? host]) async {
    final result = await Navigator.of(context).push<SshHost>(
      MaterialPageRoute(builder: (_) => HostEditScreen(host: host)),
    );
    if (result != null) {
      await _store.save(result);
      await _refresh();
    }
  }

  Future<void> _delete(SshHost host) async {
    await _store.delete(host.id);
    await _refresh();
  }

  void _connect(SshHost host) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => TerminalScreen(host: host)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('terqus'),
        centerTitle: false,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addOrEdit(),
        icon: const Icon(Icons.add),
        label: const Text('New host'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _hosts.isEmpty
              ? _EmptyState(onAdd: () => _addOrEdit())
              : RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.separated(
                    padding: const EdgeInsets.only(bottom: 96),
                    itemCount: _hosts.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1, indent: 72),
                    itemBuilder: (context, index) {
                      final host = _hosts[index];
                      return _HostTile(
                        host: host,
                        onTap: () => _connect(host),
                        onEdit: () => _addOrEdit(host),
                        onDelete: () => _delete(host),
                      );
                    },
                  ),
                ),
    );
  }
}

class _HostTile extends StatelessWidget {
  const _HostTile({
    required this.host,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final SshHost host;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isKey = host.authMethod == SshAuthMethod.privateKey;
    return Dismissible(
      key: ValueKey(host.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red.shade900,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: const Icon(Icons.delete_outline),
      ),
      confirmDismiss: (_) async {
        return showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text('Delete "${host.displayLabel}"?'),
            content: const Text('This removes the saved host and its secrets.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) => onDelete(),
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(isKey ? Icons.vpn_key_outlined : Icons.password_outlined),
        ),
        title: Text(host.displayLabel),
        subtitle: Text(host.subtitle),
        trailing: IconButton(
          icon: const Icon(Icons.edit_outlined),
          onPressed: onEdit,
        ),
        onTap: onTap,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.terminal, size: 64),
            const SizedBox(height: 16),
            Text(
              'No hosts yet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Add an SSH host to connect and run Claude Code.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add host'),
            ),
          ],
        ),
      ),
    );
  }
}
