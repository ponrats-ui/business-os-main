import 'package:flutter/material.dart';

import '../domain/business_category.dart';
import '../domain/store_template.dart';

class TemplateCatalog {
  const TemplateCatalog();

  List<BusinessCategory> get categories => const [
    BusinessCategory(
      id: 'coffee',
      name: '☕ ร้านกาแฟ',
      description: 'เอสเพรสโซ ลาเต้ ชา และขนมอบเบเกอรี่',
      icon: Icons.local_cafe,
    ),
    BusinessCategory(
      id: 'restaurant',
      name: '🍳 ร้านอาหารตามสั่ง',
      description: 'ข้าวจานเดียว ก๋วยเตี๋ยว อาหารไทยจานด่วน',
      icon: Icons.restaurant,
    ),
    BusinessCategory(
      id: 'street_food',
      name: '🍢 สตรีทฟู้ด',
      description: 'เมนูอาหารริมทาง รวดเร็ว พร้อมท็อปปิ้ง และชำระเงินง่าย',
      icon: Icons.storefront,
    ),
    BusinessCategory(
      id: 'fruit',
      name: '🥭 ร้านผลไม้สด',
      description: 'ผลไม้สด เกรดดี น้ำผลไม้ และของหวานผลไม้',
      icon: Icons.eco,
    ),
    BusinessCategory(
      id: 'meat',
      name: '🥩 ร้านขายเนื้อ/หมู',
      description: 'เนื้อสด หมูสด ซีฟู้ด และสินค้าตามน้ำหนัก',
      icon: Icons.scale,
    ),
    BusinessCategory(
      id: 'vegetable',
      name: '🥦 ร้านผักสด',
      description: 'ผักสด ปรุงอาหารง่าย จัดชุดขายหน้าร้าน',
      icon: Icons.yard,
    ),
    BusinessCategory(
      id: 'grilled_pork',
      name: '🥓 ร้านหมูปิ้ง/หมูกระทะ',
      description: 'หมูปิ้ง หมูย่าง ชุดหมูกระทะ รวมเสิร์ฟได้ทันที',
      icon: Icons.outdoor_grill,
    ),
    BusinessCategory(
      id: 'fried_chicken',
      name: '🍗 ร้านไก่ทอด',
      description: 'ไก่ทอด ชุดของทอด ทานง่ายสำหรับลูกค้าพร้อมส่ง',
      icon: Icons.lunch_dining,
    ),
    BusinessCategory(
      id: 'milk_tea',
      name: '🧋 ร้านชานมไข่มุก',
      description: 'ชานม นมเย็น ชาไทย และเครื่องดื่มเติมท็อปปิ้ง',
      icon: Icons.local_drink,
    ),
    BusinessCategory(
      id: 'dessert',
      name: '🍨 ร้านขนมหวาน',
      description: 'ของหวานไทย ขนมหวานเย็น และของหวานทานเล่น',
      icon: Icons.icecream,
    ),
    BusinessCategory(
      id: 'bakery',
      name: '🥐 ร้านเบเกอรี่',
      description: 'ขนมปัง เค้ก ครัวซองต์ และขนมอบสดใหม่',
      icon: Icons.bakery_dining,
    ),
    BusinessCategory(
      id: 'grocery',
      name: '🛒 ร้านขายของชำ',
      description: 'ของใช้ประจำบ้าน อาหารแห้ง และสินค้าแบบบาร์โค้ด',
      icon: Icons.local_grocery_store,
    ),
    BusinessCategory(
      id: 'ice',
      name: '🍧 ร้านน้ำแข็งใส',
      description: 'น้ำแข็งถุง น้ำแข็งใส และเครื่องดื่มเย็น',
      icon: Icons.ac_unit,
    ),
    BusinessCategory(
      id: 'other',
      name: '🏪 ร้านค้าอื่นๆ',
      description: 'เริ่มต้นใหม่ สร้างร้านค้าของคุณเองจากศูนย์',
      icon: Icons.add_business,
    ),
  ];

  List<StoreTemplate> templatesFor(String categoryId) {
    return _templates
        .where((template) => template.categoryId == categoryId)
        .toList()
      ..add(_emptyTemplate(categoryId));
  }

