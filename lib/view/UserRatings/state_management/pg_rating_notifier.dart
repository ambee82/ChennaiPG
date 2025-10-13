import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/config/appConfig.dart';
import 'package:who_we/constants/header_constant.dart';
import 'package:who_we/view/UserRatings/model/pg_owner_ratings_model.dart';
import 'package:who_we/view/UserRatings/model/pg_ratings_model.dart';
import 'package:who_we/view/UserRatings/state_management/pg_rating_state.dart';
import 'package:http/http.dart' as http;

class PgRatingNotifier extends StateNotifier<PgRatingState> {
  PgRatingNotifier() : super(const PgRatingState());

  void updateRating(String category, double rawValue) {
    final value = rawValue.clamp(0.0, 5.0);

    switch (category) {
      case 'cleanliness':
        state = state.copyWith(cleanliness: value);
        break;
      case 'food':
        state = state.copyWith(food: value);
        break;
      case 'safety':
        state = state.copyWith(safety: value);
        break;
      case 'amenities':
        state = state.copyWith(amenities: value);
        break;
      case 'ownersBehaviour':
        state = state.copyWith(ownersBehaviour: value);
        break;
      default:
        break;
    }
  }

  void updateReview(String review) {
    state = state.copyWith(review: review);
  }

  Future<String> submitRating(
    int verificationId,
  ) async {
    try {
      state = state.copyWith(isSubmitLoading: true);
      var headers = await HeaderConstant.headers();
      final ratings = [
        state.cleanliness,
        state.food,
        state.safety,
        state.amenities,
        state.ownersBehaviour,
      ];

      final validRatings = ratings.where((r) => r > 0).toList();

      final overall = validRatings.isNotEmpty
          ? validRatings.reduce((a, b) => a + b) / validRatings.length
          : 0.0;
      final response = await http.post(
        Uri.parse('${APIConfig.urlsConfig()}tenantRating'),
        headers: headers,
        body: json.encode({
          "enrollment_id": verificationId,
          "category_id": "",
          "subcategory_id": "",
          "quarter": "",
          "rating": overall,
          "comments": '',
          "reviews": state.review,
          "cleanliness": state.cleanliness,
          "food": state.food,
          "safety": state.safety,
          "amenities": state.amenities,
          "ownersBehaviour": state.ownersBehaviour,
        }),
      );

      if (response.statusCode == 200) {
        await getTenantsRatings();
        return 'success';
      } else {
        final data = json.decode(response.body);
        return data['statuscode'] == 400
            ? 'You already submitted rating!'
            : 'Something went wrong';
      }
    } catch (e) {
      print(e);
      return 'Something went wrong';
    } finally {
      state = state.copyWith(isSubmitLoading: false);
    }
  }


  Future<String> updateRatings(int id, int verificationId) async {
    try {
      state = state.copyWith(isSubmitLoading: true);
      var headers = await HeaderConstant.headers();
      final ratings = [
        state.cleanliness,
        state.food,
        state.safety,
        state.amenities,
        state.ownersBehaviour,
      ];

      final validRatings = ratings.where((r) => r > 0).toList();

      final overall = validRatings.isNotEmpty
          ? validRatings.reduce((a, b) => a + b) / validRatings.length
          : 0.0;
      final response = await http.put(
        Uri.parse('${APIConfig.urlsConfig()}rating/$id'),
        headers: headers,
        body: json.encode({
          "enrollment_id": verificationId,
          "category_id": "",
          "subcategory_id": "",
          "quarter": "",
          "rating": overall,
          "comments": '',
          "reviews": state.review,
          "cleanliness": state.cleanliness,
          "food": state.food,
          "safety": state.safety,
          "amenities": state.amenities,
          "ownersBehaviour": state.ownersBehaviour,
        }),
      );

      if (response.statusCode == 200) {
        await getTenantsRatings();
        return 'success';
      } else {
        final data = json.decode(response.body);
        return data['statuscode'] == 400
            ? 'You already submitted rating!'
            : 'Something went wrong';
      }
    } catch (e) {
      print(e);
      return 'Something went wrong';
    } finally {
      state = state.copyWith(isSubmitLoading: false);
    }
  }

  Future<String> deleteRating(int id) async {
    try {
      state = state.copyWith(isSubmitLoading: true);
      var headers = await HeaderConstant.headers();

      final response = await http.delete(
        Uri.parse('${APIConfig.urlsConfig()}rating/$id'),
        headers: headers,
      );

      if (response.statusCode == 204) {
        removeRating(id);
        return 'success';
      } else {
        return 'Something went wrong';
      }
    } catch (e) {
      print(e);
      return 'Something went wrong';
    } finally {
      state = state.copyWith(isSubmitLoading: false);
    }
  }

  void removeRating(int id) {
    state = state.copyWith(
      tenantRatings:
          state.tenantRatings.where((rating) => rating.id != id).toList(),
    );
  }

  Future<void> getTenantsRatings() async {
    try {
      state = state.copyWith(isLoading: true);
      var headers = await HeaderConstant.headers();
      final response = await http.get(
        Uri.parse('${APIConfig.urlsConfig()}rating'),
        headers: headers,
      );
      print('${APIConfig.urlsConfig()}rating');
      print(response.statusCode);
      print(response.body);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        List<PGRatingModel> pgRatings = [];

        if (data['data'] is Map<String, dynamic> &&
            data['data']['rating_details'] != null &&
            data['data']['rating_details']['ratings'] != null) {
          final ratingsData =
              data['data']['rating_details']['ratings'] as List<dynamic>;

          pgRatings = ratingsData
              .map((item) =>
                  PGRatingModel.fromJson(item as Map<String, dynamic>))
              .toList();
        }

        state = state.copyWith(tenantRatings: pgRatings);
      } else {
        state = state.copyWith(tenantRatings: []);
      }
    } catch (e) {
      print(e);
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> getOwnersRatings() async {
    try {
      state = state.copyWith(isLoading: true);
      var headers = await HeaderConstant.headers();
      final response = await http.get(
        Uri.parse('${APIConfig.urlsConfig()}getOwnerRating'),
        headers: headers,
      );
      print('${APIConfig.urlsConfig()}getOwnerRating');
      print(response.body);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> list = data['data'];

        final pgRatings = list
            .map((item) =>
                PgOwnerRatingsModel.fromJson(item as Map<String, dynamic>))
            .toList();
        state = state.copyWith(ownerRatings: pgRatings);
      } else {
        state = state.copyWith(ownerRatings: []);
      }
    } catch (e) {
      print(e);
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  void reset() {
    state = const PgRatingState();
  }

  void setEditedRating(PGRatingModel rating) {
    state = state.copyWith(
      cleanliness: rating.cleanliness ?? 0.0,
      food: rating.food ?? 0.0,
      safety: rating.safety ?? 0.0,
      amenities: rating.amenities ?? 0.0,
      ownersBehaviour: rating.ownersBehaviour ?? 0.0,
      review: rating.review ?? '',
    );
  }
}
