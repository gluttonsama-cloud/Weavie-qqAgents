import '../models/contact.dart';
import '../models/conversation.dart';
import '../models/feed_post.dart';
import 'demo_story.dart';

class DemoData {
  static List<Contact> get contacts => DemoStory.contacts();

  static List<Conversation> getConversations(List<Contact> contacts) {
    return DemoStory.conversations(contacts);
  }

  static List<FeedPost> getFeedPosts(List<Contact> contacts) {
    return DemoStory.feedPosts(contacts);
  }
}
