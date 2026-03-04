// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class HomePage extends StatefulWidget {
//   @override
//   _HomePageState createState() => _HomePageState();
// }

// class _HomePageState extends State<HomePage> {
//   String _userName = "User";

//   @override
//   void initState() {
//     super.initState();
//     _loadUser();
//   }

//   _loadUser() async {
//     final prefs = await SharedPreferences.getInstance();
//     setState(() {
//       _userName = prefs.getString('user_name') ?? "User";
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Frugal AI"),
//         actions: [
//           Padding(
//             padding: EdgeInsets.only(right: 16),
//             child: CircleAvatar(
//               backgroundColor: Colors.deepPurple.shade100,
//               child: Text(
//                 _userName[0].toUpperCase(), // The Round Icon
//                 style: TextStyle(
//                   color: Colors.deepPurple,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//       body: Center(child: Text("Welcome, $_userName!")),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_chart/fl_chart.dart'; // Add fl_chart to pubspec.yaml
import '../widgets/sidebar.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _userName = "User";

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('user_name') ?? "User";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Frugal AI"),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: CircleAvatar(
              backgroundColor: Colors.deepPurple.shade100,
              child: Text(
                _userName.isNotEmpty ? _userName[0].toUpperCase() : "U",
                style: TextStyle(
                  color: Colors.deepPurple,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      drawer: AppSidebar(userName: _userName), // Sidebar Binding
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Welcome back, $_userName!",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            Text(
              "Financial Performance (Real-time)",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            SizedBox(
              height: 250,
              child: _buildFinancialGraph(),
            ), // Real-time Graph
            SizedBox(height: 20),
            _buildSummaryCards(),
          ],
        ),
      ),
    );
  }

  Widget _buildFinancialGraph() {
    return LineChart(
      LineChartData(
        gridData: FlGridData(show: true),
        lineBarsData: [
          LineChartBarData(
            spots: [FlSpot(0, 1), FlSpot(1, 3), FlSpot(2, 8)],
            color: Colors.green,
            isCurved: true,
          ), // Savings
          LineChartBarData(
            spots: [FlSpot(0, 4), FlSpot(1, 2), FlSpot(2, 5)],
            color: Colors.red,
            isCurved: true,
          ), // Expense
          LineChartBarData(
            spots: [FlSpot(0, 2), FlSpot(1, 5), FlSpot(2, 7)],
            color: Colors.blue,
            isCurved: true,
          ), // Invest
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _statCard("Saved", "\$1,200", Colors.green),
        _statCard("Spent", "\$450", Colors.red),
        _statCard("Invested", "\$800", Colors.blue),
      ],
    );
  }

  Widget _statCard(String title, String val, Color color) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(title),
          Text(
            val,
            style: TextStyle(fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}
