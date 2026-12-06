import 'package:flutter/material.dart';
import 'kit/kit.dart';

/// Rider demo data + state — Developed by Israr
class Trip {
  final String id, rest, restImg, customer, area, time, date;
  final double pay, tip, km;
  final int mins, rating;
  final bool cancelled;
  const Trip(this.id, this.rest, this.restImg, this.customer, this.area, this.time, this.date, this.pay, this.tip, this.km, this.mins, {this.rating = 5, this.cancelled = false});
  double get total => pay + tip;
}

class Quest {
  final String title, sub, img;
  final int done, goal;
  final double reward;
  const Quest(this.title, this.sub, this.img, this.done, this.goal, this.reward);
}

class RNotif {
  final String title, body, time;
  final IconData icon;
  final Color color;
  bool read;
  RNotif(this.title, this.body, this.time, this.icon, this.color, {this.read = false});
}

class Doc {
  final String name, img, hint;
  int state; // 0 missing, 1 uploading, 2 in review, 3 approved
  Doc(this.name, this.img, this.hint, {this.state = 0});
}

const trips = [
  Trip('ZG-48217', 'Burger Lab', Img.dBurger, 'Ali H.', 'Green Avenue', '7:42 PM', 'Today', 6.40, 2.00, 3.2, 21),
  Trip('ZG-48190', 'Royal Biryani House', Img.dBiryani, 'Sara K.', 'Park Street', '6:58 PM', 'Today', 7.10, 3.00, 4.1, 26),
  Trip('ZG-48155', 'Sweet Tooth', Img.dPancakes, 'Omar F.', 'Riverside', '6:12 PM', 'Today', 4.90, 1.00, 1.8, 14, rating: 4),
  Trip('ZG-48102', 'Napoli Fire', Img.dPizza, 'Lena P.', 'Main Blvd', '5:30 PM', 'Today', 5.60, 0.00, 2.6, 18, cancelled: true),
  Trip('ZG-47990', 'Sakura Sushi', Img.dSushi, 'James W.', 'Central Park', '9:14 PM', 'Yesterday', 8.20, 4.00, 5.0, 29),
  Trip('ZG-47961', 'Crispy Cluck', Img.dChicken, 'Mona A.', 'Green Avenue', '8:40 PM', 'Yesterday', 5.20, 1.50, 2.2, 16),
  Trip('ZG-47933', 'Green Bowl', Img.dSalad, 'Chris D.', 'Park Street', '7:55 PM', 'Yesterday', 4.60, 2.00, 1.5, 12),
  Trip('ZG-47900', 'Taco Loco', Img.dTacos, 'Nina R.', 'Riverside', '1:20 PM', 'Yesterday', 6.00, 0.00, 3.4, 22, rating: 4),
];

const quests = [
  Quest('Evening rush', 'Complete 10 trips between 6-10 PM', Img.rwFire, 7, 10, 15),
  Quest('Weekend warrior', 'Complete 25 trips this weekend', Img.rwTrophy, 12, 25, 40),
  Quest('5-star streak', 'Get 15 five-star ratings in a row', Img.rwMedal, 11, 15, 10),
];

class RStore extends ChangeNotifier {
  RStore._();
  static final RStore i = RStore._();

  String name = 'Daniel Rivera';
  String phone = '+1 415 555 0177';
  String vehicle = 'Electric scooter';
  String plate = 'ZG 482';
  bool online = false;
  DateTime? since;
  double balance = 186.40;
  double today = 42.60;
  int tripsToday = 6;
  bool autoAccept = false;
  String nav = 'Zingo Maps';
  int vehicleType = 0;

  final List<Doc> docs = [
    Doc('National ID', Img.docId, 'Front and back of your ID card', state: 3),
    Doc('Driving license', Img.docLicense, 'Valid license for your vehicle', state: 3),
    Doc('Vehicle registration', Img.docReg, 'Registration paper with stamp', state: 2),
    Doc('Profile selfie', Img.docSelfie, 'Clear photo, face visible', state: 3),
  ];

  final List<RNotif> notifs = [
    RNotif('Peak hours are live', 'Earn 1.5x on every trip in Green Avenue until 9 PM.', '5 min ago', Icons.local_fire_department_rounded, Z.orange),
    RNotif('Weekly payout sent', '\$412.80 was transferred to your bank account.', '2 h ago', Icons.account_balance_rounded, Z.green),
    RNotif('Quest almost done', 'Only 3 more trips to unlock your \$15 Evening rush bonus.', '3 h ago', Icons.emoji_events_rounded, Z.yellowDeep),
    RNotif('New compliment', 'Sara K. said: "Super friendly and fast!"', 'Yesterday', Icons.favorite_rounded, Z.red, read: true),
    RNotif('Document approved', 'Your driving license has been verified.', 'Mon', Icons.verified_rounded, Z.blue, read: true),
  ];

  void toggle() {
    online = !online;
    since = online ? DateTime.now() : null;
    notifyListeners();
  }

  void ping() => notifyListeners();
}
