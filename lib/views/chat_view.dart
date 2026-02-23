import 'package:chat_app/constants.dart';
import 'package:chat_app/models/message.dart';
import 'package:chat_app/widgts/chat_buble.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ChatView extends StatelessWidget {
   ChatView({super.key, required this.email});
   final String email;
  TextEditingController controller=TextEditingController();
  FirebaseFirestore firestore = FirebaseFirestore.instance;
  CollectionReference messages = FirebaseFirestore.instance.collection(kMessagesCollection);
final ScrollController _controller = ScrollController();
  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_controller.hasClients) {
        _controller.animateTo(
          _controller.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>
    (stream: messages.orderBy('createdAt',descending: true).snapshots(),
     builder: (context,snapshot){

      if(snapshot.hasData)
      {
       
        List<Message> messageList=[];
        for(int i=0;i<snapshot.data!.docs.length;i++)
        {
            messageList.add(Message.fromjson(snapshot.data!.docs[i]));
        }
            return Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              backgroundColor: kPrimaryColor,
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset('assets/images/scholar.png', height: 60),
                  Text(
                    'Chat',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
              centerTitle: true,
            ),
            body: Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    controller: _controller,
                    reverse: true,
                    itemCount: messageList.length,
                    itemBuilder: (BuildContext context, int index) {
                      return messageList[index].id==email? ChatBuble(message: messageList[index],):ChatBubleForFriend(message: messageList[index]);
                    },
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    controller: controller,
                    onSubmitted: (value) {
                      messages.add({
                        'message': value,
                        'createdAt':DateTime.now(),
                        'id':email});
                      controller.clear();
                    },
                    decoration: InputDecoration(
                      hintText: 'Send Message',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: kPrimaryColor),
                      ),
                      suffixIcon: Icon(Icons.send, color: kPrimaryColor),
                    ),
                  ),
                ),
              ],
            ),
          );
 
      }
      else{
        return Text('Loading.....');
      }
    });
  }
}


