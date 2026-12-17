import 'package:flutter_test/flutter_test.dart';
import 'package:core/data/models/store_models.dart';

void main() {
  group('ProductDto.isFree', () {
    ProductDto createProductWithPrice(String price) {
      return ProductDto(
        id: 1,
        title: 'Test Course',
        slug: 'test-course',
        price: price,
        courses: const [],
      );
    }

    test('returns true for genuine zero values', () {
      expect(createProductWithPrice('0').isFree, isTrue);
      expect(createProductWithPrice('0.0').isFree, isTrue);
      expect(createProductWithPrice('0.00').isFree, isTrue);
      expect(createProductWithPrice(' 0.00 ').isFree, isTrue);
    });

    test('returns false for paid prices', () {
      expect(createProductWithPrice('99.00').isFree, isFalse);
      expect(createProductWithPrice('2,500.00').isFree, isFalse);
      expect(createProductWithPrice('0.01').isFree, isFalse);
    });

    test('returns false for unparseable, negative, or empty values', () {
      expect(createProductWithPrice('').isFree, isFalse);
      expect(createProductWithPrice('   ').isFree, isFalse);
      expect(createProductWithPrice('invalid').isFree, isFalse);
      expect(createProductWithPrice('N/A').isFree, isFalse);
      expect(createProductWithPrice('-5').isFree, isFalse);
    });
  });

  group('OrderDto.fromJson', () {
    test('parses full payload successfully', () {
      final json = {
        'id': 2851,
        'status': 'Completed',
        'amount': '1.00',
        'subtotal': '1.00',
        'order_id': 'order_TcGbg41840aK0X',
        'apikey': 'rzp_live_TakS5vVbuY6Zbt',
        'product_info': 'test purchase',
        'name': 'Testuser',
        'email': 'test@example.com',
        'phone': '9999999999',
        'pg_url': 'https://api.razorpay.com/v1/checkout/embedded',
      };

      final order = OrderDto.fromJson(json);
      expect(order.id, 2851);
      expect(order.status, 'Completed');
      expect(order.total, '1.00');
      expect(order.orderId, 'order_TcGbg41840aK0X');
    });

    test('parses minimal refresh status payload without id', () {
      final json = {'status': 'Completed'};

      final order = OrderDto.fromJson(json);
      expect(order.id, 0);
      expect(order.status, 'Completed');
      expect(order.total, '0.00');
      expect(order.orderId, isNull);
    });

    test('parses payload with order_items and price_before_discounts', () {
      final json = {
        'id': 10482,
        'order_id': 'ORD-2026-10482',
        'status': 'Pending',
        'amount': '499.00',
        'subtotal': '999.00',
        'product_info': 'UPSC Prelims Masterclass',
        'order_items': [
          {
            'id': 8921,
            'product': 'upsc-prelims-masterclass',
            'price': '499.00',
            'price_before_discounts': '999.00',
          },
        ],
      };

      final order = OrderDto.fromJson(json);
      expect(order.id, 10482);
      expect(order.status, 'Pending');
      expect(order.total, '499.00');
      expect(order.orderItems, hasLength(1));

      final item = order.orderItems.first;
      expect(item.id, 8921);
      expect(item.product, 'upsc-prelims-masterclass');
      expect(item.price, '499.00');
      expect(item.priceBeforeDiscounts, '999.00');
    });
  });

  group('ProductDto v3 parsing', () {
    test('resolves medium image from v3 images array', () {
      final json = {
        'id': 101,
        'title': 'Test Course',
        'slug': 'test-course',
        'price': '999.00',
        'images': [
          {
            'original': 'https://example.com/orig.png',
            'medium': 'https://example.com/med.png',
            'small': 'https://example.com/sm.png',
          },
        ],
      };

      final product = ProductDto.fromJson(json);
      expect(product.image, 'https://example.com/med.png');
      expect(product.thumbnailUrl, 'https://example.com/med.png');
    });

    test('falls back to original if medium is missing in images array', () {
      final json = {
        'id': 101,
        'title': 'Test Course',
        'slug': 'test-course',
        'price': '999.00',
        'images': [
          {'original': 'https://example.com/orig.png'},
        ],
      };

      final product = ProductDto.fromJson(json);
      expect(product.image, 'https://example.com/orig.png');
    });

    test('parses plans and plan_details in product detail payload', () {
      final json = {
        'id': 101,
        'title': 'Comprehensive Bundle',
        'slug': 'bundle',
        'price': '999.00',
        'plans': [
          {
            'id': 201,
            'product_id': 101,
            'name': 'Standard Access',
            'plan_detail_ids': [301, 302],
          },
        ],
        'plan_details': [
          {
            'id': 301,
            'duration_in_days': 180,
            'price': '599.00',
            'strike_through_price': '799.00',
          },
          {
            'id': 302,
            'duration_in_days': 365,
            'price': '999.00',
            'strike_through_price': '1499.00',
          },
        ],
      };

      final product = ProductDto.fromJson(json);
      expect(product.plans, hasLength(1));
      expect(product.plans.first.id, 201);
      expect(product.plans.first.planDetails, hasLength(2));
      expect(product.plans.first.planDetails[0].durationInDays, 180);
      expect(product.plans.first.planDetails[0].price, '599.00');
      expect(product.plans.first.planDetails[1].durationInDays, 365);
      expect(product.plans.first.planDetails[1].price, '999.00');
    });
  });

  group('UserInstallmentPlanDto', () {
    test('parses active installment plans response', () {
      final json = {
        'installment_plans': [
          {
            'id': 12,
            'price': '1500.00',
            'number_of_installments': 3,
            'period': 30,
            'display_name': '3-Part Plan',
            'installments': [],
          },
        ],
        'user_installment_plans': [
          {
            'id': 1,
            'installment_plan_id': 12,
            'paid_installment_count': 1,
            'next_due_amount': '500.00',
            'status': 'active',
          },
        ],
      };

      final res = InstallmentPlansResponseDto.fromJson(json);
      expect(res.installmentPlans, hasLength(1));
      expect(res.userInstallmentPlans, hasLength(1));

      final active = res.userInstallmentPlans.first;
      expect(active.id, 1);
      expect(active.installmentPlanId, 12);
      expect(active.paidInstallmentCount, 1);
      expect(active.nextDueAmount, '500.00');
      expect(active.status, 'active');
      expect(active.isOngoing, isTrue);
    });

    test(
      'isOngoing distinguishes pending/completed plans from ongoing plans',
      () {
        const pendingZeroPaid = UserInstallmentPlanDto(
          id: 9,
          installmentPlanId: 2,
          paidInstallmentCount: 0,
          nextDueAmount: '1999.00',
          status: '1',
        );
        const pendingEvenWithCount = UserInstallmentPlanDto(
          id: 10,
          installmentPlanId: 2,
          paidInstallmentCount: 1,
          nextDueAmount: '1500.00',
          status: '1',
        );
        const paidPlan = UserInstallmentPlanDto(
          id: 11,
          installmentPlanId: 2,
          paidInstallmentCount: 3,
          nextDueAmount: '0.00',
          status: '2',
        );
        const overduePlan = UserInstallmentPlanDto(
          id: 12,
          installmentPlanId: 2,
          paidInstallmentCount: 1,
          nextDueAmount: '1500.00',
          status: '3',
        );
        const partiallyPaidPlan = UserInstallmentPlanDto(
          id: 13,
          installmentPlanId: 2,
          paidInstallmentCount: 1,
          nextDueAmount: '1500.00',
          status: '4',
        );
        const waivedPlan = UserInstallmentPlanDto(
          id: 14,
          installmentPlanId: 2,
          paidInstallmentCount: 1,
          nextDueAmount: '0.00',
          status: '5',
        );
        const mixedCaseActive = UserInstallmentPlanDto(
          id: 15,
          installmentPlanId: 2,
          paidInstallmentCount: 1,
          nextDueAmount: '500.00',
          status: ' Active ',
        );
        const mixedCasePaid = UserInstallmentPlanDto(
          id: 16,
          installmentPlanId: 2,
          paidInstallmentCount: 3,
          nextDueAmount: '0.00',
          status: ' PAID ',
        );
        const textPending = UserInstallmentPlanDto(
          id: 17,
          installmentPlanId: 2,
          paidInstallmentCount: 1,
          nextDueAmount: '500.00',
          status: 'pending',
        );
        const textWaived = UserInstallmentPlanDto(
          id: 18,
          installmentPlanId: 2,
          paidInstallmentCount: 1,
          nextDueAmount: '0.00',
          status: 'waive_off',
        );

        expect(pendingZeroPaid.isOngoing, isFalse);
        expect(pendingEvenWithCount.isOngoing, isFalse);
        expect(paidPlan.isOngoing, isFalse);
        expect(overduePlan.isOngoing, isTrue);
        expect(partiallyPaidPlan.isOngoing, isTrue);
        expect(waivedPlan.isOngoing, isFalse);
        expect(mixedCaseActive.isOngoing, isTrue);
        expect(mixedCasePaid.isOngoing, isFalse);
        expect(textPending.isOngoing, isFalse);
        expect(textWaived.isOngoing, isFalse);
      },
    );
  });

  group('StoreProductsResponseDto.fromJson v3', () {
    test(
      'parses and resolves sideloaded categories, plans, and plan details',
      () {
        final json = {
          'count': 1,
          'next': null,
          'previous': null,
          'results': {
            'products': [
              {
                'id': 101,
                'title': 'Test Course',
                'slug': 'test-course',
                'price': '999.00',
                'category_id': 4,
                'plan_ids': [201],
                'courses': [501],
              },
            ],
            'categories': [
              {'id': 4, 'name': 'General Studies', 'slug': 'general-studies'},
            ],
            'plans': [
              {
                'id': 201,
                'product_id': 101,
                'name': 'Annual Plan',
                'plan_detail_ids': [301],
              },
            ],
            'plan_details': [
              {'id': 301, 'duration_in_days': 365, 'price': '999.00'},
            ],
            'courses': [
              {'id': 501, 'title': 'Polity', 'slug': 'polity'},
            ],
          },
        };

        final response = StoreProductsResponseDto.fromJson(json);
        expect(response.products, hasLength(1));

        final product = response.products.first;
        expect(product.id, 101);
        expect(product.category, 'General Studies');
        expect(product.plans, hasLength(1));
        expect(product.plans.first.name, 'Annual Plan');
        expect(product.plans.first.planDetails, hasLength(1));
        expect(product.plans.first.planDetails.first.durationInDays, 365);
        expect(product.coursesDetails, hasLength(1));
        expect(product.coursesDetails.first.title, 'Polity');
      },
    );
  });

  group('ProductBenefitDto', () {
    test('parses and serializes properly', () {
      final json = {'id': 12, 'name': 'Live Doubt Sessions', 'order': 3};
      final benefit = ProductBenefitDto.fromJson(json);

      expect(benefit.id, 12);
      expect(benefit.name, 'Live Doubt Sessions');
      expect(benefit.order, 3);
      expect(benefit.toJson(), json);
    });
  });

  group('SubscriptionPlanDto benefit_ids', () {
    test('parses benefit_ids correctly', () {
      final json = {
        'id': 10,
        'product_id': 100,
        'name': 'Pro Plan',
        'description': 'Includes perks',
        'plan_detail_ids': [1],
        'course_ids': [2],
        'benefit_ids': [101, 102],
      };

      final plan = SubscriptionPlanDto.fromJson(json);
      expect(plan.benefitIds, [101, 102]);

      final serialized = plan.toJson();
      expect(serialized['benefit_ids'], [101, 102]);
    });

    test(
      'parses inline plan_details fallback when parsedDetails is omitted',
      () {
        final json = {
          'id': 10,
          'product_id': 100,
          'name': 'Fallback Plan',
          'plan_details': [
            {'id': 1, 'duration_in_days': 30, 'price': '100.00'},
            {'id': 2, 'duration_in_days': 60, 'price': '200.00'},
          ],
        };

        final plan = SubscriptionPlanDto.fromJson(json);
        expect(plan.planDetails, hasLength(2));
        expect(plan.planDetails[0].id, 1);
        expect(plan.planDetails[0].durationInDays, 30);
        expect(plan.planDetails[1].id, 2);
        expect(plan.planDetails[1].durationInDays, 60);
      },
    );

    test('sorts plans by id ascending when parsing ProductDto', () {
      final json = {
        'id': 1,
        'title': 'Test Product',
        'slug': 'test-prod',
        'price': '999.00',
        'courses': [],
        'plans': [
          {'id': 74, 'product_id': 1, 'name': 'Standard Access'},
          {'id': 75, 'product_id': 1, 'name': 'Premium Elite'},
          {'id': 73, 'product_id': 1, 'name': 'Basic Access'},
        ],
      };
      final product = ProductDto.fromJson(json);
      expect(product.plans.map((p) => p.id).toList(), [73, 74, 75]);
      expect(product.plans.map((p) => p.name).toList(), [
        'Basic Access',
        'Standard Access',
        'Premium Elite',
      ]);
    });

    test(
      'StoreProductsResponseDto returns empty plans when plan_ids is empty',
      () {
        final results = {
          'products': [
            {
              'id': 100,
              'title': 'Bundle',
              'slug': 'bundle',
              'price': '500',
              'courses': [],
              'plan_ids': <int>[],
            },
          ],
          'plans': [
            {'id': 73, 'product_id': 100, 'name': 'Plan 73'},
          ],
        };
        final response = StoreProductsResponseDto.fromJson({
          'results': results,
        });
        final product = response.products.first;
        expect(product.plans, isEmpty);
      },
    );

    test('StoreProductsResponseDto sorts product plans by id ascending', () {
      final results = {
        'products': [
          {
            'id': 100,
            'title': 'Bundle',
            'slug': 'bundle',
            'price': '500',
            'courses': [],
            'plan_ids': [74, 75, 73],
          },
        ],
        'plans': [
          {'id': 74, 'product_id': 100, 'name': 'Standard Access'},
          {'id': 75, 'product_id': 100, 'name': 'Premium Elite'},
          {'id': 73, 'product_id': 100, 'name': 'Basic Access'},
        ],
      };
      final response = StoreProductsResponseDto.fromJson({'results': results});
      final product = response.products.first;
      expect(product.plans.map((p) => p.id).toList(), [73, 74, 75]);
      expect(product.plans.map((p) => p.name).toList(), [
        'Basic Access',
        'Standard Access',
        'Premium Elite',
      ]);
    });
  });

  group('ProductDto benefits and subscription plans flag', () {
    test('parses benefits and has_product_subscription_plans', () {
      final json = {
        'id': 1,
        'title': 'Master Course',
        'slug': 'master-course',
        'price': '499.00',
        'courses': [1],
        'has_product_subscription_plans': true,
        'benefits': [
          {'id': 50, 'name': 'Physical Books'},
          {'id': 51, 'name': 'Mock Interviews'},
        ],
      };

      final product = ProductDto.fromJson(json);
      expect(product.hasProductSubscriptionPlans, isTrue);
      expect(product.benefits, hasLength(2));
      expect(product.benefits[0].id, 50);
      expect(product.benefits[0].name, 'Physical Books');

      final serialized = product.toJson();
      expect(serialized['has_product_subscription_plans'], isTrue);
      expect(serialized['benefits'], hasLength(2));
    });

    test(
      'defaults benefits to empty list and infers hasProductSubscriptionPlans',
      () {
        final json = {
          'id': 2,
          'title': 'Simple Course',
          'slug': 'simple-course',
          'price': '0.00',
          'courses': [],
        };

        final product = ProductDto.fromJson(json);
        expect(product.benefits, isEmpty);
        expect(product.hasProductSubscriptionPlans, isFalse);
        expect(product.paymentLink, isNull);
      },
    );
  });

  group('ProductDto payment_link', () {
    test('parses and serializes payment_link', () {
      final json = {
        'id': 10,
        'title': 'WhatsApp Course',
        'slug': 'whatsapp-course',
        'price': '1499.00',
        'courses': [1],
        'payment_link':
            'https://wa.me/918982068851?text=Hi%2C%20I%20am%20interested',
      };

      final product = ProductDto.fromJson(json);
      expect(
        product.paymentLink,
        'https://wa.me/918982068851?text=Hi%2C%20I%20am%20interested',
      );
      expect(
        product.toJson()['payment_link'],
        'https://wa.me/918982068851?text=Hi%2C%20I%20am%20interested',
      );
    });

    test('withAppleIapPlansOnly preserves paymentLink', () {
      final product = ProductDto(
        id: 11,
        title: 'Filtered Course',
        slug: 'filtered-course',
        price: '999.00',
        courses: const [1],
        paymentLink: 'https://wa.me/918982068851',
        plans: const [
          SubscriptionPlanDto(
            id: 1,
            productId: 11,
            name: 'Plan A',
            planDetails: [
              PlanDetailDto(
                id: 101,
                durationInDays: 30,
                price: '999.00',
                appleProductId: 'com.test.plan',
              ),
            ],
          ),
        ],
      );

      final filtered = product.withAppleIapPlansOnly();
      expect(filtered.paymentLink, 'https://wa.me/918982068851');
    });

    test('externalPaymentUri parses trimmed http and https URLs', () {
      const httpsProduct = ProductDto(
        id: 12,
        title: 'Course',
        slug: 'course',
        price: '100.00',
        courses: [],
        paymentLink: '  https://wa.me/918982068851?text=Hello  ',
      );
      const httpProduct = ProductDto(
        id: 13,
        title: 'Course',
        slug: 'course',
        price: '100.00',
        courses: [],
        paymentLink: 'http://example.com/pay',
      );

      expect(
        httpsProduct.externalPaymentUri,
        Uri.parse('https://wa.me/918982068851?text=Hello'),
      );
      expect(
        httpProduct.externalPaymentUri,
        Uri.parse('http://example.com/pay'),
      );
    });

    test('externalPaymentUri returns null for missing or invalid links', () {
      const invalidLinks = <String?>[
        null,
        '',
        '   ',
        '/relative/path',
        'https://',
        'javascript:alert(1)',
        'ftp://example.com/file',
      ];

      for (final link in invalidLinks) {
        final product = ProductDto(
          id: 14,
          title: 'Course',
          slug: 'course',
          price: '100.00',
          courses: const [],
          paymentLink: link,
        );
        expect(product.externalPaymentUri, isNull, reason: 'link=$link');
      }
    });
  });
}
