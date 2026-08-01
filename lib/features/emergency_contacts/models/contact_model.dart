class ContactModel {
  final String id;
  final String name;
  final String phone;
  final String relation;

  ContactModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.relation,
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
      "phone": phone,
      "relation": relation,
    };
  }

  factory ContactModel.fromMap(Map<String, dynamic> map) {
    return ContactModel(
      id: map["id"] ?? "",
      name: map["name"] ?? "",
      phone: map["phone"] ?? "",
      relation: map["relation"] ?? "",
    );
  }
}