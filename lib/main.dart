import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

// Colors used in the app
const Color mainRed = Color(0xFFD32F2F);
const Color lightRed = Color(0xFFFFEBEE);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomePage(),
    );
  }
}

// HomePage is a StatefulWidget because the chat box opens and closes,
// and the list of messages changes.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Is the floating chat box open?
  bool isChatOpen = false;

  // Reads what the user types in the chat box
  final TextEditingController messageController = TextEditingController();

  // List of messages (only kept while the app is open, no database)
  // isMe = true means the user sent it.
  final List<Map<String, dynamic>> messages = [
    {'text': 'Hello! How can I help you today?', 'isMe': false},
  ];

  // Called when the send button is pressed
  void sendMessage() {
    String text = messageController.text.trim();
    if (text.isEmpty) return; // do nothing if the box is empty

    setState(() {
      messages.add({'text': text, 'isMe': true});
      // Simple automatic reply so it feels like a real chat
      messages.add({'text': 'Thanks for your message!', 'isMe': false});
    });

    messageController.clear(); // empty the text box
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // Side menu that opens when the burger menu is tapped
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Red header at the top of the drawer
            const DrawerHeader(
              decoration: BoxDecoration(color: mainRed),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, color: mainRed, size: 36),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Username',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ],
              ),
            ),

            // Menu items (they only close the drawer)
            ListTile(
              leading: const Icon(Icons.home, color: mainRed),
              title: const Text('Home'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.person, color: mainRed),
              title: const Text('Profile'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.settings, color: mainRed),
              title: const Text('Settings'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          // Stack lets the chat box float on top of the page
          child: Stack(
            fit: StackFit.expand, // Stack fills the whole screen
            children: [
              // TOP ROW: burger menu (left) and user icon (right)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // 1. Burger menu (tap to open the drawer)
                    Builder(
                      builder: (context) => GestureDetector(
                        onTap: () => Scaffold.of(context).openDrawer(),
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: lightRed,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.menu,
                            color: mainRed,
                            size: 30,
                          ),
                        ),
                      ),
                    ),

                    // 3. User icon (profile)
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: mainRed,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  ],
                ),
              ),

              // FLOATING CHAT BOX (only shows when isChatOpen is true)
              if (isChatOpen)
                Positioned(
                  right: 0,
                  bottom: 76, // sits just above the chat button
                  child: chatBox(),
                ),

              // 2. Chat button at the bottom right (tap to open/close chat)
              Positioned(
                right: 0,
                bottom: 0,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      isChatOpen = !isChatOpen;
                    });
                  },
                  child: Container(
                    width: 62,
                    height: 62,
                    decoration: const BoxDecoration(
                      color: mainRed,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x55D32F2F),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    // Shows an X when the chat is open
                    child: Icon(
                      isChatOpen ? Icons.close : Icons.chat_bubble_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // The small floating chat window
  Widget chatBox() {
    return Container(
      width: 300,
      height: 400,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // Red header of the chat box
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color: mainRed,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: const Row(
              children: [
                Icon(Icons.chat_bubble_rounded, color: Colors.white),
                SizedBox(width: 8),
                Text(
                  'Chat',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // Messages area
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                bool isMe = messages[index]['isMe'];
                return Align(
                  // My messages on the right, replies on the left
                  alignment: isMe
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isMe ? mainRed : lightRed,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      messages[index]['text'],
                      style: TextStyle(
                        color: isMe ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Text box and send button
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: messageController,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      filled: true,
                      fillColor: lightRed,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                      ),
                    ),
                    onSubmitted: (value) => sendMessage(),
                  ),
                ),
                const SizedBox(width: 6),
                CircleAvatar(
                  radius: 22,
                  backgroundColor: mainRed,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white, size: 20),
                    onPressed: sendMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
