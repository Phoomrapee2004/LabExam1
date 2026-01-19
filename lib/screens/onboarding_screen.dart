import 'package:flutter/material.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pc = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  void _goToLogin() {
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildPage(
        title: 'จัดการกิจวัตรของคุณ',
        subtitle: 'เพิ่ม จัดลำดับ และติดตามกิจวัตรในแต่ละวันได้อย่างเรียบง่าย',
        color: Colors.blue.shade100,
      ),
      _buildPage(
        title: 'ปรับลำดับได้ด้วยการลาก',
        subtitle: 'ลากเพื่อจัดลำดับกิจกรรม หรือใช้ปุ่มขึ้น/ลงได้สะดวก',
        color: Colors.green.shade100,
      ),
      _buildPage(
        title: 'รับการแจ้งเตือนและเตรียมตัว',
        subtitle: 'ตั้งเวลาและความสำคัญของกิจกรรม เพื่อวางแผนวันให้มีประสิทธิภาพ',
        color: Colors.purple.shade100,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: TextButton(onPressed: _goToLogin, child: const Text('Skip')),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pc,
                itemCount: pages.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) => pages[i],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(pages.length, (i) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    width: _page == i ? 24 : 12,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _page == i ? Theme.of(context).primaryColor : Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  );
                }),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 24.0),
              child: ElevatedButton(
                onPressed: () {
                  if (_page == pages.length - 1) {
                    _goToLogin();
                  } else {
                    _pc.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.ease);
                  }
                },
                child: Text(_page == pages.length - 1 ? 'Get Started' : 'Next'),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildPage({required String title, required String subtitle, required Color color}) {
    return Container(
      color: color,
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(),
          Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text(subtitle, style: const TextStyle(fontSize: 16)),
          const Spacer(flex: 2),
        ],
      ),
    );
  }
}  // AI-ASSISTED : เรื่องการออกแบบโค้ด
// เพิ่มเติมจากข้อบังคับเพิ่มเติม