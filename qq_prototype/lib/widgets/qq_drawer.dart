import 'package:flutter/material.dart';

class QQDrawer extends StatelessWidget {
  const QQDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: MediaQuery.of(context).size.width * 0.75,
      backgroundColor: Colors.white,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.only(top: 60, left: 20, right: 20, bottom: 20),
            color: const Color(0xFFF8F9FA),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const CircleAvatar(radius: 35, backgroundColor: Color(0xFF0099FF), child: Text('我', style: TextStyle(color: Colors.white, fontSize: 24))),
                    IconButton(icon: const Icon(Icons.qr_code, color: Colors.grey), onPressed: () {}),
                  ],
                ),
                const SizedBox(height: 15),
                const Text('Demo User', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                const Row(children: [
                  Icon(Icons.stars, color: Colors.amber, size: 16),
                  Icon(Icons.wb_sunny, color: Colors.amber, size: 16),
                  Icon(Icons.wb_sunny, color: Colors.amber, size: 16),
                  Icon(Icons.nightlight_round, color: Colors.amber, size: 16),
                ]),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _item(Icons.photo_outlined, '相册'),
                _item(Icons.star_outline, '收藏'),
                _item(Icons.folder_outlined, '文件'),
                _item(Icons.account_balance_wallet_outlined, '钱包'),
                _item(Icons.card_membership_outlined, '会员中心'),
                _item(Icons.style_outlined, '个性装扮'),
                _item(Icons.wifi_tethering, '免流量'),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFF0F0F0)))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _bottomBtn(Icons.settings_outlined, '设置'),
                _bottomBtn(Icons.wb_sunny_outlined, '日间'),
                _bottomBtn(Icons.location_on_outlined, '定位'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _item(IconData icon, String title) {
    return ListTile(
      leading: Icon(icon, color: Colors.black87, size: 22),
      title: Text(title, style: const TextStyle(fontSize: 16)),
      onTap: () {},
    );
  }

  static Widget _bottomBtn(IconData icon, String label) {
    return Row(children: [
      Icon(icon, size: 18, color: Colors.black87),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(fontSize: 14)),
    ]);
  }
}
