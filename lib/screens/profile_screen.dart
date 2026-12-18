import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/flora_store.dart';
import '../widgets/common.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() =>
      _ProfileScreenState();
}

class _ProfileScreenState
    extends State<ProfileScreen> {

  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirm = TextEditingController();

  final form = GlobalKey<FormState>();

  bool register = false;
  bool hidden = true;
  bool hiddenConfirm = true;

  String? error;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    confirm.dispose();

    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;

    setState(() => error = null);

    try {
      await context.read<FloraStore>().login(
        email.text,
        password.text,
        name: register ? name.text : null,
      );

      if (!mounted) return;

      password.clear();
      confirm.clear();

      setState(() {
        register = false;
        error = null;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          error = e.toString().replaceFirst(
            'Exception: ',
            '',
          );
        });
      }
    }
  }

  Widget authForm(FloraStore store) {
    final colors = Theme.of(context).colorScheme;

    return Form(
      key: form,

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.stretch,

        children: [
          const Icon(
            Icons.local_florist,
            color: Color(0xFFDE9BB6),
            size: 42,
          ),

          const SizedBox(height: 14),

          Text(
            register
                ? 'Join the magic garden'
                : 'Welcome back, flower fairy',

            style: TextStyle(
              fontSize: 30,
              fontFamily: 'serif',
              fontWeight: FontWeight.bold,
              color: colors.primary,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'A little magic is waiting for you.',
          ),

          const SizedBox(height: 24),

          if (register) ...[
            TextFormField(
              controller: name,

              decoration: const InputDecoration(
                labelText: 'Full name',
                prefixIcon: Icon(
                  Icons.person_outline,
                ),
              ),

              validator: (value) {
                if (value == null ||
                    value.trim().isEmpty) {
                  return 'Enter your name';
                }

                return null;
              },
            ),

            const SizedBox(height: 12),
          ],

          TextFormField(
            controller: email,

            keyboardType:
            TextInputType.emailAddress,

            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.mail_outline),
            ),

            validator: (value) {
              if (value == null ||
                  !RegExp(
                    r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                  ).hasMatch(value.trim())) {
                return 'Enter a valid email';
              }

              return null;
            },
          ),

          const SizedBox(height: 12),

          TextFormField(
            controller: password,
            obscureText: hidden,

            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(
                Icons.lock_outline,
              ),

              suffixIcon: IconButton(
                onPressed: () {
                  setState(() => hidden = !hidden);
                },

                icon: Icon(
                  hidden
                      ? Icons.visibility_off
                      : Icons.visibility,
                ),
              ),
            ),

            validator: (value) {
              if (value == null ||
                  value.length < 6) {
                return 'Minimum 6 characters';
              }

              return null;
            },
          ),

          if (register) ...[
            const SizedBox(height: 12),

            TextFormField(
              controller: confirm,
              obscureText: hiddenConfirm,

              decoration: InputDecoration(
                labelText: 'Confirm password',

                prefixIcon: const Icon(
                  Icons.lock_outline,
                ),

                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      hiddenConfirm = !hiddenConfirm;
                    });
                  },

                  icon: Icon(
                    hiddenConfirm
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                ),
              ),

              validator: (value) {
                if (value != password.text) {
                  return 'Passwords do not match';
                }

                return null;
              },
            ),
          ],

          if (error != null)
            Padding(
              padding: const EdgeInsets.only(
                top: 12,
              ),

              child: Text(
                error!,
                style: TextStyle(
                  color: colors.error,
                ),
              ),
            ),

          const SizedBox(height: 24),

          FilledButton(
            onPressed: store.busy ? null : submit,

            child: store.busy
                ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
              ),
            )
                : Text(
              register
                  ? 'Create account'
                  : 'Sign in',
            ),
          ),

          const SizedBox(height: 8),

          TextButton(
            onPressed: store.busy
                ? null
                : () {
              setState(() {
                register = !register;
                error = null;
                password.clear();
                confirm.clear();
              });
            },

            child: Text(
              register
                  ? 'Already registered? Sign in'
                  : 'New here? Create an account',
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'Local demo account · no cloud sync',

            textAlign: TextAlign.center,

            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget authPage(FloraStore store) {
    return Card(
      elevation: 0,

      child: Padding(
        padding: const EdgeInsets.all(22),

        child: LayoutBuilder(
          builder: (_, constraints) {
            final wide = constraints.maxWidth > 650;

            final art = Petals(
              child: Container(
                height: wide ? 500 : 220,
                width: double.infinity,

                decoration: BoxDecoration(
                  borderRadius:
                  BorderRadius.circular(24),

                  gradient: fairyGradient,
                ),

                child: const FloraArt(),
              ),
            );

            if (wide) {
              return Row(
                children: [
                  Expanded(child: art),

                  const SizedBox(width: 28),

                  Expanded(
                    child: authForm(store),
                  ),
                ],
              );
            }

            return Column(
              children: [
                art,

                const SizedBox(height: 24),

                authForm(store),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget profilePage(FloraStore store) {
    final user = store.user!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        Container(
          padding: const EdgeInsets.all(24),

          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),

            gradient: fairyGradient,
          ),

          child: Column(
            children: [
              const SizedBox(
                height: 180,
                child: FloraArt(),
              ),

              CircleAvatar(
                radius: 32,

                backgroundColor:
                const Color(0xFF79966B),

                child: Text(
                  user.name.substring(0, 1).toUpperCase(),

                  style: const TextStyle(
                    fontSize: 28,
                    color: Colors.white,
                  ),
                ),
              ),

              const SizedBox(height: 14),

              Text(
                user.name,

                textAlign: TextAlign.center,

                style: const TextStyle(
                  fontSize: 28,
                  color: Color(0xFF567649),
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(
                user.email,

                textAlign: TextAlign.center,

                style: const TextStyle(
                  color: Color(0xFF755B69),
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'Welcome to your magical garden ♡',
                style: TextStyle(
                  color: Color(0xFF567649),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        Card(
          child: ListTile(
            leading: const Icon(Icons.favorite_border),

            title: const Text('Favourite flowers'),

            trailing: Text(
              '${store.favorites.length}',
            ),

            onTap: () => store.navigate(2),
          ),
        ),

        Card(
          child: ListTile(
            leading: const Icon(
              Icons.shopping_bag_outlined,
            ),

            title: const Text('My bouquets'),

            trailing: Text(
              '${store.orders.length}',
            ),

            onTap: () => store.navigate(3),
          ),
        ),

        Card(
          child: SwitchListTile(
            title: const Text('Dark mode'),
            value: store.dark,
            onChanged: store.theme,

            secondary: const Icon(
              Icons.dark_mode_outlined,
            ),
          ),
        ),

        const SizedBox(height: 20),

        OutlinedButton.icon(
          onPressed: () {
            guard(context, store.logout);
          },

          icon: const Icon(Icons.logout),

          label: const Text('Sign out'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<FloraStore>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),

      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: store.user == null
                ? 950
                : 650,
          ),

          child: AnimatedSwitcher(
            duration: const Duration(
              milliseconds: 300,
            ),

            child: KeyedSubtree(
              key: ValueKey(
                store.user == null
                    ? 'auth'
                    : store.user!.id,
              ),

              child: store.user == null
                  ? authPage(store)
                  : profilePage(store),
            ),
          ),
        ),
      ),
    );
  }
}