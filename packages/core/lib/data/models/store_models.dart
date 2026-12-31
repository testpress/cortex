import 'paginated_response_dto.dart';
import 'product_custom_form_dto.dart';

String? _extractAppleProductId(Map<String, dynamic> json) {
  final appleIap = json['apple_iap'];
  if (appleIap is Map) {
    final nestedId = appleIap['apple_product_id'] as String?;
    if (nestedId != null && nestedId.isNotEmpty) return nestedId;
  }
  final directId = json['apple_product_id'] as String?;
  return (directId != null && directId.isNotEmpty) ? directId : null;
}

String? _extractAppleIapFormattedPrice(Map<String, dynamic> json) {
  final appleIap = json['apple_iap'];
  if (appleIap is Map) {
    final formatted = appleIap['formatted_price']?.toString().trim();
    if (formatted != null && formatted.isNotEmpty) return formatted;
    final selling = appleIap['selling_price']?.toString().trim();
    if (selling != null && selling.isNotEmpty) {
      final currency = appleIap['currency']?.toString().trim();
      if (currency == null || currency.isEmpty || currency == 'INR') {
        return '₹$selling';
      }
      return '$currency $selling';
    }
  }
  final legacyFormatted = json['apple_formatted_price']?.toString().trim();
  return (legacyFormatted != null && legacyFormatted.isNotEmpty)
      ? legacyFormatted
      : null;
}

Map<String, dynamic>? _appleIapJson({
  String? appleProductId,
  String? appleFormattedPrice,
}) {
  if (appleProductId == null && appleFormattedPrice == null) return null;
  return {
    'apple_product_id': ?appleProductId,
    'formatted_price': ?appleFormattedPrice,
  };
}

bool _hasAppleProductIdInList(dynamic rawList) {
  if (rawList is! List) return false;
  return rawList.any(
    (e) =>
        e is Map &&
        _extractAppleProductId(Map<String, dynamic>.from(e)) != null,
  );
}

/// DTO for product categories — from /api/v2.5/products/categories/.
class ProductCategoryDto {
  final int id;
  final String name;
  final String slug;

  const ProductCategoryDto({
    required this.id,
    required this.name,
    required this.slug,
  });

  factory ProductCategoryDto.fromJson(Map<String, dynamic> json) {
    return ProductCategoryDto(
      id: json['id'] as int,
      name: json['name'] as String,
      slug: json['slug'] as String,
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'slug': slug};
}

/// DTO for pricing tier (sideloaded in v2.4 API).
class PriceDto {
  final int id;
  final String name;
  final String price;
  final int? validity;
  final String? startDate;
  final String? endDate;
  final String? appleProductId;
  final String? appleFormattedPrice;

  const PriceDto({
    required this.id,
    required this.name,
    required this.price,
    this.validity,
    this.startDate,
    this.endDate,
    this.appleProductId,
    this.appleFormattedPrice,
  });

  factory PriceDto.fromJson(Map<String, dynamic> json) {
    return PriceDto(
      id: json['id'] as int,
      name: json['name'] as String,
      price: json['price'] as String,
      validity: json['validity'] as int?,
      startDate: json['start_date'] as String?,
      endDate: json['end_date'] as String?,
      appleProductId: _extractAppleProductId(json),
      appleFormattedPrice: _extractAppleIapFormattedPrice(json),
    );
  }

  Map<String, dynamic> toJson() {
    final appleIap = _appleIapJson(
      appleProductId: appleProductId,
      appleFormattedPrice: appleFormattedPrice,
    );
    return {
      'id': id,
      'name': name,
      'price': price,
      'validity': validity,
      'start_date': startDate,
      'end_date': endDate,
      'apple_iap': ?appleIap,
    };
  }
}

class ProductCourseDto {
  final int id;
  final String title;
  final String slug;
  final String image;
  final int chaptersCount;
  final int contentsCount;
  final int examsCount;
  final int videosCount;
  final int attachmentsCount;
  final int htmlContentsCount;

  const ProductCourseDto({
    required this.id,
    required this.title,
    required this.slug,
    this.image = '',
    this.chaptersCount = 0,
    this.contentsCount = 0,
    this.examsCount = 0,
    this.videosCount = 0,
    this.attachmentsCount = 0,
    this.htmlContentsCount = 0,
  });

