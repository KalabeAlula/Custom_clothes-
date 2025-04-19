import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: Colors.white,
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(color: Colors.grey[900]),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Image.asset('assets/logo-transparent.png', width: 40),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Custom Ware Clothes',
                            style: GoogleFonts.roboto(
                              color: Colors.red[200],
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Menu',
                      style: GoogleFonts.roboto(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              _buildDrawerItem(
                context: context,
                icon: Icons.home,
                title: 'Home',
                onTap: () => Navigator.pushNamed(context, '/'),
              ),
              _buildDrawerItem(
                context: context,
                icon: Icons.shopping_bag,
                title: 'Products',
                onTap: () => Navigator.pushNamed(context, '/Products'),
              ),
              _buildDrawerItem(
                context: context,
                icon: Icons.star,
                title: 'Reviews',
                onTap: () => Navigator.pushNamed(context, '/reviews'),
              ),
              _buildDrawerItem(
                context: context,
                icon: Icons.contact_mail,
                title: 'Contacts',
                onTap: () => Navigator.pushNamed(context, '/contacts'),
              ),
              _buildDrawerItem(
                context: context,
                icon: Icons.info,
                title: 'About',
                onTap: () => Navigator.pushNamed(context, '/about'),
              ),
              const Divider(),
              _buildDrawerItem(
                context: context,
                icon: Icons.login,
                title: 'Login',
                onTap: () => Navigator.pushNamed(context, '/login'),
              ),
              _buildDrawerItem(
                context: context,
                icon: Icons.person_add,
                title: 'Sign Up',
                onTap: () => Navigator.pushNamed(context, '/register'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.red[200]),
      title: Text(
        title,
        style: GoogleFonts.roboto(color: Colors.black, fontSize: 16),
      ),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
    );
  }
}
