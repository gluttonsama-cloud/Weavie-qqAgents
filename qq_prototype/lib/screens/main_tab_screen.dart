import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../widgets/qq_drawer.dart';
import 'message_list.dart';
import 'contact_list.dart';
import 'dynamic_list.dart';

class MainTabScreen extends StatefulWidget {
  const MainTabScreen({super.key});
  @override
  State<MainTabScreen> createState() => _MainTabScreenState();
}

class _MainTabScreenState extends State<MainTabScreen> {
  int _currentIndex = 0;
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(builder: (context, state, _) {
      return Scaffold(
        key: _scaffoldKey,
        drawer: const QQDrawer(),
        body: IndexedStack(index: _currentIndex, children: [
          MessageListScreen(onMenuTap: () => _scaffoldKey.currentState?.openDrawer()),
          ContactListScreen(onMenuTap: () => _scaffoldKey.currentState?.openDrawer()),
          DynamicListScreen(onMenuTap: () => _scaffoldKey.currentState?.openDrawer()),
        ]),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          selectedItemColor: const Color(0xFF0099FF),
          unselectedItemColor: Colors.grey,
          backgroundColor: Colors.white,
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: state.totalUnreadMessages > 0
                ? Badge(label: Text('${state.totalUnreadMessages}'), child: const Icon(Icons.chat_bubble_outline))
                : const Icon(Icons.chat_bubble_outline),
              activeIcon: state.totalUnreadMessages > 0
                ? Badge(label: Text('${state.totalUnreadMessages}'), child: const Icon(Icons.chat_bubble))
                : const Icon(Icons.chat_bubble),
              label: '消息',
            ),
            const BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: '联系人'),
            BottomNavigationBarItem(
              icon: state.unreadDynamicCount > 0
                ? Badge(label: Text('${state.unreadDynamicCount}'), child: const Icon(Icons.explore_outlined))
                : const Icon(Icons.explore_outlined),
              activeIcon: state.unreadDynamicCount > 0
                ? Badge(label: Text('${state.unreadDynamicCount}'), child: const Icon(Icons.explore))
                : const Icon(Icons.explore),
              label: '动态',
            ),
          ],
        ),
      );
    });
  }
}
