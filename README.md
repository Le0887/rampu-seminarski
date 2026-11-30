# Korištenje udaljenih servisa i servisa treće strane

## Uvod
U ovom poglavlju opisana je integracija Firebase Authentication sustava u kombinaciji s GitHub OAuth protokolom za sigurnu prijavu korisnika bez potrebe za ručnim upravljanjem lozinkama. Dodatno je prikazana komunikacija Flutter aplikacije s vanjskim REST servisima pomoću HTTP klijenta dio. U strukturu i dizajniranje korisničkog sučelja neću ulaziti jer je to bilo dosta detaljno obrađeno na prijašnjim prezentacijama.

## Potrebni paketi
- firebase_auth: ^7.1.0
- firebase_core: ^5.2.0
- font_awesome_flutter: ^11.0.0
- dio: ^5.11.1
instalacija potrebnih paketa se radi putem naredbe **flutter pub get**

## Github OAuth setup
Na GitHub profilu potrebno je navigirati do Developer Settings -> OAuth apps
Odaberemo **New OAuth App** i ispunimo osnovne podatke o našoj aplikaciji.
Povratna URL adresa koju trebamo unijeti se generira u Firebase web konzoli u idućem koraku.

## Firebase setup
Firebase nam služi kao posrednik koji sigurno upravlja prijavom i OAuth razmjenom tokena između naše aplikacije i u ovom slučaju GitHub klijenta.
U Firebase Console (console.firebase.google.com) prvo kreiramo novi projekt. U lijevom izborniku otvaramo Build -> Authentication i pokrenuti servis. Na kartici Sign-in method moramo odabrati GitHub s popisa pružatelja usluga i uključiti prekidač Enable. na kraju unesemo prethodno dobivene vrijednosti Client ID i Client Secret s GitHuba te spremimo promjene.

## Firebase cli
**npm install -g firebase-tools** komandom preuzimamo potrebne alate za rad sa Firebaseom preko *command line interface-a*.
**firebase login** komandom se prijavljujemo na naš Firebase račun.
**dart pub global activate flutterfire_cli** aktiviramo flutterfire alat.
**dart pub global run flutterfire_cli:flutterfire configure** komandom pokrećemo cli izbornik koji dohvaća naše Firebase projekte.
Ako smo sve dobro odradili u Firebase-u moći ćemo odabrati svoj projekt i povezati ga sa našom Flutter aplikacijom. Tada se generriaju dvije datoteke (firebase.json i firebase_options.dart) s javnim identifikatorima naše aplikacije.
**cd android && gradlew signingReport** komandom možemo pročitati naše SHA-1 i SHA-256 ključeve koje trebamo zalijepiti u Firebase konzolu putem Project settings -> Ime projekta -> SHA certificate fingerprints kako bi Firebase prepoznao našu aplikaciju.

## Github login
```dart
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
```

## Korištenje 'dio' paketa
```dart
import 'package:dio/dio.dart';

final dio = Dio();

Future<String> catFact() async{
  try{
    final response = await dio.get('https://catfact.ninja/fact');
    return response.data['fact'] as String;
  }
  catch(e){
    return 'Network error';
  }
}
```
