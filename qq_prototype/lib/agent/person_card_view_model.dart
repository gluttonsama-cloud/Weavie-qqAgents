import '../models/social_memory.dart';

class PersonCardViewModel {
  final String friendId;
  final String displayName;
  final String relationshipLabel;
  final String temperatureLabel;
  final int temperatureValue;
  final String updatedText;
  final String summary;
  final List<String> keywords;
  final Map<String, String> basicInfoItems;
  final List<SocialMemory> memoryHighlights;
  final List<String> smallNotes;
  final String defaultSuggestion;
  final String avatarLetter;
  final String signature;

  PersonCardViewModel({
    required this.friendId,
    required this.displayName,
    required this.relationshipLabel,
    required this.temperatureLabel,
    required this.temperatureValue,
    required this.updatedText,
    required this.summary,
    required this.keywords,
    required this.basicInfoItems,
    required this.memoryHighlights,
    required this.smallNotes,
    required this.defaultSuggestion,
    required this.avatarLetter,
    required this.signature,
  });
}
