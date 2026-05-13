import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../l10n/generated/app_localizations.dart';

class NavigationDrawer extends StatelessWidget {
  const NavigationDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(authProvider.userName ?? 'Guest'),
            accountEmail: Text(authProvider.userEmail ?? 'Not logged in'),
            currentAccountPicture: CircleAvatar(
              child: ClipOval(child: Icon(Icons.person, size: 40)),
            ),
            decoration: const BoxDecoration(color: Colors.indigo),
          ),
          if (authProvider.isAuthenticated) ...[
            if (authProvider.isAdmin) ...[
              ListTile(
                leading: const Icon(Icons.dashboard),
                title: Text(AppLocalizations.of(context)!.dashboard),
                onTap: () {
                  Navigator.pop(context); // Close drawer
                  Navigator.pushReplacementNamed(context, '/admin');
                },
              ),
              ListTile(
                leading: const Icon(Icons.analytics),
                title: Text(AppLocalizations.of(context)!.analytics),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/admin/analytics');
                },
              ),
              ListTile(
                leading: const Icon(Icons.inventory),
                title: Text(AppLocalizations.of(context)!.productManagement),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/admin/products');
                },
              ),
              ListTile(
                leading: const Icon(Icons.shopping_cart),
                title: Text(AppLocalizations.of(context)!.orders),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/admin/orders');
                },
              ),
              ListTile(
                leading: const Icon(Icons.settings),
                title: Text(AppLocalizations.of(context)!.settings),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/settings');
                },
              ),
            ] else ...[
              ListTile(
                leading: const Icon(Icons.home),
                title: Text(AppLocalizations.of(context)!.home),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushReplacementNamed(context, '/products');
                },
              ),
              ListTile(
                leading: const Icon(Icons.person),
                title: Text(AppLocalizations.of(context)!.profile),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/profile');
                },
              ),
              ListTile(
                leading: const Icon(Icons.favorite_border),
                title: Text(AppLocalizations.of(context)!.myWishlist),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/wishlist');
                },
              ),
              ListTile(
                leading: const Icon(Icons.shopping_cart),
                title: Text(AppLocalizations.of(context)!.myOrders),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/orders');
                },
              ),
              ListTile(
                leading: const Icon(Icons.settings),
                title: Text(AppLocalizations.of(context)!.settings),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/settings');
                },
              ),
              ListTile(
                leading: const Icon(Icons.support),
                title: Text(AppLocalizations.of(context)!.contactSupport),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/settings');
                },
              ),
            ],
          ] else ...[
            // Non-authenticated users options
            ListTile(
              leading: const Icon(Icons.login),
              title: Text(AppLocalizations.of(context)!.login),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacementNamed(context, '/login');
              },
            ),
            ListTile(
              leading: const Icon(Icons.person_add),
              title: Text(AppLocalizations.of(context)!.signUp),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacementNamed(context, '/login');
              },
            ),
            ListTile(
              leading: const Icon(Icons.support),
              title: Text(AppLocalizations.of(context)!.contactSupport),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/settings');
              },
            ),
          ],
          const Divider(),
          if (authProvider.isAuthenticated) ...[
            ListTile(
              leading: const Icon(Icons.logout),
              title: Text(AppLocalizations.of(context)!.logout),
              onTap: () {
                Navigator.pop(context);
                authProvider.logout();
                Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
              },
            ),
          ] else ...[
            ListTile(
              leading: const Icon(Icons.login),
              title: Text(AppLocalizations.of(context)!.login),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacementNamed(context, '/login');
              },
            ),
          ],
        ],
      ),
    );
  }
}
