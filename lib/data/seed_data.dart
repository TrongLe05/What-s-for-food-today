import '../models/food_models.dart';

class SeedCategorySpec {
  const SeedCategorySpec({
    required this.name,
    required this.emoji,
    required this.colorValue,
    required this.foods,
  });

  final String name;
  final String emoji;
  final int colorValue;
  final List<SeedFoodSpec> foods;
}

class SeedFoodSpec {
  const SeedFoodSpec({
    required this.name,
    required this.mealTimes,
    required this.priceRange,
    this.note = '',
  });

  final String name;
  final List<MealTime> mealTimes;
  final PriceRange priceRange;
  final String note;
}

const List<SeedCategorySpec> kDefaultSeedData = [
  SeedCategorySpec(
    name: 'Món ăn sáng Việt Nam',
    emoji: '🍜',
    colorValue: 0xFFFF6B35,
    foods: [
      SeedFoodSpec(
        name: 'Phở bò tái chín',
        mealTimes: [MealTime.breakfast, MealTime.dinner],
        priceRange: PriceRange.medium,
        note: 'Nước dùng đậm đà, thêm quẩy giòn',
      ),
      SeedFoodSpec(
        name: 'Bánh mì thịt nướng',
        mealTimes: [MealTime.breakfast, MealTime.snack],
        priceRange: PriceRange.budget,
        note: 'Nhanh gọn, pate bơ thơm lừng',
      ),
      SeedFoodSpec(
        name: 'Bún bò Huế',
        mealTimes: [MealTime.breakfast, MealTime.lunch],
        priceRange: PriceRange.medium,
        note: 'Cay nồng vị sả ruốc',
      ),
      SeedFoodSpec(
        name: 'Xôi xéo chả cốm',
        mealTimes: [MealTime.breakfast],
        priceRange: PriceRange.budget,
        note: 'Hành phi giòn rụm, đậu xanh béo bùi',
      ),
      SeedFoodSpec(
        name: 'Hủ tiếu Nam Vang',
        mealTimes: [MealTime.breakfast, MealTime.dinner],
        priceRange: PriceRange.medium,
        note: 'Nước hoặc khô đều ngon',
      ),
      SeedFoodSpec(
        name: 'Bánh cuốn nóng',
        mealTimes: [MealTime.breakfast],
        priceRange: PriceRange.budget,
        note: 'Chả lụa, nước mắm cà cuống',
      ),
      SeedFoodSpec(
        name: 'Cháo sườn quẩy',
        mealTimes: [MealTime.breakfast, MealTime.snack],
        priceRange: PriceRange.budget,
        note: 'Nhẹ bụng, ấm áp',
      ),
      SeedFoodSpec(
        name: 'Bún riêu cua',
        mealTimes: [MealTime.breakfast, MealTime.lunch],
        priceRange: PriceRange.budget,
        note: 'Chua thanh vị giấm bỗng, đậu rán',
      ),
    ],
  ),
  SeedCategorySpec(
    name: 'Đồ ăn nhanh',
    emoji: '🍔',
    colorValue: 0xFFE63946,
    foods: [
      SeedFoodSpec(
        name: 'Gà rán giòn cay',
        mealTimes: [MealTime.lunch, MealTime.dinner, MealTime.snack],
        priceRange: PriceRange.medium,
        note: 'Kèm khoai tây chiên & tương ớt',
      ),
      SeedFoodSpec(
        name: 'Burger bò phô mai',
        mealTimes: [MealTime.lunch, MealTime.dinner],
        priceRange: PriceRange.medium,
        note: 'Phô mai tan chảy béo ngậy',
      ),
      SeedFoodSpec(
        name: 'Pizza hải sản',
        mealTimes: [MealTime.lunch, MealTime.dinner],
        priceRange: PriceRange.premium,
        note: 'Hợp ăn nhóm hoặc tự thưởng cuối tuần',
      ),
      SeedFoodSpec(
        name: 'Hotdog phô mai kéo sợi',
        mealTimes: [MealTime.snack, MealTime.breakfast],
        priceRange: PriceRange.budget,
        note: 'Lớp vỏ giòn tan, sốt mù tạt mật ong',
      ),
      SeedFoodSpec(
        name: 'Gà sốt mật ong tỏi',
        mealTimes: [MealTime.lunch, MealTime.dinner],
        priceRange: PriceRange.medium,
        note: 'Ngọt mặn hài hòa',
      ),
      SeedFoodSpec(
        name: 'Sandwich cá ngừ trứng',
        mealTimes: [MealTime.breakfast, MealTime.snack],
        priceRange: PriceRange.budget,
        note: 'Tiện lợi cho ngày bận rộn',
      ),
    ],
  ),
  SeedCategorySpec(
    name: 'Món trend giới trẻ',
    emoji: '🔥',
    colorValue: 0xFF9B5DE5,
    foods: [
      SeedFoodSpec(
        name: 'Mì cay 7 cấp độ',
        mealTimes: [MealTime.lunch, MealTime.dinner],
        priceRange: PriceRange.medium,
        note: 'Thử thách cấp độ cay cùng hội bạn',
      ),
      SeedFoodSpec(
        name: 'Lẩu Tokbokki phô mai',
        mealTimes: [MealTime.lunch, MealTime.dinner],
        priceRange: PriceRange.premium,
        note: 'Buffet ngập topping Hàn Quốc',
      ),
      SeedFoodSpec(
        name: 'Bánh tráng trộn Tây Ninh',
        mealTimes: [MealTime.snack],
        priceRange: PriceRange.budget,
        note: 'Khô bò, trứng cút, sốt tắc chua cay',
      ),
      SeedFoodSpec(
        name: 'Gà ủ muối hoa tiêu',
        mealTimes: [MealTime.lunch, MealTime.dinner],
        priceRange: PriceRange.medium,
        note: 'Da giòn vàng ươm, chấm muối tiêu chanh',
      ),
      SeedFoodSpec(
        name: 'Mì trộn Indomie trứng lòng đào',
        mealTimes: [MealTime.lunch, MealTime.snack, MealTime.dinner],
        priceRange: PriceRange.budget,
        note: 'Thêm tóp mỡ và xúc xích',
      ),
      SeedFoodSpec(
        name: 'Trà sữa trân châu đường đen',
        mealTimes: [MealTime.snack],
        priceRange: PriceRange.budget,
        note: 'Nạp đường cứu rỗi buổi chiều',
      ),
      SeedFoodSpec(
        name: 'Bánh đồng xu phô mai',
        mealTimes: [MealTime.snack],
        priceRange: PriceRange.budget,
        note: 'Nóng hổi, kéo sợi siêu dài',
      ),
    ],
  ),
  SeedCategorySpec(
    name: 'Cơm & Món chính',
    emoji: '🍛',
    colorValue: 0xFFF4A261,
    foods: [
      SeedFoodSpec(
        name: 'Cơm tấm sườn bì chả',
        mealTimes: [MealTime.breakfast, MealTime.lunch, MealTime.dinner],
        priceRange: PriceRange.medium,
        note: 'Mỡ hành và nước mắm kẹo chuẩn vị',
      ),
      SeedFoodSpec(
        name: 'Cơm gà xối mỡ',
        mealTimes: [MealTime.lunch, MealTime.dinner],
        priceRange: PriceRange.medium,
        note: 'Gà da giòn, cơm đỏ tơi hạt',
      ),
      SeedFoodSpec(
        name: 'Bún chả Hà Nội',
        mealTimes: [MealTime.lunch, MealTime.dinner],
        priceRange: PriceRange.medium,
        note: 'Chả nướng than hoa thơm phức',
      ),
      SeedFoodSpec(
        name: 'Bún đậu mắm tôm',
        mealTimes: [MealTime.lunch, MealTime.dinner],
        priceRange: PriceRange.medium,
        note: 'Đậu rán giòn, chả cốm, nem chua rán',
      ),
      SeedFoodSpec(
        name: 'Cơm rang dưa bò',
        mealTimes: [MealTime.lunch, MealTime.dinner],
        priceRange: PriceRange.budget,
        note: 'Bò mềm, dưa cải chua giòn',
      ),
      SeedFoodSpec(
        name: 'Mì Quảng gà ta',
        mealTimes: [MealTime.breakfast, MealTime.lunch],
        priceRange: PriceRange.medium,
        note: 'Bánh tráng mè nướng & đậu phộng rang',
      ),
      SeedFoodSpec(
        name: 'Cơm niêu cá kho tộ',
        mealTimes: [MealTime.lunch, MealTime.dinner],
        priceRange: PriceRange.premium,
        note: 'Chuẩn vị cơm nhà ấm cúng',
      ),
    ],
  ),
  SeedCategorySpec(
    name: 'Món Hàn - Nhật - Thái',
    emoji: '🍣',
    colorValue: 0xFF00BBF9,
    foods: [
      SeedFoodSpec(
        name: 'Mì Ramen Tonkotsu',
        mealTimes: [MealTime.lunch, MealTime.dinner],
        priceRange: PriceRange.premium,
        note: 'Nước hầm xương béo ngậy, trứng ngâm tương',
      ),
      SeedFoodSpec(
        name: 'Sushi & Sashimi cá hồi',
        mealTimes: [MealTime.lunch, MealTime.dinner],
        priceRange: PriceRange.premium,
        note: 'Tươi mát, thanh đạm',
      ),
      SeedFoodSpec(
        name: 'Thịt nướng BBQ Hàn Quốc',
        mealTimes: [MealTime.dinner],
        priceRange: PriceRange.premium,
        note: 'Ba chỉ nướng cuộn rau xà lách kim chi',
      ),
      SeedFoodSpec(
        name: 'Pad Thái tôm tươi',
        mealTimes: [MealTime.lunch, MealTime.dinner],
        priceRange: PriceRange.medium,
        note: 'Chua ngọt vị me, rắc đậu phộng',
      ),
      SeedFoodSpec(
        name: 'Lẩu Thái Tomyum',
        mealTimes: [MealTime.dinner],
        priceRange: PriceRange.premium,
        note: 'Chua cay đậm vị lá chanh sả',
      ),
      SeedFoodSpec(
        name: 'Cơm trộn Bibimbap',
        mealTimes: [MealTime.lunch, MealTime.dinner],
        priceRange: PriceRange.medium,
        note: 'Đầy đủ rau củ, sốt Gochujang',
      ),
    ],
  ),
  SeedCategorySpec(
    name: 'Ăn vặt & Tráng miệng',
    emoji: '🍡',
    colorValue: 0xFFF15BB5,
    foods: [
      SeedFoodSpec(
        name: 'Nem chua rán',
        mealTimes: [MealTime.snack],
        priceRange: PriceRange.budget,
        note: 'Chấm tương ớt cay tê',
      ),
      SeedFoodSpec(
        name: 'Chè khúc bạch',
        mealTimes: [MealTime.snack],
        priceRange: PriceRange.budget,
        note: 'Thanh mát, hạnh nhân lát thơm bùi',
      ),
      SeedFoodSpec(
        name: 'Ốc hương xào bơ tỏi',
        mealTimes: [MealTime.snack, MealTime.dinner],
        priceRange: PriceRange.medium,
        note: 'Chấm bánh mì cực cuốn',
      ),
      SeedFoodSpec(
        name: 'Cá viên chiên nước mắm',
        mealTimes: [MealTime.snack],
        priceRange: PriceRange.budget,
        note: 'Bơ tỏi hành phi thơm nức mũi',
      ),
      SeedFoodSpec(
        name: 'Kem bơ Đà Lạt',
        mealTimes: [MealTime.snack],
        priceRange: PriceRange.budget,
        note: 'Bơ sáp dẻo mịn kèm kem dừa',
      ),
    ],
  ),
  SeedCategorySpec(
    name: 'Healthy & Eat Clean',
    emoji: '🥗',
    colorValue: 0xFF2A9D8F,
    foods: [
      SeedFoodSpec(
        name: 'Salad ức gà áp chảo',
        mealTimes: [MealTime.lunch, MealTime.dinner],
        priceRange: PriceRange.medium,
        note: 'Sốt mè rang, giàu protein',
      ),
      SeedFoodSpec(
        name: 'Poke Bowl cá hồi',
        mealTimes: [MealTime.lunch, MealTime.dinner],
        priceRange: PriceRange.premium,
        note: 'Gạo lứt, bơ tươi, đậu nành Nhật',
      ),
      SeedFoodSpec(
        name: 'Gỏi cuốn tôm thịt',
        mealTimes: [MealTime.lunch, MealTime.snack, MealTime.dinner],
        priceRange: PriceRange.budget,
        note: 'Ít dầu mỡ, chấm tương đậu phộng',
      ),
      SeedFoodSpec(
        name: 'Bún gạo lứt trộn thịt nạc',
        mealTimes: [MealTime.lunch, MealTime.dinner],
        priceRange: PriceRange.budget,
        note: 'No lâu mà vẫn giữ dáng',
      ),
      SeedFoodSpec(
        name: 'Sữa chua Hy Lạp granola',
        mealTimes: [MealTime.breakfast, MealTime.snack],
        priceRange: PriceRange.budget,
        note: 'Trái cây tươi & mật ong nguyên chất',
      ),
    ],
  ),
];
