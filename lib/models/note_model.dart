class Note {
  final String id;
  final String subject;
  final String topic;
  final String uploaderEmail; // Verification: Only @pcu.edu.in students
  final String fileUrl; // The link to the actual PDF/Image
  final String type; // 'Notes' or 'PYQ'

  Note({
    required this.id,
    required this.subject,
    required this.topic,
    required this.uploaderEmail,
    required this.fileUrl,
    required this.type,
  });

  // Converts Firebase data into a Note object for the UI
  factory Note.fromFirestore(Map<String, dynamic> data, String id) {
    return Note(
      id: id,
      subject: data['subject'] ?? '',
      topic: data['topic'] ?? '',
      uploaderEmail: data['uploaderEmail'] ?? '',
      fileUrl: data['fileUrl'] ?? '',
      type: data['type'] ?? 'Notes',
    );
  }
}