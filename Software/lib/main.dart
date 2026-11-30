import 'dart:developer';
import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'app_colors.dart';
import 'random_cat_fact.dart';
import 'send_post_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Seminarski',
      theme: ThemeData(
        colorScheme: .fromSeed(
          seedColor: AppColors.pastelGreen,
        ),
      ),
      home: const MyHomePage(title: 'RAMPU Seminar'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String? _selectedFood;
  List<DropdownMenuItem<String>> catsList() {
    return ['riba', 'whiskas kreker', 'pašteta'].map((String stavka) {
      return DropdownMenuItem<String>(
        value: stavka,
        child: Text(stavka),
      );
    }).toList();
  }

  void showSnack(String message){
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 3),
        width: 150,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: AppColors.darkGreen,
      ),
    );
  }

  Future<UserCredential?> githubSignIn() async{
    try{
      final githubProvider = GithubAuthProvider();

      final userCredential = await FirebaseAuth.instance.signInWithProvider(githubProvider);

      var user = userCredential.user;
      log('User: ${user?.displayName}');
      log('Email: ${user?.email}');

      return userCredential;
    }
    on FirebaseAuthException catch(e){
      showSnack("Github sign in failed, ${e}");
      return null;
    }
  }

  String showUsername(){
    final User? user = FirebaseAuth.instance.currentUser;
    if(user != null){
      final String? username = user.displayName;
      return username!;
    }
    else{
      return 'Anonymous';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: [
          TextButton.icon(
            onPressed: () async{
              if(FirebaseAuth.instance.currentUser != null){
                await FirebaseAuth.instance.signOut();
              }
              else{
                await githubSignIn();
              }
              if (mounted) {
                setState(() {});
              }
            },
            label: Text(showUsername()),
            icon: const FaIcon(FontAwesomeIcons.githubAlt),
          )
        ],
      ),
      body: Center(
        child: Column(
          spacing: 50,
          mainAxisAlignment: .center,
          children: [
            DropdownButton(
              value: _selectedFood,
              hint: const Text("Odaberi hranu"),
              items: catsList(),
              onChanged: (String? newSelection){
                setState(() {
                  _selectedFood = newSelection;
                });
              },
            ),
            FilledButton(
                onPressed: (){
                  if (_selectedFood == null) {
                    showSnack('Molim odaberite hranu');
                    return;
                  }
                  else{
                    Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => SendPostScreen(
                          selectedFood: _selectedFood!,
                          username: showUsername(),
                        ))
                    );
                  }
                },
                child: const Icon(Icons.arrow_forward)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async{
          final cat_fact = await catFact();
          if(context.mounted){
            showDialog(
                context: context,
                builder: (context) => AlertDialog(
                    content: Text(cat_fact),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Ok')
                      )
                    ]
                ));
          }
        },
        tooltip: 'Nasumična činjenica',
        child: const FaIcon(FontAwesomeIcons.cat),
      ),
    );
  }
}