  StoreTemplate? templateById(String templateId) {
    for (final template in _templates) {
      if (template.id == templateId) {
        return template;
      }
    }
    return null;
  }

  StoreTemplate _emptyTemplate(String categoryId) {
    return StoreTemplate(
      id: 'empty_$categoryId',
      categoryId: categoryId,
      name: 'สร้างร้านเปล่า',
      description: 'เริ่มต้นร้านใหม่ด้วยหมวดหมู่ว่างและเพิ่มสินค้าด้วยตัวเอง',
      categories: const [],
      products: const [],
    );
  }

  static const List<StoreTemplate> _templates = [
    StoreTemplate(
      id: 'coffee_starter',
      categoryId: 'coffee',
      name: 'ชุดเริ่มต้นร้านกาแฟ',
      description: 'เมนูคาเฟ่ร้อนและเย็นยอดนิยม พร้อมขนมอบเบเกอรี่เบาๆ',
      categories: ['กาแฟ', 'ชา', 'เบเกอรี่'],
      products: [
        ProductSeed(
          name: 'เอสเพรสโซ่',
          category: 'กาแฟ',
          unit: 'ถ้วย',
          cost: 18,
          price: 45,
          stock: 80,
          imageKeyword: 'espresso cup',
        ),
        ProductSeed(
          name: 'อเมริกาโน่',
          category: 'กาแฟ',
          unit: 'ถ้วย',
          cost: 20,
          price: 55,
          stock: 80,
          imageKeyword: 'americano coffee',
        ),
        ProductSeed(
          name: 'ลาเต้',
          category: 'กาแฟ',
          unit: 'ถ้วย',
          cost: 28,
          price: 65,
          stock: 60,
          imageKeyword: 'latte glass',
        ),
        ProductSeed(
          name: 'มอคค่า',
          category: 'กาแฟ',
          unit: 'ถ้วย',
          cost: 30,
          price: 70,
          stock: 50,
          imageKeyword: 'mocha coffee',
        ),
        ProductSeed(
          name: 'ชาเขียว',
          category: 'ชา',
          unit: 'ถ้วย',
          cost: 24,
          price: 60,
          stock: 60,
          imageKeyword: 'green tea',
        ),
      ],
    ),
    StoreTemplate(
      id: 'restaurant_thai',
      categoryId: 'restaurant',
      name: 'ร้านอาหารตามสั่ง',
      description: 'เมนูข้าวและก๋วยเตี๋ยวไทย ทำสดจานต่อจานสำหรับลูกค้าด่วน',
      categories: ['ข้าวจานเดียว', 'ก๋วยเตี๋ยว', 'เครื่องดื่ม'],
      products: [
        ProductSeed(
          name: 'ผัดไทย',
          category: 'ก๋วยเตี๋ยว',
          unit: 'จาน',
          cost: 28,
          price: 65,
          stock: 40,
          imageKeyword: 'pad thai',
        ),
        ProductSeed(
          name: 'ข้าวผัดรวมมิตร',
          category: 'ข้าวจานเดียว',
          unit: 'จาน',
          cost: 25,
          price: 60,
          stock: 45,
          imageKeyword: 'fried rice',
        ),
        ProductSeed(
          name: 'ข้าวหมูกรอบ',
          category: 'ข้าวจานเดียว',
          unit: 'จาน',
          cost: 30,
          price: 70,
          stock: 50,
          imageKeyword: 'rice dish',
        ),
      ],
    ),
    StoreTemplate(
      id: 'fruit_daily',
      categoryId: 'fruit',
      name: 'ร้านผลไม้สด',
      description: 'ร้านผลไม้พร้อมเสิร์ฟ ทั้งชิ้นสด หั่น และน้ำผลไม้เย็นๆ',
      categories: ['ผลไม้ทั้งลูก', 'ผลไม้หั่น', 'น้ำผลไม้'],
      products: [
        ProductSeed(
          name: 'แตงโม',
          category: 'ผลไม้ทั้งลูก',
          unit: 'กก.',
          cost: 12,
          price: 25,
          stock: 120,
          imageKeyword: 'watermelon',
        ),
        ProductSeed(
          name: 'ส้ม',
          category: 'ผลไม้ทั้งลูก',
          unit: 'กก.',
          cost: 35,
          price: 60,
          stock: 80,
          imageKeyword: 'orange fruit',
        ),
        ProductSeed(
          name: 'แอปเปิ้ล',
          category: 'ผลไม้ทั้งลูก',
          unit: 'ผล',
          cost: 10,
          price: 18,
          stock: 100,
          imageKeyword: 'apple',
        ),
        ProductSeed(
          name: 'กล้วย',
          category: 'ผลไม้ทั้งลูก',
          unit: 'หวี',
          cost: 18,
          price: 35,
          stock: 45,
          imageKeyword: 'banana',
        ),
      ],
    ),
    StoreTemplate(
      id: 'made-to-order',
      categoryId: 'street_food',
      name: 'ร้านอาหารตามสั่ง & ส้มตำ',
      description: 'เมนูอาหารจานด่วนไทยแท้ ทั้งกะเพรา ข้าวผัด ต้มยำ และส้มตำ',
      categories: ['ข้าว', 'ต้ม', 'ส้มตำ'],
      products: [
        ProductSeed(
          name: 'กะเพราหมูกรอบ',
          category: 'ข้าว',
          unit: 'จาน',
          cost: 35,
          price: 75,
          stock: 50,
          imageKeyword: 'stir fried crispy pork basil',
        ),
        ProductSeed(
          name: 'ข้าวผัดกุ้ง',
          category: 'ข้าว',
          unit: 'จาน',
          cost: 40,
          price: 85,
          stock: 50,
          imageKeyword: 'shrimp fried rice',
        ),
        ProductSeed(
          name: 'ต้มยำกุ้ง',
          category: 'ต้ม',
          unit: 'ชาม',
          cost: 45,
          price: 95,
          stock: 40,
          imageKeyword: 'tom yum soup',
        ),
        ProductSeed(
          name: 'ส้มตำไทย',
          category: 'ส้มตำ',
          unit: 'จาน',
          cost: 25,
          price: 60,
          stock: 60,
          imageKeyword: 'thai papaya salad',
        ),
      ],
    ),
    StoreTemplate(
      id: 'fried-chicken',
      categoryId: 'street_food',
      name: 'ร้านไก่ทอดหาดใหญ่',
      description: 'เมนูไก่ทอดกรอบและของทอดทานเล่น เหมาะสำหรับขายเร็ว',
      categories: ['ไก่ทอด', 'ของทอด', 'ข้าวเหนียว'],
      products: [
        ProductSeed(
          name: 'ไก่ทอดหาดใหญ่',
          category: 'ไก่ทอด',
          unit: 'ชิ้น',
          cost: 30,
          price: 70,
          stock: 80,
          imageKeyword: 'hat yai fried chicken',
        ),
        ProductSeed(
          name: 'น่องไก่กรอบ',
          category: 'ไก่ทอด',
          unit: 'ชิ้น',
          cost: 28,
          price: 65,
          stock: 80,
          imageKeyword: 'crispy chicken drumstick',
        ),
        ProductSeed(
          name: 'เอ็นไก่ทอด',
          category: 'ของทอด',
          unit: 'ชุด',
          cost: 20,
          price: 55,
          stock: 70,
          imageKeyword: 'fried chicken tendon',
        ),
        ProductSeed(
          name: 'ข้าวเหนียว',
          category: 'ข้าวเหนียว',
          unit: 'ห่อ',
          cost: 8,
          price: 25,
          stock: 100,
          imageKeyword: 'sticky rice',
        ),
      ],
    ),
    StoreTemplate(
      id: 'tea-coffee',
      categoryId: 'street_food',
      name: 'ร้านชา/กาแฟ/ชานมไข่มุก',
      description: 'เครื่องดื่มเย็นชื่นใจ ทั้งชาไทย กาแฟโบราณ และชานมไข่มุก',
      categories: ['ชา', 'กาแฟ', 'ชานม'],
      products: [
        ProductSeed(
          name: 'ชาไทยเย็น',
          category: 'ชา',
          unit: 'แก้ว',
          cost: 15,
          price: 45,
          stock: 90,
          imageKeyword: 'thai iced tea',
        ),
        ProductSeed(
          name: 'กาแฟโบราณ',
          category: 'กาแฟ',
          unit: 'แก้ว',
          cost: 18,
          price: 50,
          stock: 80,
          imageKeyword: 'thai old coffee',
        ),
        ProductSeed(
          name: 'ชานมไข่มุก',
          category: 'ชานม',
          unit: 'แก้ว',
          cost: 25,
          price: 70,
          stock: 70,
          imageKeyword: 'bubble milk tea',
        ),
      ],
    ),
    StoreTemplate(
      id: 'noodles',
      categoryId: 'street_food',
      name: 'ร้านก๋วยเตี๋ยว & บะหมี่',
      description: 'น้ำซุปร้อนๆ ก๋วยเตี๋ยวเรือ บะหมี่หมูแดง และเย็นตาโฟ',
      categories: ['ก๋วยเตี๋ยว', 'ต้มยำ', 'บะหมี่'],
      products: [
        ProductSeed(
          name: 'ก๋วยเตี๋ยวเรือ',
          category: 'ก๋วยเตี๋ยว',
          unit: 'ชาม',
          cost: 30,
          price: 75,
          stock: 60,
          imageKeyword: 'boat noodles',
        ),
        ProductSeed(
          name: 'บะหมี่หมูแดง',
          category: 'บะหมี่',
          unit: 'จาน',
          cost: 28,
          price: 70,
          stock: 65,
          imageKeyword: 'red pork egg noodles',
        ),
        ProductSeed(
          name: 'เย็นตาโฟ',
          category: 'ต้มยำ',
          unit: 'ชาม',
          cost: 32,
          price: 80,
          stock: 55,
          imageKeyword: 'yentafo noodle soup',
        ),
      ],
    ),
    StoreTemplate(
      id: 'khao-man-gai',
      categoryId: 'street_food',
      name: 'ร้านข้าวมันไก่ & ข้าวหมูแดง',
      description: 'ข้าวมันไก่ทั้งต้มและทอด พร้อมข้าวหมูแดงหมูกรอบ ขายเร็ว อิ่มง่าย',
      categories: ['ข้าวมันไก่', 'ข้าวหมูแดง'],
      products: [
        ProductSeed(
          name: 'ข้าวมันไก่ต้ม',
          category: 'ข้าวมันไก่',
          unit: 'จาน',
          cost: 35,
          price: 80,
          stock: 55,
          imageKeyword: 'boiled chicken rice',
        ),
        ProductSeed(
          name: 'ข้าวมันไก่ทอด',
          category: 'ข้าวมันไก่',
          unit: 'จาน',
          cost: 38,
          price: 85,
          stock: 55,
          imageKeyword: 'fried chicken rice',
        ),
        ProductSeed(
          name: 'ข้าวหมูแดง',
          category: 'ข้าวหมูแดง',
          unit: 'จาน',
          cost: 40,
          price: 90,
          stock: 50,
          imageKeyword: 'red pork rice',
        ),
      ],
    ),
    StoreTemplate(
      id: 'fruit-dessert',
      categoryId: 'street_food',
      name: 'ร้านผลไม้สด & ขนมหวาน',
      description: 'ของหวานเย็น ผลไม้สด และขนมไทยชื่นใจสำหรับหน้าร้อน',
      categories: ['ผลไม้', 'ขนมหวาน'],
      products: [
        ProductSeed(
          name: 'มะม่วงน้ำปลาหวาน',
          category: 'ผลไม้',
          unit: 'จาน',
          cost: 25,
          price: 60,
          stock: 50,
          imageKeyword: 'mango with sweet sauce',
        ),
        ProductSeed(
          name: 'แตงโมแช่เย็น',
          category: 'ผลไม้',
          unit: 'ชิ้น',
          cost: 18,
          price: 45,
          stock: 75,
          imageKeyword: 'chilled watermelon',
        ),
        ProductSeed(
          name: 'ข้าวเหนียวมะม่วง',
          category: 'ขนมหวาน',
          unit: 'จาน',
          cost: 30,
          price: 85,
          stock: 45,
          imageKeyword: 'mango sticky rice',
        ),
      ],
    ),
  ];
}
