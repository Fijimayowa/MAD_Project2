import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'risk_screen.dart';

// Names and difficulty read from the supplied map (a fictional mountain).
const trails = [
  ('Ridge Trail', 'Beginner', Colors.green),
  ('Zipline', 'Beginner', Colors.green),
  ('East Face Gully', 'Beginner', Colors.green),
  ('Blockade', 'Intermediate', Colors.blue),
  ('Chainsaw', 'Intermediate', Colors.blue),
  ('Dry Reach', 'Intermediate', Colors.blue),
  ('Skyline', 'Advanced', Colors.grey),
  ('West Flank', 'Advanced', Colors.grey),
];

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          leading: const Padding(padding: EdgeInsets.all(8),
              child: CircleAvatar(backgroundImage: AssetImage('assets/images/avatar.jpg'))),
          title: const Text('BigFoot'),
          actions: [
            IconButton(tooltip: 'Sign out', icon: const Icon(Icons.logout),
                onPressed: FirebaseAuth.instance.signOut),
          ],
        ),
        body: switch (tab) {
          0 => const RiskScreen(),
          1 => ListView(children: [
              SizedBox(height: 280, child: InteractiveViewer(maxScale: 6,
                  child: Image.asset('assets/images/map.jpg'))),
              for (final (name, level, color) in trails)
                ListTile(leading: Icon(Icons.terrain, color: color),
                    title: Text(name), subtitle: Text(level)),
            ]),
          _ => ListView(children: [
              Image.asset('assets/images/collectible.jpg'),
              const ListTile(title: Text('Quests'), subtitle: Text('Not built yet')),
            ]),
        },
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.warning_amber), label: 'Risk'),
            NavigationDestination(icon: Icon(Icons.map), label: 'Trails'),
            NavigationDestination(icon: Icon(Icons.flag), label: 'Quests'),
          ],
        ),
      );
}
