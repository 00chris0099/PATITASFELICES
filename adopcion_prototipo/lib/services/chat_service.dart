
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/message.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<List<Message>> getMessages(String userId, String otherUserId) {

    List<String> ids = [userId, otherUserId];
    ids.sort(); 
    String chatRoomId = ids.join('_'); 

    return _firestore
        .collection('chat_rooms')
        .doc(chatRoomId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Message.fromFirestore(doc)).toList();
    });
  }

  Future<void> sendMessage(String receiverId, String message) async {
    final String currentUserId = _auth.currentUser!.uid;
    final String currentUserEmail = _auth.currentUser!.email!;
    final Timestamp timestamp = Timestamp.now();

 
    List<String> ids = [currentUserId, receiverId];
    ids.sort();
    String chatRoomId = ids.join('_');

    Message newMessage = Message(
      senderId: currentUserId,
      senderEmail: currentUserEmail,
      text: message,
      timestamp: timestamp,
    );

    await _firestore
        .collection('chat_rooms')
        .doc(chatRoomId)
        .collection('messages')
        .add(newMessage.toMap());

    await _firestore
        .collection('chat_rooms')
        .doc(chatRoomId)
        .set({
          'lastMessage': message,
          'lastMessageTime': timestamp,
          'participants': [currentUserId, receiverId],
        }, SetOptions(merge: true));
  }
}