  factory ProductCourseDto.fromJson(Map<String, dynamic> json) {
    return ProductCourseDto(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      image: json['image'] as String? ?? '',
      chaptersCount: json['chapters_count'] as int? ?? 0,
      contentsCount: json['contents_count'] as int? ?? 0,
      examsCount: json['exams_count'] as int? ?? 0,
      videosCount: json['videos_count'] as int? ?? 0,
      attachmentsCount: json['attachments_count'] as int? ?? 0,
      htmlContentsCount: json['html_contents_count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'slug': slug,
    'image': image,
    'chapters_count': chaptersCount,
    'contents_count': contentsCount,
    'exams_count': examsCount,
    'videos_count': videosCount,
    'attachments_count': attachmentsCount,
    'html_contents_count': htmlContentsCount,
  };
}

/// DTO for subscription plan durations and pricing in v3.
class PlanDetailDto {
  final int id;
  final int durationInDays;
  final String price;
  final String? strikeThroughPrice;
  final String? appleProductId;
  final String? appleFormattedPrice;

  const PlanDetailDto({
    required this.id,
    required this.durationInDays,
    required this.price,
    this.strikeThroughPrice,
    this.appleProductId,
    this.appleFormattedPrice,
  });

  factory PlanDetailDto.fromJson(Map<String, dynamic> json) {
    return PlanDetailDto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      durationInDays: (json['duration_in_days'] as num?)?.toInt() ?? 0,
      price: json['price']?.toString() ?? '',
      strikeThroughPrice: json['strike_through_price']?.toString(),
      appleProductId: _extractAppleProductId(json),
      appleFormattedPrice: _extractAppleIapFormattedPrice(json),
    );
  }

  Map<String, dynamic> toJson() {
    final appleIap = _appleIapJson(
      appleProductId: appleProductId,
      appleFormattedPrice: appleFormattedPrice,
    );
    return {
      'id': id,
      'duration_in_days': durationInDays,
      'price': price,
      if (strikeThroughPrice != null)
        'strike_through_price': strikeThroughPrice,
      'apple_iap': ?appleIap,
    };
  }
}

class ProductBenefitDto {
  final int id;
  final String name;
  final int order;

  const ProductBenefitDto({
    required this.id,
    required this.name,
    this.order = 0,
  });

