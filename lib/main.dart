import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}

/* ================= APP ROOT ================= */
class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isDarkTheme = false;

  void toggleTheme() {
    setState(() => isDarkTheme = !isDarkTheme);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Hi Diet Nutrition',
      theme: isDarkTheme ? ThemeData.dark() : ThemeData(primarySwatch: Colors.green),
      home: AuthPage(toggleTheme: toggleTheme, isDarkTheme: isDarkTheme),
    );
  }
}

/* ================= AUTH PAGE ================= */
class AuthPage extends StatefulWidget {
  final VoidCallback toggleTheme;
  final bool isDarkTheme;

  AuthPage({required this.toggleTheme, required this.isDarkTheme});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool isLogin = true;
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  Future<void> submit() async {
    try {
      if (isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );
      } else {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => Dashboard(toggleTheme: widget.toggleTheme, isDarkTheme: widget.isDarkTheme),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Hi Diet Nutrition', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              SizedBox(height: 30),
              TextField(controller: emailController, decoration: InputDecoration(labelText: 'Email')),
              SizedBox(height: 10),
              TextField(controller: passwordController, obscureText: true, decoration: InputDecoration(labelText: 'Password')),
              SizedBox(height: 20),
              ElevatedButton(onPressed: submit, child: Text(isLogin ? 'Login' : 'Register')),
              TextButton(
                onPressed: () => setState(() => isLogin = !isLogin),
                child: Text(isLogin ? 'Create new account' : 'Already have an account?'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/* ================= DASHBOARD ================= */
class Dashboard extends StatefulWidget {
  final VoidCallback toggleTheme;
  final bool isDarkTheme;

  Dashboard({required this.toggleTheme, required this.isDarkTheme});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  final DatabaseReference ref = FirebaseDatabase.instance.ref().child('diet');

  int dailyGoal = 2000;
  int waterIntake = 0;

  List<Map<String, dynamic>> allFood = [
    {'food': 'Oatmeal', 'cal': 150},
    {'food': 'Grilled Chicken', 'cal': 250},
    {'food': 'Salad', 'cal': 120},
    {'food': 'Brown Rice', 'cal': 200},
    {'food': 'Eggs', 'cal': 70},
    {'food': 'Banana', 'cal': 90},
    {'food': 'Apple', 'cal': 80},
    {'food': 'Yogurt', 'cal': 100},
  ];

  List<Map<String, dynamic>> suggestedDiet = [];

  // Calculate total calories safely
  int totalCalories(Map<dynamic, dynamic> data) {
    int total = 0;
    data.forEach((key, value) {
      final cal = value['calories'];
      if (cal != null) total += int.tryParse(cal.toString()) ?? 0;
    });
    return total;
  }

  // Generate diet plan dynamically based on daily goal
  void generateDietPlan() {
    suggestedDiet.clear();
    int remaining = dailyGoal;
    for (var food in allFood) {
      int cal = int.tryParse(food['cal'].toString()) ?? 0; // ✅ Fixed type error
      if (cal <= remaining) {
        suggestedDiet.add(food);
        remaining -= cal;
      }
      if (remaining <= 0) break;
    }
  }

  void addWater() => setState(() => waterIntake += 250);

  void setGoalDialog() {
    final controller = TextEditingController(text: dailyGoal.toString());
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Set Daily Calorie Goal'),
        content: TextField(controller: controller, keyboardType: TextInputType.number),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              setState(() {
                dailyGoal = int.tryParse(controller.text) ?? dailyGoal;
                generateDietPlan();
              });
              Navigator.pop(context);
            },
            child: Text('Save'),
          ),
        ],
      ),
    );
  }

  void addMeal() {
    if (suggestedDiet.isEmpty) generateDietPlan();
    final food = suggestedDiet[DateTime.now().second % suggestedDiet.length];
    ref.push().set({'meal': 'Lunch', 'food': food['food'], 'calories': food['cal']});
  }

  void resetMealPlan() async {
    await ref.remove();
  }

