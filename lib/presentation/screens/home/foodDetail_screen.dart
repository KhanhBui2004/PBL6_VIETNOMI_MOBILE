import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pbl6_vietnomi_mobile/core/constants/app_colors.dart';
import 'package:pbl6_vietnomi_mobile/data/models/comment_model.dart';
import 'package:pbl6_vietnomi_mobile/data/models/foodDetail_model.dart';
import 'package:pbl6_vietnomi_mobile/data/models/ingredient_model.dart';
import 'package:pbl6_vietnomi_mobile/data/models/user_model.dart';
import 'package:pbl6_vietnomi_mobile/data/services/food/comment_service.dart';
import 'package:pbl6_vietnomi_mobile/data/services/food/detail_service.dart';
import 'package:pbl6_vietnomi_mobile/data/services/food/ingredient_service.dart';
import 'package:pbl6_vietnomi_mobile/data/services/food/rating_service.dart';
import 'package:pbl6_vietnomi_mobile/presentation/routes/app_routes.dart';
import 'package:pbl6_vietnomi_mobile/presentation/screens/home/widgets/buildPagination.dart';
import 'package:pbl6_vietnomi_mobile/presentation/screens/home/widgets/commentItem.dart';
import 'package:pbl6_vietnomi_mobile/utils/helper.dart';

final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

class FoodDetailScreen extends StatefulWidget {
  final String foodId;
  // final int userId;

  const FoodDetailScreen({super.key, required this.foodId});

  @override
  State<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends State<FoodDetailScreen> {
  final FoodDetailService _foodDetailService = FoodDetailService();
  final RatingService _ratingService = RatingService();
  final CommentService _commentService = CommentService();
  final IngredientService _tagService = IngredientService();

  List<Tag> _tags = [];
  bool _isTagLoading = true;

  Detail? _foodDetail;
  String? _userId;
  bool _isUserLoading = true;
  bool _isFoodLoading = true;
  int? _userRating;
  int? _rateId;
  double? _averRating;
  List<Comment> _comments = [];
  int _currentPage = 1;
  int _totalPages = 1;

  final TextEditingController _commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadFoodDetail();
    _loadUser();
    _getRating();
    _loadComments(page: 1);
    _getAverRating();
    _loadTags();
  }

  Future<void> _loadUser() async {
    final userJson = await _secureStorage.read(key: "user");
    if (userJson != null) {
      final user = User.fromJson(jsonDecode(userJson));
      setState(() {
        _userId = user.id;
        _isUserLoading = false;
      });
    } else {
      setState(() => _isUserLoading = false);
    }

    // 👉 gọi luôn sau khi có userId
    await _getRating();
  }

  Future<void> _loadFoodDetail() async {
    try {
      final detail = await _foodDetailService.getFoodDetail(widget.foodId);
      setState(() {
        _foodDetail = detail;
        _isFoodLoading = false;
      });
    } catch (e) {
      print("Error loading food detail: $e");
      setState(() => _isFoodLoading = false);
    }
  }

  Future<void> _submitRating(double rate) async {
    if (_userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Bạn cần đăng nhập để đánh giá")),
      );
      return;
    }

