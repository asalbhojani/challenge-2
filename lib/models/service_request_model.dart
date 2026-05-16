class ServiceRequest {
  final bool understood;
  final String? serviceType;
  final String? location;
  final String? preferredTime;
  final String? budget;
  final String? urgency;
  final String? language;
  final double confidenceScore;
  final String userFriendlyMessage;
  final String? clarificationNeeded;

  const ServiceRequest({
    required this.understood,
    this.serviceType,
    this.location,
    this.preferredTime,
    this.budget,
    this.urgency,
    this.language,
    required this.confidenceScore,
    required this.userFriendlyMessage,
    this.clarificationNeeded,
  });

  factory ServiceRequest.fromJson(Map<String, dynamic> json) {
    return ServiceRequest(
      understood: json['understood'] as bool? ?? false,
      serviceType: json['serviceType'] as String?,
      location: json['location'] as String?,
      preferredTime: json['preferredTime'] as String?,
      budget: json['budget'] as String?,
      urgency: json['urgency'] as String?,
      language: json['language'] as String?,
      confidenceScore: (json['confidenceScore'] as num?)?.toDouble() ?? 0.5,
      userFriendlyMessage: json['userFriendlyMessage'] as String? ??
          'Something went wrong. Please try again.',
      clarificationNeeded: json['clarificationNeeded'] as String?,
    );
  }

  /// Fallback when Gemini returns unparseable output
  factory ServiceRequest.fallback(String rawMessage) {
    return ServiceRequest(
      understood: false,
      confidenceScore: 0.0,
      userFriendlyMessage: rawMessage.isNotEmpty
          ? rawMessage
          : 'Sorry, I could not understand your request. Please try again.',
    );
  }

  Map<String, dynamic> toJson() => {
        'understood': understood,
        'serviceType': serviceType,
        'location': location,
        'preferredTime': preferredTime,
        'budget': budget,
        'urgency': urgency,
        'language': language,
        'confidenceScore': confidenceScore,
        'userFriendlyMessage': userFriendlyMessage,
        'clarificationNeeded': clarificationNeeded,
      };
}
