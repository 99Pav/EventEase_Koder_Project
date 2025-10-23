import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(ChangeNotifierProvider(create: (_) => AuthModel(), child: MyApp()));
}

class AuthModel extends ChangeNotifier {
  String? token;
  String apiBase = 'http://127.0.0.1:8000';
  void setToken(String t) { token = t; notifyListeners(); }
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EventEase (Windows Basic)',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  @override State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController(text: 'admin@eventease.com');
  final _password = TextEditingController(text: 'admin123');
  bool _loading = false;
  String _error = '';

  void _login() async {
    setState(() { _loading = true; _error = ''; });
    final auth = Provider.of<AuthModel>(context, listen: false);
    final resp = await http.post(Uri.parse(auth.apiBase + '/token'),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {'username': _email.text, 'password': _password.text},
    );
    setState(() { _loading = false; });
    if (resp.statusCode == 200) {
      final data = json.decode(resp.body);
      auth.setToken(data['access_token']);
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => EventsPage()));
    } else {
      setState(() { _error = 'Login failed: ' + resp.body; });
    }
  }

  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('EventEase Login')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: _email, decoration: InputDecoration(labelText: 'Email')),
          TextField(controller: _password, decoration: InputDecoration(labelText: 'Password'), obscureText: true),
          SizedBox(height: 12),
          if (_error.isNotEmpty) Text(_error, style: TextStyle(color: Colors.red)),
          ElevatedButton(onPressed: _loading ? null : _login, child: _loading ? CircularProgressIndicator() : Text('Login')),
          SizedBox(height: 12),
          ElevatedButton(onPressed: () { Navigator.push(context, MaterialPageRoute(builder: (_) => EventsPage())); }, child: Text('Continue as Guest'))
        ],),
      ),
    );
  }
}

class EventsPage extends StatefulWidget {
  @override State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  List events = [];
  bool loading = true;
  String error = '';

  @override void initState() {
    super.initState();
    fetchEvents();
  }

  void fetchEvents() async {
    setState(() { loading = true; error = ''; });
    final auth = Provider.of<AuthModel>(context, listen: false);
    try {
      final resp = await http.get(Uri.parse(auth.apiBase + '/events'));
      if (resp.statusCode == 200) {
        setState(() { events = json.decode(resp.body); });
      } else {
        setState(() { error = 'Failed to load events'; });
      }
    } catch (e) {
      setState(() { error = 'Error: ' + e.toString(); });
    } finally {
      setState(() { loading = false; });
    }
  }

  void bookEvent(int eventId) async {
    final auth = Provider.of<AuthModel>(context, listen: false);
    if (auth.token == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Login to book events')));
      return;
    }
    final resp = await http.post(Uri.parse(auth.apiBase + '/events/$eventId/book'),
      headers: {'Authorization': 'Bearer ' + auth.token!});
    if (resp.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Booked successfully')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Booking failed: ' + resp.body)));
    }
  }

  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Events')),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: loading ? Center(child: CircularProgressIndicator()) : error.isNotEmpty ? Center(child: Text(error)) : ListView.builder(
          itemCount: events.length,
          itemBuilder: (c,i){
            final e = events[i];
            return Card(
              child: ListTile(
                title: Text(e['title'] ?? 'No title'),
                subtitle: Text('${e['date']} • ${e['location'] ?? ''}'),
                trailing: ElevatedButton(onPressed: () => bookEvent(e['id']), child: Text('Book')),
              ),
            );
          }
        ),
      ),
    );
  }
}
