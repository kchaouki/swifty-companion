import 'package:material_ui/material_ui.dart';

import '../models/user.dart';

class ProfileView extends StatelessWidget {
  final User user;
  final String token;

  const ProfileView({super.key, required this.user, required this.token});

  @override
  Widget build(BuildContext context) {
    // Level and skills come from 42cursus (id 21), or the last cursus.
    final cursus = user.cursusUsers.isEmpty
        ? null
        : user.cursusUsers.firstWhere(
            (c) => c.cursusId == 21,
            orElse: () => user.cursusUsers.last,
          );
    final projects = user.projectsUsers.where((p) => p.isFinished).toList();

    return Scaffold(
      appBar: AppBar(title: Text(user.login)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _avatar(context),
              const SizedBox(height: 12),
              Text(
                user.displayName,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (cursus != null)
                Text(
                  'Level ${cursus.level.toStringAsFixed(2)}',
                  textAlign: TextAlign.center,
                ),
              const SizedBox(height: 16),
              _section('Information', [
                _info(Icons.email_outlined, 'Email', user.email),
                _info(Icons.phone_outlined, 'Mobile', user.phone ?? 'Hidden'),
                _info(
                  Icons.place_outlined,
                  'Location',
                  user.location ?? 'Unavailable',
                ),
                _info(
                  Icons.account_balance_wallet_outlined,
                  'Wallet',
                  '${user.wallet} ₳',
                ),
                _info(
                  Icons.fact_check_outlined,
                  'Evaluation points',
                  '${user.correctionPoints}',
                ),
                _info(Icons.apartment_outlined, 'Campus', user.campus ?? '—'),
              ]),
              _section('Skills', [
                for (final skill in cursus?.skills ?? const <Skill>[])
                  ListTile(
                    title: Text(skill.name),
                    subtitle: LinearProgressIndicator(
                      value: skill.percent / 100,
                    ),
                    trailing: Text(
                      '${skill.level.toStringAsFixed(2)} · ${skill.percent}%',
                    ),
                  ),
              ]),
              _section('Projects', [
                for (final project in projects)
                  ListTile(
                    leading: Icon(
                      project.validated == true
                          ? Icons.check_circle
                          : Icons.cancel,
                      color: project.validated == true
                          ? Colors.green
                          : Colors.red,
                    ),
                    title: Text(project.name),
                    trailing: Text('${project.finalMark ?? 0}'),
                  ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _avatar(BuildContext context) {
    final initial = CircleAvatar(
      child: Text(
        user.login[0].toUpperCase(),
        style: const TextStyle(fontSize: 40),
      ),
    );

    return Center(
      child: SizedBox.square(
        dimension: 100,
        child: ClipOval(
          child: user.imageUrl == null
              ? initial
              : Image.network(
                  user.imageUrl!,
                  headers: {'Authorization': 'Bearer $token'},
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => initial,
                ),
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          if (children.isEmpty)
            const ListTile(title: Text('Nothing to show yet.'))
          else
            ...children,
        ],
      ),
    );
  }

  Widget _info(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value),
    );
  }
}
