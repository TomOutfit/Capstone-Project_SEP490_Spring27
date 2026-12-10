import 'package:flutter/material.dart';

void main() {
  runApp(const KocSyncApp());
}

class KocSyncApp extends StatelessWidget {
  const KocSyncApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KOC-Sync (Draft)',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4F46E5)),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  static const _tabs = [
    _PlaceholderTab(
      title: 'Briefs',
      subtitle: 'Nhận lời mời chiến dịch, xem deadline & ký Accept Brief.',
    ),
    _PlaceholderTab(
      title: 'Upload Draft',
      subtitle: 'Upload video v1/v2 qua Presigned URL & xem AI pre-check.',
    ),
    _PlaceholderTab(
      title: 'Revisions & Sign',
      subtitle: 'Xem comment theo mốc giây, đánh dấu đã sửa & ký Ad Usage Rights.',
    ),
    _PlaceholderTab(
      title: 'Payouts & KOC-Bot',
      subtitle: 'Theo dõi milestone VietQR, đối soát Affiliate & chat AI KOC-Bot.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('KOC-Sync · Draft')),
      body: _tabs[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.assignment_outlined), label: 'Briefs'),
          NavigationDestination(icon: Icon(Icons.cloud_upload_outlined), label: 'Upload'),
          NavigationDestination(icon: Icon(Icons.video_library_outlined), label: 'Revisions'),
          NavigationDestination(icon: Icon(Icons.qr_code_2_outlined), label: 'Payouts'),
        ],
      ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  final String title;
  final String subtitle;

  const _PlaceholderTab({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(subtitle, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
