enum FoodRestrictionTemplate { peanuts, milk }

class FoodRestriction {
  const FoodRestriction({
    required this.name,
    this.id,
    this.isAllergy = false,
    this.template,
  });

  const FoodRestriction.template(this.template)
    : id = null,
      name = '',
      isAllergy = true;

  final String? id;
  final String name;
  final bool isAllergy;
  final FoodRestrictionTemplate? template;

  factory FoodRestriction.fromJson(Object? json) {
    if (json is String) {
      return FoodRestriction(name: json);
    }

    if (json is Map<String, dynamic>) {
      final name = json['name'] ?? json['food'];
      final rawIsAllergy =
          json['isAllergy'] ?? json['is_allergy'] ?? json['allergy_or_not'];
      final isAllergy = switch (rawIsAllergy) {
        null => false,
        true || 1 => true,
        false || 0 => false,
        String value => value.toLowerCase() == 'true' || value == '1',
        _ => null,
      };
      final templateName = json['template'];
      if (name is! String || isAllergy == null) {
        throw const FormatException('Stored food restriction is invalid.');
      }
      final FoodRestrictionTemplate? template = switch (templateName) {
        null => null,
        'peanuts' => FoodRestrictionTemplate.peanuts,
        'milk' => FoodRestrictionTemplate.milk,
        _ => throw const FormatException('Stored food restriction is invalid.'),
      };
      return FoodRestriction(
        id: (json['id'] ?? json['remote_id'])?.toString(),
        name: name,
        isAllergy: isAllergy,
        template: template,
      );
    }

    throw const FormatException('Stored food restriction is invalid.');
  }

  Map<String, Object> toJson() => {
    if (id != null) 'id': id!,
    'name': name,
    'isAllergy': isAllergy,
    if (template != null) 'template': template!.name,
  };
}
