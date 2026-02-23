import 'package:bhumigold/main.dart';
import 'package:bhumigold/wallet_topups_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({Key? key}) : super(key: key);

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final Color primaryColor = const Color(0xFF1F2937);
  final Color accentColor = const Color(0xFFD4AF37);
  final Color cardColor = Colors.white;
  final Color textColor = Colors.black87;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const NavBarA(),
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            Icon(Icons.diamond_outlined, color: accentColor),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                "Admin Dashboard",
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.payment, color: accentColor),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => WalletTopupsPage(),
                ),
              );
            },
            tooltip: 'Payment Transactions',
          ),
          IconButton(
            icon: Icon(Icons.notifications_outlined, color: accentColor),
            onPressed: () {},
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('UserData').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Text('Something went wrong');
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final users = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              final name = user['name'] ?? 'No Name';
              final email = user['email'] ?? '';
              bool isVerified = false;
              try {
                isVerified = user.get('isVerified') as bool;
              } catch (e) {
                isVerified = false;
              }
              return Card(
                color: cardColor,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: accentColor,
                    child: const Icon(Icons.person, color: Colors.white),
                  ),
                  title: Text(name, style: TextStyle(color: textColor)),
                  subtitle: Text(email),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isVerified ? Icons.check_circle : Icons.cancel,
                        color: isVerified ? Colors.green : Colors.red,
                      ),
                      Icon(Icons.arrow_forward_ios, color: accentColor),
                    ],
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => UserDetailPage(userId: user.id),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class NavBarA extends StatefulWidget {
  const NavBarA({Key? key}) : super(key: key);

  @override
  State<NavBarA> createState() => _NavBarAState();
}

class _NavBarAState extends State<NavBarA> with TickerProviderStateMixin {
  late AnimationController _tapAnimationController;
  late AnimationController _listAnimationController;
  late List<Animation<Offset>> _slideAnimations;
  int _selectedIndex = -1;
  final List<IconData> _icons = [
    Icons.image,
    Icons.add,
    Icons.attach_money,
    Icons.monetization_on,
    Icons.person,
    Icons.edit_document,
    Icons.edit_document,
    Icons.logout,
  ];

  @override
  void initState() {
    super.initState();

    // Controller for tap animation
    _tapAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );

    // Controller for list animation
    _listAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    // Create staggered animations for list items
    _slideAnimations = List.generate(
      _icons.length,
      (index) => Tween<Offset>(
        begin: const Offset(-1.0, 0.0),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _listAnimationController,
        curve: Interval(
          index * (1.0 / _icons.length) * 0.6,
          (index + 1) * (1.0 / _icons.length),
          curve: Curves.easeOutCubic,
        ),
      )),
    );

    _listAnimationController.forward();
  }

  @override
  void dispose() {
    _tapAnimationController.dispose();
    _listAnimationController.dispose();
    super.dispose();
  }

  Widget _buildAnimatedListTile({
    required int index,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    required Animation<Offset> slideAnimation,
  }) {
    // Modern luxury color palette
    const accentColor = Color(0xFFD4AF37); // Gold color
    const primaryDark = Color(0xFF1F2937);

    return SlideTransition(
      position: slideAnimation,
      child: MouseRegion(
        onEnter: (_) => setState(() => _selectedIndex = index),
        onExit: (_) => setState(() => _selectedIndex = -1),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            gradient: _selectedIndex == index
                ? LinearGradient(
                    colors: [
                      accentColor.withOpacity(0.3),
                      Colors.white,
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  )
                : null,
            borderRadius: BorderRadius.circular(12.0),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: ListTile(
            leading: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _selectedIndex == index
                    ? accentColor
                    : primaryDark.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 22,
                color: _selectedIndex == index ? Colors.white : accentColor,
              ),
            ),
            title: Text(
              title,
              style: TextStyle(
                fontWeight: _selectedIndex == index
                    ? FontWeight.bold
                    : FontWeight.normal,
                color: _selectedIndex == index ? primaryDark : Colors.black87,
                letterSpacing: 0.3,
              ),
            ),
            onTap: () {
              _tapAnimationController.forward().then((_) {
                _tapAnimationController.reverse();
                onTap();
              });
            },
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Modern luxury color palette
    const primaryColor = Color(0xFF1F2937);
    const accentColor = Color(0xFFD4AF37); // Gold color

    // Navigation items with their actions
    final navItems = [
      {
        'title': "Manage Carousel Images",
        'action': () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => ManageCarouselScreen()),
          );
        },
      },
      {
        'title': "Manage Products",
        'action': () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => ManageProductPage()),
          );
        },
      },
      {
        'title': "Set Gold Rate",
        'action': () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => SetGoldRateScreen()),
          );
        },
      },
      {
        'title': "Buy/Sell Gold List",
        'action': () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => TransactionsScreen()),
          );
        },
      },
      {
        'title': "Withdrawal Requests",
        'action': () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => AdminWithdrawRequestsPage()),
          );
        },
      },
      {
        'title': "Edit Terms & Conditions",
        'action': () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => TermsConditionsScreen()),
          );
        },
      },
      {
        'title': "Edit Round Screen",
        'action': () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => UpdateMarqueeTextPage()),
          );
        },
      },
      {
        'title': "Logout",
        'action': () {
          UserSession.clear();
          Navigator.pop(context);
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => LoginPage()),
            (Route<dynamic> route) => false,
          );
        },
      },
    ];

    return Drawer(
      elevation: 16.0,
      backgroundColor: Colors.white,
      child: Column(
        children: [
          // Custom drawer header with gold accents
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [primaryColor, Color(0xFF111827)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: accentColor,
                          radius: 32,
                          child: Icon(
                            Icons.admin_panel_settings,
                            size: 36,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Admin Panel",
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              UserSession.email ?? "Not logged in",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[300],
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: accentColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.verified, color: accentColor, size: 18),
                          SizedBox(width: 8),
                          Text(
                            "Gold App Admin",
                            style: TextStyle(
                              color: accentColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Small divider with gold accent
          Container(
            height: 4,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [accentColor.withOpacity(0.3), accentColor],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
          ),

          // Menu items
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
              ),
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 12),
                itemCount: _icons.length,
                itemBuilder: (context, index) {
                  // Add divider before Logout
                  if (index == _icons.length - 1) {
                    return Column(
                      children: [
                        Divider(
                          height: 24,
                          thickness: 1,
                          color: Colors.grey[200],
                          indent: 16,
                          endIndent: 16,
                        ),
                        _buildAnimatedListTile(
                          index: index,
                          icon: _icons[index],
                          title: navItems[index]['title'] as String,
                          onTap: navItems[index]['action'] as VoidCallback,
                          slideAnimation: _slideAnimations[index],
                        ),
                      ],
                    );
                  }

                  return _buildAnimatedListTile(
                    index: index,
                    icon: _icons[index],
                    title: navItems[index]['title'] as String,
                    onTap: navItems[index]['action'] as VoidCallback,
                    slideAnimation: _slideAnimations[index],
                  );
                },
              ),
            ),
          ),

          // App version footer with gold accents
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              border: Border(
                top: BorderSide(
                  color: accentColor.withOpacity(0.3),
                  width: 1,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.verified_user, color: accentColor, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Admin Panel v1.0',
                      style: TextStyle(
                        color: primaryColor,
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Gold',
                    style: TextStyle(
                      color: accentColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
