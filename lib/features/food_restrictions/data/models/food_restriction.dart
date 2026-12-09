enum FoodRestrictionTemplate { peanuts, milk }

class FoodRestriction {
  const FoodRestriction({
    required this.name,
    this.isAllergy = false,
    this.template,
  });

  const FoodRestriction.template(this.template) : name = '', isAllergy = true;

  final String name;
  final bool isAllergy;
  final FoodRestrictionTemplate? template;

  factory FoodRestriction.fromJson(Object? json) {
    if (json is String) {
      return FoodRestriction(name: json);
    }

    if (json is Map<String, dynamic>) {
      final name = json['name'];
      final isAllergy = json['isAllergy'];
      final templateName = json['template'];
      if (name is! String || (isAllergy != null && isAllergy is! bool)) {
        throw const FormatException('Stored food restriction is invalid.');
      }
      final FoodRestrictionTemplate? template = switch (templateName) {
        null => null,
        'peanuts' => FoodRestrictionTemplate.peanuts,
        'milk' => FoodRestrictionTemplate.milk,
        _ => throw const FormatException('Stored food restriction is invalid.'),
      };
      return FoodRestriction(
        name: name,
        isAllergy: isAllergy as bool? ?? false,
        template: template,
      );
    }

    throw const FormatException('Stored food restriction is invalid.');
  }

  Map<String, Object> toJson() => {
    'name': name,
    'isAllergy': isAllergy,
    if (template != null) 'template': template!.name,
  };
}
