import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../components/geo_fence_dialog.dart' show GeoFenceDialog;
import '../providers/geo_fence_provider.dart' show GeoFenceProvider;
import '../models/geo_fence.dart' show GeoFence;

class GeoFenceScreen extends StatelessWidget {
  const GeoFenceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Geo-Fences'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddFenceDialog(context),
          ),
        ],
      ),
      body: Consumer<GeoFenceProvider>(
        builder: (context, provider, _) {
          if (provider.fences.isEmpty) {
            return const Center(child: Text('No geo-fences configured'));
          }

          return ListView.builder(
            itemCount: provider.fences.length,
            itemBuilder: (context, index) {
              final fence = provider.fences[index];
              return ListTile(
                title: Text(fence.name),
                subtitle: Text('${fence.category} - ${fence.radius}m radius'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => provider.removeFence(fence.id),
                ),
                onTap: () => _showEditFenceDialog(context, fence),
              );
            },
          );
        },
      ),
    );
  }

  void _showAddFenceDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const GeoFenceDialog(),
    );
  }

  void _showEditFenceDialog(BuildContext context, GeoFence fence) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => GeoFenceDialog(fence: fence),
    );
  }
}
