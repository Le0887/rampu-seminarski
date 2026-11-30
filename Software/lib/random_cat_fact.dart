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