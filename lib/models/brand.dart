class Brand {
  final int id;
  final String name;
  final String? code;
  final String? address;
  final String? phone;
  final String? email;
  final String? image;
  final String? description;
  final String? lat;
  final String? long;
  final String? url_places;
  final String? logo;
  final String? pdfMenu;
  final String? pdfNewDiningExperience;
  final String? whatsappNumber;
  final String? tripadvisorLink;
  final List<Map<String, dynamic>>? facility;
  final List<Map<String, dynamic>>? gallery;

  Brand({
    required this.id,
    required this.name,
    this.code,
    this.address,
    this.phone,
    this.email,
    this.image,
    this.description,
    this.lat,
    this.long,
    this.url_places,
    this.logo,
    this.pdfMenu,
    this.pdfNewDiningExperience,
    this.whatsappNumber,
    this.tripadvisorLink,
    this.facility,
    this.gallery,
  });

  factory Brand.fromJson(Map<String, dynamic> json) {
    // Safe type conversion for id
    int parseId(dynamic value) {
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }
    
    // Safe parsing for facility list
    List<Map<String, dynamic>>? parseFacility(dynamic value) {
      if (value == null) return null;
      if (value is List) {
        return value.map((item) {
          if (item is Map<String, dynamic>) {
            return item;
          }
          return <String, dynamic>{};
        }).toList();
      }
      return null;
    }
    
    // Safe parsing for gallery list
    List<Map<String, dynamic>>? parseGallery(dynamic value) {
      if (value == null) {
        print('Brand parseGallery - value is null');
        return null;
      }
      if (value is List) {
        final galleryList = value.map((item) {
          if (item is Map<String, dynamic>) {
            // Ensure image field exists and is not empty
            if (item['image'] != null && item['image'].toString().isNotEmpty) {
              return item;
            } else {
              print('Brand parseGallery - item filtered out (no image): $item');
              return null;
            }
          }
          print('Brand parseGallery - item is not Map: $item');
          return null;
        }).where((item) => item != null).cast<Map<String, dynamic>>().toList();
        
        print('Brand parseGallery - parsed ${galleryList.length} gallery items from ${value.length} items');
        return galleryList.isEmpty ? null : galleryList;
      }
      print('Brand parseGallery - value is not List: ${value.runtimeType}');
      return null;
    }
    
    return Brand(
      id: parseId(json['id']),
      name: json['name']?.toString() ?? '',
      code: json['code']?.toString(),
      address: json['address']?.toString(),
      phone: json['phone']?.toString(),
      email: json['email']?.toString(),
      image: json['image']?.toString(),
      description: json['description']?.toString(),
      lat: json['lat']?.toString(),
      long: json['long']?.toString(),
      url_places: json['url_places']?.toString(),
      logo: json['logo']?.toString(),
      pdfMenu: json['pdf_menu']?.toString(),
      pdfNewDiningExperience: json['pdf_new_dining_experience']?.toString(),
      whatsappNumber: json['whatsapp_number']?.toString(),
      tripadvisorLink: json['tripadvisor_link']?.toString(),
      facility: parseFacility(json['facility']),
      gallery: parseGallery(json['gallery']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'address': address,
      'phone': phone,
      'email': email,
      'image': image,
      'description': description,
      'lat': lat,
      'long': long,
      'url_places': url_places,
      'logo': logo,
      'pdf_menu': pdfMenu,
      'pdf_new_dining_experience': pdfNewDiningExperience,
      'whatsapp_number': whatsappNumber,
      'tripadvisor_link': tripadvisorLink,
      'facility': facility,
      'gallery': gallery,
    };
  }
}

