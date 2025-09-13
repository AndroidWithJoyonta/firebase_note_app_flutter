import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class Noteeditor extends StatefulWidget {
  final String? noteId;
  final Map<String, dynamic>? notedata;

  const Noteeditor({super.key, this.noteId, this.notedata});

  @override
  State<Noteeditor> createState() => _NoteeditorState();
}

class _NoteeditorState extends State<Noteeditor> {
  final titleController = TextEditingController();
  final contentController = TextEditingController();

  CollectionReference<Map<String, dynamic>> _noteRef() {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return FirebaseFirestore.instance.collection('users/$uid/notes');
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    if (widget.notedata != null) {
      titleController.text = widget.notedata!['title'] ?? '';
      contentController.text = widget.notedata!['content'] ?? '';
    }
  }

  Future<void> _saveNote() async {
    try {
      final data = {
        'title': titleController.text,
        'content': contentController.text,
        'timestamp': FieldValue.serverTimestamp(),
      };

      if (widget.noteId == null) {
        await _noteRef().add(data);
      } else {
        await _noteRef().doc(widget.noteId!).update(data);
      }

      Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Save Failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.noteId == null ? 'New Note' : "Edit Note"),
        actions: [IconButton(onPressed: _saveNote, icon: Icon(Icons.save))],
      ),

      body: Padding(padding: EdgeInsetsDirectional.all(16),
      child: Column(
        children: [
          TextField(controller: titleController,
            decoration: InputDecoration(
                hintText: "Title"
            ),),

          SizedBox(height: 10,),
          TextField(controller: contentController,
            maxLines: null,
            enabled: true,
            decoration: InputDecoration(
                hintText: "Content"
            ),)
        ],
      ),),
    );
  }
}