    try {
      final result = await _ratingService.postRate(
        int.parse(_userId!), // ép kiểu string -> int
        int.parse(widget.foodId),
        rate.toInt(), // API của bạn dùng int
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? "post rating thành công")),
      );
      await _getRating();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Lỗi khi post rating: $e")));
    }
  }

  Future<void> _getRating() async {
    if (_userId == null) return;

    try {
      final result = await _ratingService.getRating(
        int.parse(_userId!),
        int.parse(widget.foodId),
      );

      setState(() {
        _userRating = result['rating'] as int?;
        _rateId = result['rateId'] as int?;
      });
    } catch (e) {
      print("Error get Rating $e");
    }
  }

  Future<void> _patchRating(double rate) async {
    if (_userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Bạn cần đăng nhập để đánh giá")),
      );
      return;
    }

    try {
      final result = await _ratingService.patchRate(
        int.parse(_userId!), // ép kiểu string -> int
        int.parse(widget.foodId),
        rate.toInt(),
        _rateId!,
        // API của bạn dùng int
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? "Cập nhật rating thành công"),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Lỗi khi cập nhật rating: $e")));
    }
  }

  Future<void> _getAverRating() async {
    try {
      final result = await _ratingService.getAverRating(
        // int.parse(_userId!),
        int.parse(widget.foodId),
      );

      setState(() {
        _averRating = result;
      });
    } catch (e) {
      print("Error get Rating $e");
    }
  }

  Future<void> _loadTags() async {
    try {
      final tags = await _tagService.getTagsByFoodId(widget.foodId);
      setState(() {
        _tags = tags;
        _isTagLoading = false;
      });
    } catch (e) {
      debugPrint("Error loading tags: $e");
      setState(() => _isTagLoading = false);
    }
  }

  Future<void> _addComment(String content) async {
    if (_userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Bạn cần đăng nhập để đánh giá")),
      );
      return;
    }
    try {
      final result = await _commentService.postComment(
        int.parse(_userId!), // ép kiểu string -> int
        int.parse(widget.foodId),
        content, // API của bạn dùng int
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? "Đánh giá thành công")),
      );
      _commentController.clear();

      // 🔥 gọi lại API để refresh danh sách
      await _loadComments(page: 1);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Lỗi khi đánh giá: $e")));
    }
  }

  Future<void> _loadComments({int page = 1}) async {
    try {
      final result = await _commentService.getFoodComment(
        foodId: int.parse(widget.foodId),
        page: page,
        limit: 10,
      );

      setState(() {
        _comments = result['comments'] as List<Comment>;
        _totalPages = result['totalPages'] as int;
        _currentPage = page;
      });
    } catch (e) {
      print("Error loading comments: $e");
    }
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isFoodLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_foodDetail == null) {
      return const Scaffold(body: Center(child: Text("Không tìm thấy món ăn")));
    }

    final food = _foodDetail!;

    return Scaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                Stack(
                  children: [
                    SizedBox(
                      height: Helper.getScreenHeight(context) * 0.5,
                      width: Helper.getScreenWidth(context),
                      child: Image.network(food.imgUrl, fit: BoxFit.cover),
                    ),
                    Container(
                      height: Helper.getScreenHeight(context) * 0.5,
                      width: Helper.getScreenWidth(context),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0.0, 0.4],
                          colors: [
                            Colors.black.withOpacity(0.9),
                            Colors.black.withOpacity(0.0),
                          ],
                        ),
                      ),
                    ),
                    SafeArea(
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20.0,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                GestureDetector(
                                  onTap: () => Navigator.of(context).pop(),
                                  child: const Icon(
                                    Icons.arrow_back_ios_rounded,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: Helper.getScreenHeight(context) * 0.35,
                          ),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 30),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(40),
                                topRight: Radius.circular(40),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                /// tên món ăn
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  child: Text(
                                    food.dishName,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.headlineMedium,
                                  ),
                                ),
                                const SizedBox(height: 6),

                                // Rating
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      _averRating == null
                                          ? "0"
                                          : _averRating.toString(),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.orange,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    RatingBar.builder(
                                      initialRating: (_userRating ?? 0)
                                          .toDouble(),
                                      minRating: 1,
                                      direction: Axis.horizontal,
                                      allowHalfRating: false,
                                      itemCount: 5,
                                      itemSize: 22,
                                      itemBuilder: (context, _) => const Icon(
                                        Icons.star,
                                        color: Colors.amber,
                                      ),
                                      onRatingUpdate: (rating) async {
                                        if (_userRating == null) {
                                          await _submitRating(rating);
                                          await _getRating();
                                        } else {
                                          await _patchRating(rating);
                                        }
                                        setState(() {
                                          _userRating = rating
                                              .toInt(); // cập nhật lại local
                                          _getAverRating();
                                        });
                                      },
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 10,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Dinh dưỡng",
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge
                                            ?.copyWith(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      const SizedBox(height: 10),

                                      // Row 1: Calories
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          Text(
                                            "${food.calo} kcal",
                                            style: TextStyle(
                                              fontSize: 16,
                                              color: AppColors.orange,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),

                                      // Row 2: Protein & Fat
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            "Chất đạm: ${food.protein} g",
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          Text(
                                            "Chất béo: ${food.fat} g",
                                            style: const TextStyle(
                                              fontSize: 16,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),

                                      // Row 3: Fiber & Sugar
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            "Chất xơ: ${food.fiber} g",
                                            style: const TextStyle(
                                              fontSize: 16,
                                            ),
                                          ),
                                          Text(
                                            "Đường: ${food.sugar} g",
                                            style: const TextStyle(
                                              fontSize: 16,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 5),

                                /// type
                                _buildSectionTitle("Loại"),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  child: Text(food.type),
                                ),

                                /// serving size
                                _buildSectionTitle("Khẩu phần"),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  child: Text(food.servingSize),
                                ),

                                /// cooking time
                                _buildSectionTitle("Thời gian nấu"),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  child: Text("${food.cookingTime} phút"),
                                ),

                                /// mô tả
                                _buildSectionTitle("Mô tả"),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 10,
                                  ),
                                  child: Text(food.description),
                                ),

                                /// nguyên liệu
                                _buildSectionTitle("Nguyên liệu"),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 10,
                                  ),
                                  child: Text(food.ingredients),
                                ),

                                /// cooking method
                                _buildSectionTitle("Công thức"),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 10,
                                  ),
                                  child: Text(food.cookingMethod),
                                ),

                                _buildSectionTitle("Nhãn"),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 10,
                                  ),
                                  child: _isTagLoading
                                      ? const Center(
                                          child: CircularProgressIndicator(),
                                        )
                                      : _tags.isEmpty
                                      ? const Text("Không có nhãn")
                                      : Wrap(
                                          spacing: 8,
                                          runSpacing: 6,
                                          children: _tags.map((tag) {
                                            return GestureDetector(
                                              onTap: () {
                                                // 👉 Có thể điều hướng đến danh sách món có tag này
                                                Navigator.pushNamed(
                                                  context,
                                                  AppRoutes.foodsoftag,
                                                  arguments: {
                                                    'id': tag.id,
                                                    'name': tag.name,
                                                  },
                                                );
                                              },
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                      vertical: 6,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: Colors.orange
                                                      .withOpacity(0.1),
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                  border: Border.all(
                                                    color: AppColors.orange,
                                                  ),
                                                ),
                                                child: Text(
                                                  tag.name,
                                                  style: const TextStyle(
                                                    color: AppColors.orange,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                ),

                                /// comments
                                _buildSectionTitle("Bình luận"),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  child: Column(
                                    children: [
                                      // danh sách comment
                                      if (_comments.isEmpty)
                                        const Text("Chưa có bình luận")
                                      else
                                        ListView.builder(
                                          shrinkWrap: true,
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          itemCount: _comments.length,
                                          itemBuilder: (context, index) =>
                                              CommentItemWidget(
                                                comment: _comments[index],
                                                currentUserId: _userId,
                                              ),
                                        ),
                                      const SizedBox(height: 10),
                                      if (_totalPages > 1)
                                        PaginationWidget(
                                          currentPage: _currentPage,
                                          totalPages: _totalPages,
                                          onPageChanged: (page) {
                                            _loadComments(page: page);
                                          },
                                        ),
                                      const SizedBox(height: 10),
                                      // ô nhập comment
                                      Row(
                                        children: [
                                          Expanded(
                                            child: TextField(
                                              controller: _commentController,
                                              decoration: InputDecoration(
                                                hintText: "Viết bình luận...",
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                contentPadding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                      vertical: 8,
                                                    ),
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.send,
                                              color: AppColors.orange,
                                            ),
                                            onPressed: () async {
                                              final content = _commentController
                                                  .text
                                                  .trim();
                                              if (content.isEmpty) {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                      "Vui lòng nhập bình luận",
                                                    ),
                                                  ),
                                                );
                                                return;
                                              }
                                              await _addComment(content);
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 20),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
