// Block settings model for the app
class BlockSettings {
  final bool blockReels;
  final bool blockForYou;
  final bool blockChatReels;
  final bool blockYouTube;
  final int maxReelsBeforeBlock; // Number of reels to allow before blocking

  const BlockSettings({
    this.blockReels = true,
    this.blockForYou = true,
    this.blockChatReels = true,
    this.blockYouTube = true,
    this.maxReelsBeforeBlock = 0, // Default: block immediately
  });

  BlockSettings copyWith({
    bool? blockReels,
    bool? blockForYou,
    bool? blockChatReels,
    bool? blockYouTube,
    int? maxReelsBeforeBlock,
  }) {
    return BlockSettings(
      blockReels: blockReels ?? this.blockReels,
      blockForYou: blockForYou ?? this.blockForYou,
      blockChatReels: blockChatReels ?? this.blockChatReels,
      blockYouTube: blockYouTube ?? this.blockYouTube,
      maxReelsBeforeBlock: maxReelsBeforeBlock ?? this.maxReelsBeforeBlock,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'blockReels': blockReels,
      'blockForYou': blockForYou,
      'blockChatReels': blockChatReels,
      'blockYouTube': blockYouTube,
      'maxReelsBeforeBlock': maxReelsBeforeBlock,
    };
  }

  factory BlockSettings.fromMap(Map<String, dynamic> map) {
    return BlockSettings(
      blockReels: map['blockReels'] ?? true,
      blockForYou: map['blockForYou'] ?? true,
      blockChatReels: map['blockChatReels'] ?? true,
      blockYouTube: map['blockYouTube'] ?? true,
      maxReelsBeforeBlock: (map['maxReelsBeforeBlock'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  String toString() {
    return 'BlockSettings(reels: $blockReels, forYou: $blockForYou, chatReels: $blockChatReels, youtube: $blockYouTube, maxReels: $maxReelsBeforeBlock)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BlockSettings &&
        other.blockReels == blockReels &&
        other.blockForYou == blockForYou &&
        other.blockChatReels == blockChatReels &&
        other.blockYouTube == blockYouTube &&
        other.maxReelsBeforeBlock == maxReelsBeforeBlock;
  }

  @override
  int get hashCode {
    return Object.hash(
      blockReels,
      blockForYou,
      blockChatReels,
      blockYouTube,
      maxReelsBeforeBlock,
    );
  }
}