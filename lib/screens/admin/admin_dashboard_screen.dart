import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import 'approve_tips_tab.dart';
import 'publish_news_tab.dart';
import 'broadcast_alerts_tab.dart';
import 'manage_businesses_tab.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Log out',
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.rate_review), text: 'Approve Tips'),
            Tab(icon: Icon(Icons.article), text: 'Publish News'),
            Tab(icon: Icon(Icons.campaign), text: 'Broadcast Alerts'),
            Tab(icon: Icon(Icons.store), text: 'Manage Businesses'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          ApproveTipsTab(),
          PublishNewsTab(),
          BroadcastAlertsTab(),
          ManageBusinessesTab(),
        ],
      ),
    );
  }
}
