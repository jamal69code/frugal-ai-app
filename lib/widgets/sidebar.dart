// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class AppSidebar extends StatefulWidget {
//   final String userName;
//   AppSidebar({required this.userName});

//   @override
//   _AppSidebarState createState() => _AppSidebarState();
// }

// class _AppSidebarState extends State<AppSidebar> {
//   // Use localhost:8080 for Chrome connection
//   final String backendUrl = "http://localhost:8080/api";
//   final User? currentUser = FirebaseAuth.instance.currentUser;

//   @override
//   Widget build(BuildContext context) {
//     return Drawer(
//       child: ListView(
//         padding: EdgeInsets.zero,
//         children: [
//           // 1. DYNAMIC USER LOGO / SIGN-IN PORTAL
//           UserAccountsDrawerHeader(
//             decoration: BoxDecoration(color: Colors.deepPurple),
//             currentAccountPicture: CircleAvatar(
//               backgroundColor: Colors.white,
//               child: Text(
//                 widget.userName.isNotEmpty
//                     ? widget.userName[0].toUpperCase()
//                     : "U",
//                 style: TextStyle(
//                   fontSize: 24,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.deepPurple,
//                 ),
//               ),
//             ),
//             accountName: Text(
//               currentUser != null ? widget.userName : "Guest Portal",
//             ),
//             accountEmail: Text(currentUser?.email ?? "Sign in to save data"),
//           ),

//           // 2. AUTHENTICATION (If not logged in)
//           if (currentUser == null)
//             ListTile(
//               leading: Icon(Icons.login, color: Colors.green),
//               title: Text("Login / Sign In"),
//               onTap: () => Navigator.pushNamed(context, '/login'),
//             ),

//           // 3. INVESTMENT SECTION (Bitcoin, Trade, Crypto)
//           ExpansionTile(
//             leading: Icon(Icons.account_balance_wallet, color: Colors.blue),
//             title: Text("Investments (Bal: \$1,240.00)"),
//             subtitle: Text("Crypto, Trade, Bitcoin"),
//             children: [
//               ListTile(
//                 leading: Icon(Icons.currency_bitcoin),
//                 title: Text("Invest in Bitcoin"),
//                 onTap: () => _handleInvestment("Bitcoin", 100),
//               ),
//               ListTile(
//                 leading: Icon(Icons.show_chart),
//                 title: Text("Stock Trading"),
//                 onTap: () => _handleInvestment("Stocks", 250),
//               ),
//             ],
//           ),

//           // 4. MANUAL EXPENSE RECORD
//           ListTile(
//             leading: Icon(Icons.edit_document, color: Colors.orange),
//             title: Text("Record Manual Expense"),
//             onTap: () => _showExpenseDialog(),
//           ),

//           // 5. TRANSACTION RECORD PORTAL (History)
//           ListTile(
//             leading: Icon(Icons.receipt_long, color: Colors.grey),
//             title: Text("All Transaction History"),
//             onTap: () {}, // Navigate to history screen
//           ),

//           // 6. NOTIFICATION & ENCRYPTION SETTINGS
//           ListTile(
//             leading: Icon(Icons.notifications_active, color: Colors.teal),
//             title: Text("Notification & Encryption"),
//             subtitle: Text("Secure transaction logs"),
//             onTap: () {},
//           ),

//           // 7. SECURITY & APP LOCK
//           ExpansionTile(
//             leading: Icon(Icons.security, color: Colors.redAccent),
//             title: Text("Security Center"),
//             children: [
//               ListTile(
//                 title: Text("Apply App Lock"),
//                 trailing: Switch(value: true, onChanged: (v) {}),
//               ),
//               ListTile(title: Text("Encrypt Data Storage")),
//             ],
//           ),

//           // 8. FEEDBACK & SUGGESTIONS (Saves to Firebase)
//           ListTile(
//             leading: Icon(Icons.feedback_outlined),
//             title: Text("Feedback & Suggestions"),
//             onTap: () => _submitFeedback(),
//           ),

//           Divider(),
//           if (currentUser != null)
//             ListTile(
//               leading: Icon(Icons.logout),
//               title: Text("Logout"),
//               onTap: () => FirebaseAuth.instance.signOut(),
//             ),
//         ],
//       ),
//     );
//   }

//   // --- API HANDLERS ---

//   // Call Node.js backend on Port 8080
//   Future<void> _handleInvestment(String asset, double amount) async {
//     try {
//       final response = await http.post(
//         Uri.parse("$backendUrl/invest"),
//         headers: {"Content-Type": "application/json"},
//         body: jsonEncode({
//           "userId": currentUser?.uid,
//           "asset": asset,
//           "amount": amount,
//         }),
//       );
//       if (response.statusCode == 200) {
//         print("Investment record synchronized via API.");
//       }
//     } catch (e) {
//       print("Port 8080 Connection failed: $e");
//     }
//   }

