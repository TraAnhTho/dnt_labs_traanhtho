import 'package:flutter/material.dart';

const _plum = Color(0xFF37223A);

void main() => runApp(const MiCardApp());

class MiCardApp extends StatelessWidget {
  const MiCardApp({super.key});

  @override
  Widget build(BuildContext context) {
    const paper = Color(0xFFF9F2E8);

    return MaterialApp(
      title: 'MiCard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _plum),
        scaffoldBackgroundColor: paper,
      ),
      home: Scaffold(
        appBar: AppBar(
          backgroundColor: paper,
          foregroundColor: _plum,
          title: const Text('MiCard'),
        ),
        body: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: const _ProfileCard(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard();

  @override
  Widget build(BuildContext context) {
    const peach = Color(0xFFFFCB9A);
    const ink = Color(0xFF29172B);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ColoredBox(
            color: _plum,
            child: Padding(
              padding: EdgeInsets.all(26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: CircleAvatar(
                      radius: 34,
                      backgroundColor: peach,
                      foregroundColor: ink,
                      child: Text(
                        'AT',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 24),
                  Text(
                    'Trà Anh Thơ',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Sinh viên',
                    style: TextStyle(color: peach, fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.symmetric(horizontal: 24),
                  leading: Icon(Icons.school_outlined, color: _plum),
                  title: Text('Học phần'),
                  subtitle: Text('Phát triển ứng dụng di động đa nền tảng'),
                ),
                Divider(height: 1, indent: 24, endIndent: 24),
                ListTile(
                  contentPadding: EdgeInsets.symmetric(horizontal: 24),
                  leading: Icon(Icons.code_rounded, color: _plum),
                  title: Text('GitHub'),
                  subtitle: Text('github.com/TraAnhTho'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