  Widget homePage(Map<dynamic, dynamic> data) {
    int consumed = totalCalories(data);
    int remaining = dailyGoal - consumed;

    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: ListTile(
              title: Text('Daily Goal'),
              subtitle: Text('Goal: $dailyGoal kcal\nConsumed: $consumed kcal\nRemaining: $remaining kcal'),
              trailing: IconButton(icon: Icon(Icons.edit), onPressed: setGoalDialog),
            ),
          ),
          SizedBox(height: 16),
          Card(
            child: ListTile(
              title: Text('Water Intake'),
              subtitle: Text('$waterIntake ml today'),
              trailing: IconButton(icon: Icon(Icons.local_drink), onPressed: addWater),
            ),
          ),
          SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Suggested Diet Plan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ElevatedButton(onPressed: generateDietPlan, child: Text('Refresh')),
            ],
          ),
          ...suggestedDiet.map((item) => Card(
            child: ListTile(
              leading: Icon(Icons.restaurant),
              title: Text(item['food']),
              trailing: Text('${item['cal']} kcal'),
            ),
          )),
          SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Your Meals', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ElevatedButton(onPressed: resetMealPlan, child: Text('Reset Meals')),
            ],
          ),
          ...data.values.map<Widget>((item) {
            final food = item['food'] ?? '';
            final meal = item['meal'] ?? '';
            final cal = item['calories'] ?? 0;
            return Card(
              child: ListTile(title: Text(food.toString()), subtitle: Text('$meal - ${cal.toString()} kcal')),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget settingsPage() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          ListTile(
            title: Text('Dark/Light Theme'),
            trailing: Switch(value: widget.isDarkTheme, onChanged: (_) => widget.toggleTheme()),
          ),
          ListTile(
            title: Text('Reset Water Intake'),
            trailing: ElevatedButton(onPressed: () => setState(() => waterIntake = 0), child: Text('Reset')),
          ),
        ],
      ),
    );
  }

  Widget privacyPage() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Text('Privacy Policy Placeholder', style: TextStyle(fontSize: 18), textAlign: TextAlign.center),
      ),
    );
  }

  String currentPage = 'Home';

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DatabaseEvent>(
      stream: ref.onValue,
      builder: (context, snapshot) {
        // ===== Null-safe snapshot handling =====
        Map<dynamic, dynamic> data = {};
        if (snapshot.hasData && snapshot.data!.snapshot.value != null) {
          final raw = snapshot.data!.snapshot.value;
          if (raw is Map<dynamic, dynamic>) data = raw;
          else if (raw is List) {
            data = {};
            for (int i = 0; i < raw.length; i++) {
              if (raw[i] != null) data[i] = raw[i];
            }
          }
        }

        Widget page;
        if (currentPage == 'Home') page = homePage(data);
        else if (currentPage == 'Settings') page = settingsPage();
        else page = privacyPage();

        return Scaffold(
          appBar: AppBar(title: Text(currentPage)),
          drawer: Drawer(
            child: ListView(
              children: [
                DrawerHeader(
                  decoration: BoxDecoration(color: Colors.green),
                  child: Text('Hi Diet Nutrition', style: TextStyle(color: Colors.white, fontSize: 22)),
                ),
                ListTile(
                  leading: Icon(Icons.home),
                  title: Text('Home'),
                  onTap: () => setState(() => currentPage = 'Home'),
                ),
                ListTile(
                  leading: Icon(Icons.settings),
                  title: Text('Settings'),
                  onTap: () => setState(() => currentPage = 'Settings'),
                ),
                ListTile(
                  leading: Icon(Icons.privacy_tip),
                  title: Text('Privacy'),
                  onTap: () => setState(() => currentPage = 'Privacy'),
                ),
                ListTile(
                  leading: Icon(Icons.logout),
                  title: Text('Logout'),
                  onTap: () async {
                    await FirebaseAuth.instance.signOut();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => AuthPage(toggleTheme: widget.toggleTheme, isDarkTheme: widget.isDarkTheme)),
                    );
                  },
                ),
              ],
            ),
          ),
          floatingActionButton: currentPage == 'Home' ? FloatingActionButton(child: Icon(Icons.add), onPressed: addMeal) : null,
          body: page,
        );
      },
    );
  }
}