//   // Save Feedback directly to Firebase
//   Future<void> _submitFeedback() async {
//     await FirebaseFirestore.instance.collection('feedback').add({
//       'user': widget.userName,
//       'suggestion': 'User suggested a dark mode theme.',
//       'timestamp': FieldValue.serverTimestamp(),
//     });
//     ScaffoldMessenger.of(
//       context,
//     ).showSnackBar(SnackBar(content: Text("Feedback recorded!")));
//   }

//   void _showExpenseDialog() {
//     // Show a dialog to enter manual expenses here
//   }
// }

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:permission_handler/permission_handler.dart';
import '../screen/profile_screen.dart';
import '../screen/transaction_history.dart';
import '../screen/investment_screen.dart'; // Calling your new Investment Screen

class AppSidebar extends StatefulWidget {
  final String userName;
  AppSidebar({required this.userName});

  @override
  _AppSidebarState createState() => _AppSidebarState();
}

class _AppSidebarState extends State<AppSidebar> {
  User? get currentUser => FirebaseAuth.instance.currentUser;
  bool _isAppLockEnabled = false;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // 1. DYNAMIC PROFILE HEADER
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: Colors.deepPurple),
            onDetailsPressed: currentUser != null
                ? () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ProfileScreen()),
                  )
                : null,
            currentAccountPicture: GestureDetector(
              onTap: currentUser != null
                  ? () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ProfileScreen()),
                    )
                  : null,
              child: CircleAvatar(
                backgroundColor: Colors.white,
                backgroundImage: currentUser?.photoURL != null
                    ? NetworkImage(currentUser!.photoURL!)
                    : null,
                child: currentUser?.photoURL == null
                    ? Text(
                        widget.userName.isNotEmpty
                            ? widget.userName[0].toUpperCase()
                            : "G",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      )
                    : null,
              ),
            ),
            accountName: Text(
              currentUser != null ? widget.userName : "Guest Portal",
            ),
            accountEmail: Text(
              currentUser?.email ?? "Sign in to access features",
            ),
          ),

          // 2. AUTHENTICATION SECTION
          if (currentUser == null) ...[
            ListTile(
              leading: Icon(Icons.login, color: Colors.green),
              title: Text("Login"),
              onTap: () => Navigator.pushNamed(context, '/login'),
            ),
            Divider(),
          ],

          // 3. INVESTMENT OPTIONS (Displays on InvestmentScreen)
          ExpansionTile(
            leading: Icon(Icons.trending_up, color: Colors.blue),
            title: Text("Investment Portal"),
            subtitle: Text("Bitcoin, Crypto, Trade, Mutual"),
            children: [
              _investSurveyOption("Bitcoin"),
              _investSurveyOption("Crypto"),
              _investSurveyOption("Stock Trade"),
              _investSurveyOption("Mutual Funds"),
              ListTile(
                leading: Icon(Icons.visibility, size: 20),
                title: Text("View My Investments"),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => InvestmentScreen()),
                ),
              ),
            ],
          ),

          // 4. MANUAL EXPENSE RECORD (Displays on TransactionHistory)
          ListTile(
            leading: Icon(Icons.add_card, color: Colors.orange),
            title: Text("Record Manual Expense"),
            onTap: currentUser != null
                ? () => _showExpenseDialog()
                : _showAuthError,
          ),

          // 5. TRANSACTION HISTORY
          ListTile(
            leading: Icon(Icons.history, color: Colors.grey),
            title: Text("All Transaction History"),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => TransactionHistory()),
            ),
          ),

          // 6. SECURITY & APP LOCK
          ExpansionTile(
            leading: Icon(Icons.security, color: Colors.redAccent),
            title: Text("Security Center"),
            children: [
              SwitchListTile(
                title: Text("Apply App Lock"),
                value: _isAppLockEnabled,
                onChanged: (bool value) {
                  setState(() => _isAppLockEnabled = value);
                },
              ),
            ],
          ),

          // 7. FEEDBACK & SUGGESTIONS
          ListTile(
            leading: Icon(Icons.feedback_outlined),
            title: Text("Feedback & Suggestions"),
            onTap: currentUser != null
                ? () => _showFeedbackDialog()
                : _showAuthError,
          ),

          // 8. ABOUT US & CONTACT
          AboutListTile(
            icon: Icon(Icons.info_outline),
            applicationName: "Frugal AI",
            applicationVersion: "1.0.0",
            applicationLegalese:
                "Smart financial tracking.\nContact: 9372449350",
            aboutBoxChildren: [Text("Developer Contact: 9372449350")],
          ),

          if (currentUser != null) ...[
            Divider(),
            ListTile(
              leading: Icon(Icons.logout),
              title: Text("Logout"),
              onTap: () => FirebaseAuth.instance.signOut(),
            ),
          ],
        ],
      ),
    );
  }

  // --- FUNCTIONAL HELPERS ---

  Widget _investSurveyOption(String name) {
    return ListTile(
      title: Text(name),
      onTap: currentUser != null
          ? () => _showInvestSurveyDialog(name)
          : _showAuthError,
    );
  }

  void _showInvestSurveyDialog(String brand) {
    TextEditingController amt = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Invest in $brand"),
        content: TextField(
          controller: amt,
          decoration: InputDecoration(labelText: "Amount"),
          keyboardType: TextInputType.number,
        ),
        actions: [
          ElevatedButton(
            onPressed: () async {
              // Tagged as 'Investment' for the Investment Screen
              await FirebaseFirestore.instance.collection('transactions').add({
                'userId': currentUser?.uid,
                'category': brand,
                'amount': amt.text,
                'type': 'Investment',
                'timestamp': FieldValue.serverTimestamp(),
              });
              Navigator.pop(context);
              _showSnackBar("Investment record saved!");
            },
            child: Text("Submit"),
          ),
        ],
      ),
    );
  }

  void _showExpenseDialog() {
    TextEditingController amt = TextEditingController();
    String category = "Food";
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Record Expense"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amt,
              decoration: InputDecoration(labelText: "Amount"),
              keyboardType: TextInputType.number,
            ),
            DropdownButton<String>(
              value: category,
              items: [
                "Food",
                "Bills",
                "Travel",
                "Health",
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setState(() => category = val!),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () async {
              // Tagged as 'Expense' for the Transaction History Screen
              await FirebaseFirestore.instance.collection('transactions').add({
                'userId': currentUser?.uid,
                'amount': amt.text,
                'category': category,
                'type': 'Expense',
                'timestamp': FieldValue.serverTimestamp(),
              });
              Navigator.pop(context);
              _showSnackBar("Expense recorded!");
            },
            child: Text("Save"),
          ),
        ],
      ),
    );
  }

  void _showFeedbackDialog() {
    TextEditingController msg = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Submit Feedback"),
        content: TextField(
          controller: msg,
          decoration: InputDecoration(hintText: "Your suggestion..."),
        ),
        actions: [
          ElevatedButton(
            onPressed: () async {
              await FirebaseFirestore.instance.collection('feedback').add({
                'userName': widget.userName,
                'email': currentUser?.email,
                'message': msg.text,
                'timestamp': FieldValue.serverTimestamp(),
              });
              Navigator.pop(context);
              _showSnackBar("Thank you for your feedback!");
            },
            child: Text("Submit"),
          ),
        ],
      ),
    );
  }

  void _showAuthError() => _showSnackBar("Please Login first!");
  void _showSnackBar(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:permission_handler/permission_handler.dart'; //
// import '../screen/profile_screen.dart'; // Link to your Profile Screen

// class AppSidebar extends StatefulWidget {
//   final String userName;
//   AppSidebar({required this.userName});

//   @override
//   _AppSidebarState createState() => _AppSidebarState();
// }

// class _AppSidebarState extends State<AppSidebar> {
//   // Use localhost:8080 for Chrome connection
//   final String backendUrl = "http://localhost:8080/api";
//   User? get currentUser => FirebaseAuth.instance.currentUser;

//   @override
//   Widget build(BuildContext context) {
//     return Drawer(
//       child: ListView(
//         padding: EdgeInsets.zero,
//         children: [
//           // 1. INITIALIZED PROFILE HEADER (Real-App Interaction)
//           UserAccountsDrawerHeader(
//             decoration: BoxDecoration(color: Colors.deepPurple),
//             onDetailsPressed: () => _navigateToProfile(),
//             currentAccountPicture: GestureDetector(
//               onTap: () => _navigateToProfile(),
//               child: CircleAvatar(
//                 backgroundColor: Colors.white,
//                 // Demand photo from Firebase Storage if it exists
//                 backgroundImage: currentUser?.photoURL != null
//                     ? NetworkImage(currentUser!.photoURL!)
//                     : null,
//                 child: currentUser?.photoURL == null
//                     ? Text(
//                         widget.userName.isNotEmpty
//                             ? widget.userName[0].toUpperCase()
//                             : "U",
//                         style: TextStyle(
//                           fontSize: 24,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.deepPurple,
//                         ),
//                       )
//                     : null,
//               ),
//             ),
//             accountName: Text(
//               currentUser != null ? widget.userName : "Guest Portal",
//             ),
//             accountEmail: Text(currentUser?.email ?? "Tap to setup profile"),
//           ),

//           // 2. INVESTMENT SECTION (Bitcoin, Crypto, Trade, Mutual)
//           ExpansionTile(
//             leading: Icon(Icons.account_balance_wallet, color: Colors.blue),
//             title: Text("Investment Portal"),
//             subtitle: Text("Crypto, Trade, Bitcoin, Mutual"),
//             children: [
//               _investTile("Bitcoin"),
//               _investTile("Crypto"),
//               _investTile("Stock Trade"),
//               _investTile("Mutual Funds"),
//             ],
//           ),

//           // 3. MANUAL EXPENSE RECORD
//           ListTile(
//             leading: Icon(Icons.edit_document, color: Colors.orange),
//             title: Text("Record Manual Expense"),
//             onTap: () => _showExpenseDialog(),
//           ),

//           // 4. TRANSACTION RECORD PORTAL (History)
//           ListTile(
//             leading: Icon(Icons.receipt_long, color: Colors.grey),
//             title: Text("All Transaction History"),
//             onTap: () {
//               // Navigate to your Transaction History Screen
//             },
//           ),

//           // 5. NOTIFICATION PERMISSION (Real-app Initialization)
//           ListTile(
//             leading: Icon(Icons.notifications_active, color: Colors.teal),
//             title: Text("Notification Permission"),
//             onTap: () async {
//               PermissionStatus status = await Permission.notification.request();
//               if (status.isGranted) {
//                 _showSnackBar("Notifications Enabled!");
//               }
//             },
//           ),

//           // 6. SECURITY & APP LOCK
//           ExpansionTile(
//             leading: Icon(Icons.security, color: Colors.redAccent),
//             title: Text("Security Center"),
//             children: [
//               ListTile(
//                 title: Text("Apply App Lock"),
//                 trailing: Switch(value: true, onChanged: (v) {}),
//               ),
//               ListTile(title: Text("Encrypt Transaction Records")),
//             ],
//           ),

//           // 7. FEEDBACK & SUGGESTIONS (Saves to Firebase)
//           ListTile(
//             leading: Icon(Icons.feedback_outlined),
//             title: Text("Feedback & Suggestions"),
//             onTap: () => _showFeedbackDialog(),
//           ),

//           Divider(),
//           if (currentUser != null)
//             ListTile(
//               leading: Icon(Icons.logout),
//               title: Text("Logout"),
//               onTap: () => FirebaseAuth.instance.signOut(),
//             ),
//         ],
//       ),
//     );
//   }

//   // --- FUNCTIONAL HELPERS ---

//   void _navigateToProfile() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) => ProfileScreen()),
//     );
//   }

//   Widget _investTile(String brand) {
//     return ListTile(
//       title: Text(brand),
//       onTap: () async {
//         // Only saves Brand Name to Firebase as requested
//         await FirebaseFirestore.instance.collection('investments').add({
//           'userId': currentUser?.uid,
//           'brandName': brand,
//           'type': 'Invest',
//           'timestamp': FieldValue.serverTimestamp(),
//         });
//         _showSnackBar("Invested in $brand saved to Firebase");
//       },
//     );
//   }

//   void _showFeedbackDialog() {
//     TextEditingController _controller = TextEditingController();
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text("Feedback"),
//         content: TextField(
//           controller: _controller,
//           decoration: InputDecoration(hintText: "Your suggestion..."),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () async {
//               await FirebaseFirestore.instance.collection('feedback').add({
//                 'user': widget.userName,
//                 'message': _controller.text,
//                 'timestamp': FieldValue.serverTimestamp(),
//               });
//               Navigator.pop(context);
//               _showSnackBar("Feedback recorded!");
//             },
//             child: Text("Submit"),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showExpenseDialog() {
//     TextEditingController _amountController = TextEditingController();
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text("New Expense"),
//         content: TextField(
//           controller: _amountController,
//           keyboardType: TextInputType.number,
//           decoration: InputDecoration(hintText: "Enter Amount"),
//         ),
//         actions: [
//           ElevatedButton(
//             onPressed: () async {
//               // Saves to Transactions collection for the History Screen
//               await FirebaseFirestore.instance.collection('transactions').add({
//                 'userId': currentUser?.uid,
//                 'amount': _amountController.text,
//                 'type': 'Expense',
//                 'timestamp': FieldValue.serverTimestamp(),
//               });
//               Navigator.pop(context);
//               _showSnackBar("Expense Recorded!");
//             },
//             child: Text("Save"),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showSnackBar(String msg) {
//     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
//   }
// }