  factory ProductBenefitDto.fromJson(Map<String, dynamic> json) {
    return ProductBenefitDto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      order: (json['order'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'order': order};
}

/// DTO for subscription plans in v3.
class SubscriptionPlanDto {
  final int id;
  final int productId;
  final String name;
  final String description;
  final List<int> planDetailIds;
  final List<int> courseIds;
  final List<int> benefitIds;
  final List<PlanDetailDto> planDetails;

  const SubscriptionPlanDto({
    required this.id,
    required this.productId,
    required this.name,
    this.description = '',
    this.planDetailIds = const [],
    this.courseIds = const [],
    this.benefitIds = const [],
    this.planDetails = const [],
  });

  factory SubscriptionPlanDto.fromJson(
    Map<String, dynamic> json, {
    List<PlanDetailDto> parsedDetails = const [],
  }) {
    final detailIds =
        (json['plan_detail_ids'] as List<dynamic>?)
            ?.map((e) => (e as num).toInt())
            .toList() ??
        const [];
    final benefitIds =
        (json['benefit_ids'] as List<dynamic>?)
            ?.map((e) => (e as num).toInt())
            .toList() ??
        const [];
    return SubscriptionPlanDto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      productId: (json['product_id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      planDetailIds: detailIds,
      courseIds:
          (json['course_ids'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [],
      benefitIds: benefitIds,
      planDetails: parsedDetails.isNotEmpty
          ? parsedDetails
          : (json['plan_details'] as List<dynamic>?)
                    ?.whereType<Map<String, dynamic>>()
                    .map((e) => PlanDetailDto.fromJson(e))
                    .toList() ??
                const [],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'product_id': productId,
    'name': name,
    'description': description,
    'plan_detail_ids': planDetailIds,
    'course_ids': courseIds,
    'benefit_ids': benefitIds,
    'plan_details': planDetails.map((d) => d.toJson()).toList(),
  };
}

/// Sorts subscription plans by `id` ascending to match web tier ordering.
List<SubscriptionPlanDto> _sortPlansById(Iterable<SubscriptionPlanDto> plans) =>
    plans.toList()..sort((a, b) => a.id.compareTo(b.id));

/// DTO representing a course taught by a faculty member.
class FacultyTeachingDto {
  final int id;
  final String course;
  final String subject;
  final String videoUrl;

  const FacultyTeachingDto({
    required this.id,
    required this.course,
    this.subject = '',
    this.videoUrl = '',
  });

  factory FacultyTeachingDto.fromJson(Map<String, dynamic> json) {
    return FacultyTeachingDto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      course: json['course'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      videoUrl: json['video_url'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'course': course,
    'subject': subject,
    'video_url': videoUrl,
  };
}

/// DTO representing an instructor/faculty member associated with a product.
class ProductFacultyDto {
  final int id;
  final String name;
  final String initials;
  final String? photo;
  final String shortDescription;
  final String designation;
  final int yearsOfExperience;
  final List<String> highlights;
  final List<String> qualifications;
  final String bio;
  final List<String> subjects;
  final List<String> courses;
  final String? videoUrl;
  final List<FacultyTeachingDto> teaches;

  const ProductFacultyDto({
    required this.id,
    required this.name,
    this.initials = '',
    this.photo,
    this.shortDescription = '',
    this.designation = '',
    this.yearsOfExperience = 0,
    this.highlights = const [],
    this.qualifications = const [],
    this.bio = '',
    this.subjects = const [],
    this.courses = const [],
    this.videoUrl,
    this.teaches = const [],
  });

  bool get hasIntroVideo =>
      (videoUrl != null && videoUrl!.trim().isNotEmpty) ||
      teaches.any((t) => t.videoUrl.trim().isNotEmpty);

  factory ProductFacultyDto.fromJson(Map<String, dynamic> json) {
    return ProductFacultyDto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      initials: json['initials'] as String? ?? '',
      photo: json['photo'] as String?,
      shortDescription: json['short_description'] as String? ?? '',
      designation: json['designation'] as String? ?? '',
      yearsOfExperience: (json['years_of_experience'] as num?)?.toInt() ?? 0,
      highlights:
          (json['highlights'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      qualifications:
          (json['qualifications'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      bio: json['bio'] as String? ?? '',
      subjects:
          (json['subjects'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      courses:
          (json['courses'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      videoUrl: json['video_url'] as String?,
      teaches:
          (json['teaches'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map((e) => FacultyTeachingDto.fromJson(e))
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'initials': initials,
    if (photo != null) 'photo': photo,
    'short_description': shortDescription,
    'designation': designation,
    'years_of_experience': yearsOfExperience,
    'highlights': highlights,
    'qualifications': qualifications,
    'bio': bio,
    'subjects': subjects,
    'courses': courses,
    if (videoUrl != null) 'video_url': videoUrl,
    'teaches': teaches.map((t) => t.toJson()).toList(),
  };
}

/// DTO for Products (Store items) — maps to /api/v3/products/.
class ProductDto {
  final int id;
  final String title;
  final String slug;
  final String descriptionHtml;
  final String shortDescription;
  final String price;
  final List<int> courses;
  final String? image;
  final List<int> planIds;
  final List<SubscriptionPlanDto> plans;
  final String? strikeThroughPrice;
  final String? buyNowText;
  final String? paymentLink;
  final String? category;
  final List<PriceDto> prices;
  final List<ProductCourseDto> coursesDetails;
  final List<ProductFacultyDto> faculty;
  final List<ProductBenefitDto> benefits;
  final bool hasProductSubscriptionPlans;
  final String? appleProductId;
  final String? appleFormattedPrice;
  final bool appleIapEnabled;
  final ProductCustomFormDto? customForm;

  const ProductDto({
    required this.id,
    required this.title,
    required this.slug,
    this.descriptionHtml = '',
    this.shortDescription = '',
    required this.price,
    required this.courses,
    this.image,
    this.planIds = const [],
    this.plans = const [],
    this.strikeThroughPrice,
    this.buyNowText,
    this.paymentLink,
    this.category,
    this.prices = const [],
    this.coursesDetails = const [],
    this.faculty = const [],
    this.benefits = const [],
    this.hasProductSubscriptionPlans = false,
    this.appleProductId,
    this.appleFormattedPrice,
    this.appleIapEnabled = false,
    this.customForm,
  });

  bool get isFree => double.tryParse(price.replaceAll(',', '')) == 0;

  String? get thumbnailUrl => image;

  /// Parsed external payment URI when [paymentLink] is a valid absolute
  /// http/https URL with a non-empty host; otherwise `null`.
  Uri? get externalPaymentUri {
    final trimmed = paymentLink?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;

    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        !uri.isAbsolute ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      return null;
    }
    return uri;
  }

  /// Returns a copy of this product keeping only plans and plan details that
  /// have a non-empty [PlanDetailDto.appleProductId].
  ProductDto withAppleIapPlansOnly() {
    if (plans.isEmpty) return this;
    final filteredPlans = <SubscriptionPlanDto>[];
    for (final plan in plans) {
      final eligibleDetails = plan.planDetails
          .where(
            (d) =>
                d.appleProductId != null && d.appleProductId!.trim().isNotEmpty,
          )
          .toList();
      if (eligibleDetails.isEmpty) continue;
      filteredPlans.add(
        SubscriptionPlanDto(
          id: plan.id,
          productId: plan.productId,
          name: plan.name,
          description: plan.description,
          planDetailIds: eligibleDetails.map((d) => d.id).toList(),
          courseIds: plan.courseIds,
          benefitIds: plan.benefitIds,
          planDetails: eligibleDetails,
        ),
      );
    }
    return ProductDto(
      id: id,
      title: title,
      slug: slug,
      descriptionHtml: descriptionHtml,
      shortDescription: shortDescription,
      price: price,
      courses: courses,
      image: image,
      planIds: filteredPlans.map((p) => p.id).toList(),
      plans: filteredPlans,
      strikeThroughPrice: strikeThroughPrice,
      buyNowText: buyNowText,
      paymentLink: paymentLink,
      category: category,
      prices: prices,
      coursesDetails: coursesDetails,
      faculty: faculty,
      benefits: benefits,
      hasProductSubscriptionPlans: hasProductSubscriptionPlans,
      appleProductId: appleProductId,
      appleFormattedPrice: appleFormattedPrice,
      appleIapEnabled: appleIapEnabled,
      customForm: customForm,
    );
  }

  /// Best available Apple IAP product ID for catalog cards/queries.
  String? get defaultAppleProductId {
    if (appleProductId != null && appleProductId!.isNotEmpty) {
      return appleProductId;
    }
    for (final p in prices) {
      if (p.appleProductId != null && p.appleProductId!.isNotEmpty) {
        return p.appleProductId;
      }
    }
    for (final plan in plans) {
      for (final detail in plan.planDetails) {
        if (detail.appleProductId != null &&
            detail.appleProductId!.isNotEmpty) {
          return detail.appleProductId;
        }
      }
    }
    return null;
  }

  /// Collects all non-empty Apple IAP product IDs on this product.
  Set<String> collectAppleProductIds() {
    return {
      if (appleProductId != null && appleProductId!.isNotEmpty) appleProductId!,
      for (final p in prices)
        if (p.appleProductId != null && p.appleProductId!.isNotEmpty)
          p.appleProductId!,
      for (final plan in plans)
        for (final detail in plan.planDetails)
          if (detail.appleProductId != null &&
              detail.appleProductId!.isNotEmpty)
            detail.appleProductId!,
    };
  }

  /// Best available Apple IAP formatted price for catalog cards/fallback display.
  String? get defaultAppleFormattedPrice {
    if (appleFormattedPrice != null && appleFormattedPrice!.isNotEmpty) {
      return appleFormattedPrice;
    }
    for (final p in prices) {
      if (p.appleFormattedPrice != null && p.appleFormattedPrice!.isNotEmpty) {
        return p.appleFormattedPrice;
      }
    }
    for (final plan in plans) {
      for (final detail in plan.planDetails) {
        if (detail.appleFormattedPrice != null &&
            detail.appleFormattedPrice!.isNotEmpty) {
          return detail.appleFormattedPrice;
        }
      }
    }
    return null;
  }

  factory ProductDto.fromJson(
    Map<String, dynamic> json, {
    List<PriceDto> parsedPrices = const [],
    List<ProductCourseDto> parsedCourses = const [],
    List<SubscriptionPlanDto> parsedPlans = const [],
  }) {
    final resolvedImage = () {
      final rawImages = json['images'] as List<dynamic>?;
      if (rawImages != null && rawImages.isNotEmpty) {
        final first = rawImages.first;
        if (first is Map) {
          final map = Map<String, dynamic>.from(first);
          final url =
              (map['medium'] ?? map['original'] ?? map['small']) as String?;
          if (url != null && url.isNotEmpty) return url;
        }
      }
      if (json['image'] is String && (json['image'] as String).isNotEmpty) {
        return json['image'] as String;
      }
      return null;
    }();

    return ProductDto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      descriptionHtml: json['description_html'] as String? ?? '',
      shortDescription: json['short_description'] as String? ?? '',
      price:
          (json['price'] as String?) ??
          (json['current_price'] as String?) ??
          '',
      courses: () {
        final rawCourses = json['courses'] as List<dynamic>? ?? [];
        return rawCourses
            .map((e) {
              if (e is num) return e.toInt();
              if (e is Map && e['id'] is num) {
                return (e['id'] as num).toInt();
              }
              return -1;
            })
            .where((id) => id != -1)
            .toList();
      }(),
      image: resolvedImage,
      planIds:
          (json['plan_ids'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [],
      plans: () {
        if (parsedPlans.isNotEmpty) return _sortPlansById(parsedPlans);
        final rawPlanDetails =
            (json['plan_details'] as List<dynamic>?)
                ?.whereType<Map<String, dynamic>>()
                .map((e) => PlanDetailDto.fromJson(e))
                .toList() ??
            const <PlanDetailDto>[];
        final parsed =
            (json['plans'] as List<dynamic>?)
                ?.whereType<Map<String, dynamic>>()
                .map((e) {
                  final detailIds =
                      (e['plan_detail_ids'] as List<dynamic>?)
                          ?.map((id) => (id as num).toInt())
                          .toList() ??
                      const <int>[];
                  final details = rawPlanDetails
                      .where((d) => detailIds.contains(d.id))
                      .toList();
                  return SubscriptionPlanDto.fromJson(
                    e,
                    parsedDetails: details,
                  );
                })
                .toList() ??
            const <SubscriptionPlanDto>[];
        return _sortPlansById(parsed);
      }(),
      strikeThroughPrice: json['strike_through_price'] as String?,
      buyNowText: json['buy_now_text'] as String? ?? 'Buy Now',
      paymentLink: json['payment_link'] as String?,
      category: json['category'] is String
          ? json['category'] as String
          : (json['category'] is Map
                ? json['category']['name'] as String?
                : null),
      prices: parsedPrices.isNotEmpty
          ? parsedPrices
          : (json['prices'] as List<dynamic>?)
                    ?.whereType<Map<String, dynamic>>()
                    .map((e) => PriceDto.fromJson(e))
                    .toList() ??
                const [],
      coursesDetails: () {
        if (parsedCourses.isNotEmpty) {
          return parsedCourses;
        }
        final List<ProductCourseDto> details = [];
        if (json['course'] != null && json['course'] is Map) {
          details.add(
            ProductCourseDto.fromJson(
              Map<String, dynamic>.from(json['course'] as Map),
            ),
          );
        }
        if (json['courses'] != null && json['courses'] is List) {
          final coursesList = json['courses'] as List<dynamic>;
          for (final item in coursesList) {
            if (item is Map) {
              details.add(
                ProductCourseDto.fromJson(Map<String, dynamic>.from(item)),
              );
            }
          }
        }
        return details;
      }(),
      faculty:
          (json['faculty'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map((e) => ProductFacultyDto.fromJson(e))
              .toList() ??
          const [],
      benefits:
          (json['benefits'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map((e) => ProductBenefitDto.fromJson(e))
              .toList() ??
          const [],
      hasProductSubscriptionPlans:
          json['has_product_subscription_plans'] as bool? ??
          (json['plans'] as List<dynamic>?)?.isNotEmpty ??
          (json['plan_ids'] as List<dynamic>?)?.isNotEmpty ??
          false,
      appleProductId: _extractAppleProductId(json),
      appleFormattedPrice: _extractAppleIapFormattedPrice(json),
      appleIapEnabled:
          (json['apple_iap_enabled'] as bool?) ??
          (_extractAppleProductId(json) != null ||
              parsedPrices.any((p) => p.appleProductId != null) ||
              parsedPlans.any(
                (p) => p.planDetails.any((d) => d.appleProductId != null),
              ) ||
              _hasAppleProductIdInList(json['prices']) ||
              _hasAppleProductIdInList(json['plan_details'])),
      customForm: ProductCustomFormDto.tryFromJson(json['custom_form']),
    );
  }

  Map<String, dynamic> toJson() {
    final appleIap = _appleIapJson(
      appleProductId: appleProductId,
      appleFormattedPrice: appleFormattedPrice,
    );
    return {
      'id': id,
      'title': title,
      'slug': slug,
      'description_html': descriptionHtml,
      'short_description': shortDescription,
      'price': price,
      'current_price': price,
      'courses': courses,
      'image': image,
      'plan_ids': planIds,
      'plans': plans.map((p) => p.toJson()).toList(),
      'strike_through_price': strikeThroughPrice,
      'buy_now_text': buyNowText,
      'payment_link': paymentLink,
      'category': category,
      'prices': prices.map((p) => p.toJson()).toList(),
      'courses_details': coursesDetails.map((c) => c.toJson()).toList(),
      'faculty': faculty.map((f) => f.toJson()).toList(),
      'benefits': benefits.map((b) => b.toJson()).toList(),
      'has_product_subscription_plans': hasProductSubscriptionPlans,
      'apple_iap_enabled': appleIapEnabled,
      'apple_iap': ?appleIap,
      if (customForm != null) 'custom_form': customForm!.toJson(),
    };
  }
}

/// DTO for an order line item in v3, containing price details and discounts.
class OrderItemDto {
  final int id;
  final String product;
  final String price;
  final String? priceBeforeDiscounts;

  const OrderItemDto({
    required this.id,
    required this.product,
    required this.price,
    this.priceBeforeDiscounts,
  });

  factory OrderItemDto.fromJson(Map<String, dynamic> json) {
    return OrderItemDto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      product: json['product'] as String? ?? '',
      price: json['price']?.toString() ?? '',
      priceBeforeDiscounts: json['price_before_discounts']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'product': product,
    'price': price,
    if (priceBeforeDiscounts != null)
      'price_before_discounts': priceBeforeDiscounts,
  };
}

class OrderDto {
  static const String quoteStatus = 'Quote';

  final int id;
  final String status;
  final String total;
  final String subtotal;
  final String? orderId;
  final String? apiKey;
  final String? productInfo;
  final String? name;
  final String? email;
  final String? phone;
  final String? pgUrl;
  final String? appAccountToken;
  final List<OrderItemDto> orderItems;

  bool get isQuote => id == 0 && status == quoteStatus;

  const OrderDto({
    required this.id,
    required this.status,
    required this.total,
    required this.subtotal,
    this.orderId,
    this.apiKey,
    this.productInfo,
    this.name,
    this.email,
    this.phone,
    this.pgUrl,
    this.appAccountToken,
    this.orderItems = const [],
  });

  factory OrderDto.fromQuote({
    required String productSlug,
    required DiscountQuoteDto quote,
  }) {
    return OrderDto(
      id: 0,
      status: quoteStatus,
      total: quote.total,
      subtotal: quote.originalPrice,
      orderItems: [
        OrderItemDto(
          id: 0,
          product: productSlug,
          price: quote.discountedPrice,
          priceBeforeDiscounts: quote.originalPrice,
        ),
      ],
    );
  }

  factory OrderDto.fromJson(Map<String, dynamic> json) {
    final rawOrderItems = json['order_items'] as List<dynamic>? ?? [];
    final appleIap = json['apple_iap'];
    final nestedToken = appleIap is Map
        ? appleIap['app_account_token'] as String?
        : null;
    return OrderDto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? '',
      total: (json['amount'] ?? json['total'])?.toString() ?? '0.00',
      subtotal: json['subtotal'] as String? ?? '0.00',
      orderId: json['order_id'] as String?,
      apiKey: json['apikey'] as String?,
      productInfo: json['product_info'] as String?,
      name: json['name'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      pgUrl: json['pg_url'] as String?,
      appAccountToken: (nestedToken != null && nestedToken.isNotEmpty)
          ? nestedToken
          : json['app_account_token'] as String?,
      orderItems: rawOrderItems
          .whereType<Map<String, dynamic>>()
          .map((e) => OrderItemDto.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'status': status,
      'total': total,
      'subtotal': subtotal,
      'order_id': orderId,
      'apikey': apiKey,
      'product_info': productInfo,
      'name': name,
      'email': email,
      'phone': phone,
      'pg_url': pgUrl,
      if (appAccountToken != null)
        'apple_iap': {'app_account_token': appAccountToken},
      'order_items': orderItems.map((item) => item.toJson()).toList(),
    };
  }
}

/// Public discount quote response from `/api/v3/orders/discount-quote/`.
class DiscountQuoteDto {
  final String originalPrice;
  final String discountAmount;
  final String discountedPrice;
  final String processingFee;
  final String total;

  const DiscountQuoteDto({
    required this.originalPrice,
    required this.discountAmount,
    required this.discountedPrice,
    required this.processingFee,
    required this.total,
  });

  factory DiscountQuoteDto.fromJson(Map<String, dynamic> json) {
    return DiscountQuoteDto(
      originalPrice: json['original_price']?.toString() ?? '0.00',
      discountAmount: json['discount_amount']?.toString() ?? '0.00',
      discountedPrice: json['discounted_price']?.toString() ?? '0.00',
      processingFee: json['processing_fee']?.toString() ?? '0.00',
      total: json['total']?.toString() ?? '0.00',
    );
  }
}

/// Parses the sideloaded envelope from /api/v3/products/ (and v2.4).
class StoreProductsResponseDto {
  final int count;
  final String? next;
  final String? previous;
  final List<ProductDto> products;

  const StoreProductsResponseDto({
    required this.count,
    this.next,
    this.previous,
    required this.products,
  });

  factory StoreProductsResponseDto.fromJson(Map<String, dynamic> json) {
    final results = (json['results'] is Map)
        ? Map<String, dynamic>.from(json['results'] as Map)
        : <String, dynamic>{};

    // Parse sideloaded prices (v2.4 backward compatibility)
    final pricesRaw = results['prices'] as List<dynamic>? ?? [];
    final allPrices = pricesRaw
        .map((e) => PriceDto.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    // Parse sideloaded plan_details (v3)
    final planDetailsRaw = results['plan_details'] as List<dynamic>? ?? [];
    final allPlanDetails = planDetailsRaw
        .whereType<Map<String, dynamic>>()
        .map((e) => PlanDetailDto.fromJson(e))
        .toList();

    // Parse sideloaded plans (v3) and link their plan_details
    final plansRaw = results['plans'] as List<dynamic>? ?? [];
    final allPlans = plansRaw.whereType<Map<String, dynamic>>().map((e) {
      final detailIds =
          (e['plan_detail_ids'] as List<dynamic>?)
              ?.map((id) => (id as num).toInt())
              .toList() ??
          const <int>[];
      final details = allPlanDetails
          .where((d) => detailIds.contains(d.id))
          .toList();
      return SubscriptionPlanDto.fromJson(e, parsedDetails: details);
    }).toList();

    // Parse sideloaded categories (v3)
    final categoriesRaw = results['categories'] as List<dynamic>? ?? [];
    final categoryMap = <int, String>{};
    for (final cat in categoriesRaw) {
      if (cat is Map && cat['id'] is num && cat['name'] is String) {
        categoryMap[(cat['id'] as num).toInt()] = cat['name'] as String;
      }
    }

    // Parse sideloaded courses
    final coursesRaw = results['courses'] as List<dynamic>? ?? [];
    final allCourses = coursesRaw
        .map(
          (e) => ProductCourseDto.fromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList();

    // Parse products and attach prices, courses, plans, categories
    final productsRaw = results['products'] as List<dynamic>? ?? [];
    final parsedProducts = productsRaw.map((e) {
      final productMap = Map<String, dynamic>.from(e as Map);

      final productPriceIds =
          (productMap['prices'] as List<dynamic>?)
              ?.map((id) => id as int)
              .toList() ??
          [];
      final productPrices = allPrices
          .where((p) => productPriceIds.contains(p.id))
          .toList();

      final productCourseIds =
          (productMap['courses'] as List<dynamic>?)
              ?.map((e) {
                if (e is int) return e;
                if (e is Map && e['id'] is int) {
                  return e['id'] as int;
                }
                return -1;
              })
              .where((id) => id != -1)
              .toList() ??
          [];
      final productCourses = allCourses
          .where((c) => productCourseIds.contains(c.id))
          .toList();

      final productPlanIds =
          (productMap['plan_ids'] as List<dynamic>?)
              ?.map((id) => (id as num).toInt())
              .toList() ??
          [];
      final productPlans = _sortPlansById(
        allPlans.where((p) => productPlanIds.contains(p.id)),
      );

      // Resolve category name from sideloaded categories if not present
      if (productMap['category'] == null && productMap['category_id'] is num) {
        final catId = (productMap['category_id'] as num).toInt();
        if (categoryMap.containsKey(catId)) {
          productMap['category'] = categoryMap[catId];
        }
      }

      return ProductDto.fromJson(
        productMap,
        parsedPrices: productPrices,
        parsedCourses: productCourses,
        parsedPlans: productPlans,
      );
    }).toList();

    return StoreProductsResponseDto(
      count: json['count'] as int? ?? 0,
      next: json['next'] as String?,
      previous: json['previous'] as String?,
      products: parsedProducts,
    );
  }

  PaginatedResponseDto<ProductDto> toPaginatedResponse() {
    return PaginatedResponseDto<ProductDto>(
      count: count,
      next: next,
      previous: previous,
      results: products,
    );
  }
}

class InstallmentDto {
  final int id;
  final int order;
  final String price;
  final bool isPaid;
  final String? paidOn;
  final bool isCurrentInstallment;
  final String? dueDate;

  const InstallmentDto({
    required this.id,
    required this.order,
    required this.price,
    required this.isPaid,
    this.paidOn,
    required this.isCurrentInstallment,
    this.dueDate,
  });

  factory InstallmentDto.fromJson(Map<String, dynamic> json) {
    return InstallmentDto(
      id: json['id'] as int,
      order: json['order'] as int,
      price: json['price'] as String,
      isPaid: json['is_paid'] as bool,
      paidOn: json['paid_on'] as String?,
      isCurrentInstallment: json['is_current_installment'] as bool,
      dueDate: json['due_date'] as String?,
    );
  }
}

class InstallmentPlanDto {
  final int id;
  final String price;
  final int numberOfInstallments;
  final int period;
  final String displayName;
  final List<InstallmentDto> installments;

  const InstallmentPlanDto({
    required this.id,
    required this.price,
    required this.numberOfInstallments,
    required this.period,
    required this.displayName,
    required this.installments,
  });

  factory InstallmentPlanDto.fromJson(Map<String, dynamic> json) {
    return InstallmentPlanDto(
      id: json['id'] as int,
      price: json['price'] as String,
      numberOfInstallments: json['number_of_installments'] as int,
      period: json['period'] as int,
      displayName: json['display_name'] as String,
      installments:
          (json['installments'] as List<dynamic>?)
              ?.map(
                (e) => InstallmentDto.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ),
              )
              .toList() ??
          [],
    );
  }
}

/// DTO for a user's active/ongoing installment plan in v3.
class UserInstallmentPlanDto {
  final int id;
  final int installmentPlanId;
  final int paidInstallmentCount;
  final String nextDueAmount;
  final String status;

  const UserInstallmentPlanDto({
    required this.id,
    required this.installmentPlanId,
    required this.paidInstallmentCount,
    required this.nextDueAmount,
    this.status = 'active',
  });

  // Deny-list so ongoing numeric codes ("3", "4") and legacy "active" are kept.
  static const _nonOngoingStatuses = {
    '1', // PENDING
    '2', // PAID
    '5', // WAIVE_OFF
    'pending',
    'paid',
    'waive_off',
  };

  /// Whether this plan represents an active, partially-paid ongoing plan
  /// rather than an unstarted (`PENDING`), completed (`PAID`), or waived plan.
  bool get isOngoing {
    if (paidInstallmentCount <= 0) return false;
    final normalized = status.trim().toLowerCase();
    return !_nonOngoingStatuses.contains(normalized);
  }

  factory UserInstallmentPlanDto.fromJson(Map<String, dynamic> json) {
    return UserInstallmentPlanDto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      installmentPlanId: (json['installment_plan_id'] as num?)?.toInt() ?? 0,
      paidInstallmentCount:
          (json['paid_installment_count'] as num?)?.toInt() ?? 0,
      nextDueAmount:
          (json['next_due_amount'] ?? json['amount'])?.toString() ?? '0.00',
      status: json['status'] as String? ?? 'active',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'installment_plan_id': installmentPlanId,
    'paid_installment_count': paidInstallmentCount,
    'next_due_amount': nextDueAmount,
    'status': status,
  };
}

class InstallmentPlansResponseDto {
  final List<InstallmentPlanDto> installmentPlans;
  final List<UserInstallmentPlanDto> userInstallmentPlans;

  const InstallmentPlansResponseDto({
    required this.installmentPlans,
    required this.userInstallmentPlans,
  });

  factory InstallmentPlansResponseDto.fromJson(Map<String, dynamic> json) {
    return InstallmentPlansResponseDto(
      installmentPlans:
          (json['installment_plans'] as List<dynamic>?)
              ?.map(
                (e) => InstallmentPlanDto.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ),
              )
              .toList() ??
          [],
      userInstallmentPlans:
          (json['user_installment_plans'] as List<dynamic>?)
              ?.map(
                (e) => UserInstallmentPlanDto.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ),
              )
              .toList() ??
          [],
    );
  }
}

/// Result of restoring/recovering Apple IAP transactions on the backend.
class AppleIapRestoreResultDto {
  final int restoredCount;
  final int alreadyActiveCount;
  final int expiredCount;
  final int rejectedCount;
  final bool hasConflict;
  final String? message;

  const AppleIapRestoreResultDto({
    this.restoredCount = 0,
    this.alreadyActiveCount = 0,
    this.expiredCount = 0,
    this.rejectedCount = 0,
    this.hasConflict = false,
    this.message,
  });

  bool get hasRestored => restoredCount > 0;

  bool get hasAlreadyActive => alreadyActiveCount > 0;

  factory AppleIapRestoreResultDto.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'];
    final hasConflict =
        rawResults is List &&
        rawResults.any(
          (entry) => entry is Map && entry['status'] == 'conflict',
        );
    return AppleIapRestoreResultDto(
      restoredCount:
          (json['recovered_count'] as num?)?.toInt() ??
          (json['restored_count'] as num?)?.toInt() ??
          0,
      alreadyActiveCount:
          (json['already_available_count'] as num?)?.toInt() ??
          (json['already_active_count'] as num?)?.toInt() ??
          0,
      expiredCount: (json['expired_count'] as num?)?.toInt() ?? 0,
      rejectedCount:
          (json['failed_count'] as num?)?.toInt() ??
          (json['rejected_count'] as num?)?.toInt() ??
          0,
      hasConflict: hasConflict,
      message: json['message'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'restored_count': restoredCount,
    'already_active_count': alreadyActiveCount,
    'expired_count': expiredCount,
    'rejected_count': rejectedCount,
    'message': ?message,
  };
}
