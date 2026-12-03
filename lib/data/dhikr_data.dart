import '../models/dhikr.dart';

const List<Dhikr> kDhikrList = [
  Dhikr(
    id: 1,
    nameTr: 'Sübhanallah', nameEn: 'Subhanallah', nameAr: 'سبحان الله',
    arabicText: 'سُبْحَانَ اللَّهِ',
    meaningTr: "Allah'ı tüm eksikliklerden tenzih ederim",
    meaningEn: 'Glory be to Allah',
    targetCount: 33,
    keywords: [
      'sübhanallah', 'subhanallah', 'süphanallah', 'suphanallah',
      'siphanallah', 'sifanallah', 'zuphanallah',
      'sübhan', 'subhan', 'süphan', 'suphan',
      'siphan', 'sifan', 'sipan',
      'nallah', 'bhan', 'ubhan', 'sub', 'sub han',
      // French / English / Indonesian recognisers
      'soubhan', 'subhana allah',
      // Every rep ENDS in "allah", and the iOS recogniser often writes a rep as
      // just "allah" ("…subhanallah subhanallah allah allah suphanallah…"),
      // dropping the "subhan". Measured in the iOS simulator: counting "allah"
      // took normal pace from 8 → 10 of 10 without a single over-count.
      'allah',
      // Arabic script (the Arabic recogniser writes Arabic letters)
      'سبحان الله', 'سبحان', 'سبحن',
      // spellings the recogniser gives non-native pronunciation ("سببهان")
      'سبهان', 'سببهان', 'هان الله',
    ],
    source: 'Müslim, Mesâcid 146',
  ),
  Dhikr(
    id: 2,
    nameTr: 'Elhamdülillah', nameEn: 'Alhamdulillah', nameAr: 'الحمد لله',
    arabicText: 'الْحَمْدُ لِلَّهِ',
    meaningTr: "Hamd Allah'a mahsustur",
    meaningEn: 'All praise is due to Allah',
    targetCount: 33,
    keywords: [
      'elhamdülillah', 'alhamdulillah', 'elhamdillah',
      'elhamdu', 'elhamd', 'alhamdu',
      'lillah', 'hamdu', 'hamdü', 'hamd',
      // Arabic script (the Arabic recogniser writes Arabic letters)
      'الحمد لله', 'الحمد',
    ],
    source: 'Müslim, Mesâcid 146',
  ),
  Dhikr(
    id: 3,
    nameTr: 'Allahu Ekber', nameEn: 'Allahu Akbar', nameAr: 'الله أكبر',
    arabicText: 'اللَّهُ أَكْبَرُ',
    meaningTr: "Allah en büyüktür",
    meaningEn: 'Allah is the Greatest',
    targetCount: 34,
    keywords: [
      'allahu ekber', 'allahu akbar', 'allahüekber',
      'allah ekber', 'allah akbar', 'allah hu ekber',
      'ekber', 'akbar', 'akber', 'ekber',
      'llahu', 'kber', 'akb', 'ekb',
      // Arabic script (the Arabic recogniser writes Arabic letters)
      'الله أكبر', 'أكبر',
    ],
    source: 'Müslim, Mesâcid 146',
  ),
  Dhikr(
    id: 4,
    nameTr: 'Lailaheillallah', nameEn: 'La ilaha illallah', nameAr: 'لا إله إلا الله',
    arabicText: 'لَا إِلَهَ إِلَّا اللَّهُ',
    meaningTr: "Allah'tan başka ilah yoktur",
    meaningEn: 'There is no god but Allah',
    targetCount: 100,
    keywords: [
      'lailaheillallah', 'la ilahe illallah',
      'lailah', 'laila', 'la ilahe',
      'illallah', 'llallah', 'lailahei',
      'la ilaha illallah', 'laa ilaaha', 'la ilaha',
      // Arabic script (the Arabic recogniser writes Arabic letters)
      'لا إله إلا الله', 'لا إله', 'إلا الله',
    ],
    source: 'Tirmizî, Deavât 9',
  ),
  Dhikr(
    id: 5,
    nameTr: 'Estağfirullah', nameEn: 'Astaghfirullah', nameAr: 'أستغفر الله',
    arabicText: 'أَسْتَغْفِرُ اللَّهَ',
    meaningTr: "Allah'tan bağışlanma dilerim",
    meaningEn: 'I seek forgiveness from Allah',
    targetCount: 100,
    keywords: [
      'estağfirullah', 'estağfurullah', 'astaghfirullah',
      'estağfir', 'estağfur', 'estag',
      'rullah', 'firullah', 'furullah', 'estaf',
      // Arabic pronunciation heard by the Turkish recogniser: "a" not "e",
      // final "h" dropped ("astağfirulla").
      'astağfirullah', 'astağfurullah', 'astağfir', 'astağfur', 'astag',
      'firulla', 'furulla',
      // Arabic script (the Arabic recogniser writes Arabic letters)
      'أستغفر الله', 'أستغفر', 'ستغفر',
    ],
    source: 'Müslim, Zikir 41',
  ),
  Dhikr(
    id: 6,
    nameTr: 'Salavat', nameEn: 'Salawat', nameAr: 'الصلاة على النبي',
    arabicText: 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ',
    meaningTr: "Hz. Peygamber'e salat ve selam",
    meaningEn: 'Blessings upon the Prophet',
    targetCount: 100,
    keywords: [
      'allahümme salli ala seyyidina muhammed',
      'allahümme salli ala muhammed', 'salli ala seyyidina',
      'allahümme salli', 'sallallahu aleyhi',
      'salli', 'seyyidina', 'muhammed',
      'allahumma salli', 'sallallahu alayhi', 'sayyidina', 'muhammad',
      // Arabic script (the Arabic recogniser writes Arabic letters)
      'اللهم صل على محمد', 'اللهم صل', 'صل على', 'محمد',
      'صلى الله عليه وسلم',
    ],
    source: 'Ahzâb Suresi 56; Müslim, Salât 70',
  ),
  Dhikr(
    id: 7,
    nameTr: 'Allah', nameEn: 'Allah', nameAr: 'الله',
    arabicText: 'اللَّهُ',
    meaningTr: 'Allah', meaningEn: 'Allah',
    targetCount: 1000,
    keywords: [
      'allah', 'allahu', 'alloh', 'alla', 'ala',
      // Arabic script (the Arabic recogniser writes Arabic letters)
      'الله',
    ],
    source: 'Ahzâb Suresi 41',
  ),
  Dhikr(
    id: 8,
    nameTr: 'Hasbünallah', nameEn: 'Hasbunallah', nameAr: 'حسبنا الله',
    arabicText: 'حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ',
    meaningTr: "Allah bize yeter, O ne güzel vekildir",
    meaningEn: 'Allah is sufficient for us',
    targetCount: 450,
    keywords: [
      'hasbünallah', 'hasbunallah', 'hasbinallah',
      'hasbünal', 'hasbunal', 'hasbün', 'hasbun',
      'nallah', 'hasb',
      'hasbuna', 'nimal wakil', 'wanimal wakil',
      // Arabic script (the Arabic recogniser writes Arabic letters)
      'حسبنا الله', 'حسبنا', 'ونعم الوكيل', 'نعم الوكيل',
    ],
    source: 'Âl-i İmrân Suresi 173',
  ),
  Dhikr(
    id: 9,
    nameTr: 'Sübhane Rabbiyel Azim', nameEn: 'Subhana Rabbiyal Azim',
    nameAr: 'سبحان ربي العظيم',
    arabicText: 'سُبْحَانَ رَبِّيَ الْعَظِيمِ',
    meaningTr: "Yüce Rabbimi tenzih ederim",
    meaningEn: 'Glory be to my Lord, the Magnificent',
    targetCount: 33,
    keywords: [
      'sübhane rabbiyel azim', 'subhane rabbiyel azim', 'süphane rabbiyel azim',
      'rabbiyel azim', 'rabbi azim', 'rabi azim',
      'rabbiy', 'rabbi', 'rabi',
      'azim', 'azım',
      'azeem', 'adhim', 'adzim', 'rabbiyal',
      // Arabic script (the Arabic recogniser writes Arabic letters)
      'سبحان ربي العظيم', 'ربي العظيم', 'العظيم', 'سبحان ربي',
    ],
    source: 'Müslim, Salât 42',
  ),
  Dhikr(
    id: 10,
    nameTr: "Sübhane Rabbiyel A'la", nameEn: "Subhana Rabbiyal A'la",
    nameAr: 'سبحان ربي الأعلى',
    arabicText: 'سُبْحَانَ رَبِّيَ الْأَعْلَى',
    meaningTr: "En Yüce Rabbimi tenzih ederim",
    meaningEn: 'Glory be to my Lord, the Most High',
    targetCount: 33,
    keywords: [
      'sübhane rabbiyel ala', 'subhane rabbiyel ala', 'süphane rabbiyel ala',
      'rabbiyel ala', 'rabbi ala', 'rabi ala',
      'rabbiy', 'rabbi', 'rabi',
      'lala', 'yela', 'elala',
      // Arabic script (the Arabic recogniser writes Arabic letters)
      'سبحان ربي الأعلى', 'ربي الأعلى', 'الأعلى', 'سبحان ربي',
    ],
    source: 'Müslim, Salât 42',
  ),
  Dhikr(
    id: 11,
    nameTr: 'Bismillah', nameEn: 'Bismillah', nameAr: 'بسم الله',
    arabicText: 'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ',
    meaningTr: "Rahman ve Rahim olan Allah'ın adıyla",
    meaningEn: 'In the name of Allah, the Most Gracious, the Most Merciful',
    targetCount: 100,
    keywords: [
      'bismillahirrahmanirrahim', 'bismillahi', 'bismillah',
      'bismi', 'bismil',
      'illah', 'smillah',
      // Arabic script (the Arabic recogniser writes Arabic letters)
      'بسم الله الرحمن الرحيم', 'بسم الله', 'بسم',
    ],
    source: 'Neml Suresi 30',
  ),
  Dhikr(
    id: 12,
    nameTr: 'La Havle', nameEn: 'La Hawla', nameAr: 'لا حول ولا قوة إلا بالله',
    arabicText: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
    meaningTr: "Güç ve kuvvet yalnız Allah'tandır",
    meaningEn: 'There is no power except with Allah',
    targetCount: 100,
    keywords: [
      'la havle vela kuvvete illa billah', 'la havle vela kuvvete',
      'la havle vela', 'la havle', 'havle vela',
      'havle', 'kuvvete', 'kuvvet',
      'illabillah', 'illallah',
      'la hawla', 'hawla', 'haula', 'quwwata', 'kuwwata',
      // Arabic script (the Arabic recogniser writes Arabic letters)
      'لا حول ولا قوة إلا بالله', 'لا حول', 'ولا قوة', 'إلا بالله', 'حول',
    ],
    source: 'Buhârî, Deavât 50; Müslim, Zikir 44',
  ),
  Dhikr(
    id: 13,
    nameTr: 'Tasbih-i Fatıma', nameEn: 'Tasbih of Fatima', nameAr: 'تسبيح فاطمة',
    arabicText:
        'سُبْحَانَ اللَّهِ وَالْحَمْدُ لِلَّهِ وَلَا إِلَهَ إِلَّا اللَّهُ وَاللَّهُ أَكْبَرُ',
    meaningTr: 'Sübhanallah, Elhamdülillah, Lailaheillallah, Allahu Ekber',
    meaningEn: 'SubhanAllah, Alhamdulillah, La ilaha illAllah, Allahu Akbar',
    targetCount: 100,
    keywords: [
      'sübhanallah elhamdülillah lailaheillallah allahu ekber',
      'sübhanallah velhamdülillah', 'subhanallah alhamdulillah',
      'tasbih', 'tesbih',
      'subhan', 'lillah', 'ekber',
      // Arabic script (the Arabic recogniser writes Arabic letters)
      'سبحان الله والحمد لله', 'سبحان', 'الحمد', 'أكبر', 'تسبيح فاطمة',
      'تسبيح',
    ],
    source: 'Buhârî, Deavât 11; Müslim, Zikir 80',
  ),
  Dhikr(
    id: 14,
    nameTr: 'Hasbiyallah', nameEn: 'Hasbiyallah', nameAr: 'حسبي الله',
    arabicText: 'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ',
    meaningTr: "Allah bana yeter, O'ndan başka ilah yoktur, O'na tevekkül ettim",
    meaningEn: 'Allah is sufficient for me, upon Him I rely',
    targetCount: 450,
    keywords: [
      'hasbiyallahu la ilahe', 'hasbiyallah', 'hasbiyallahu',
      'hasbiya', 'hasbi',
      'hasbiy', 'tevekkelt',
      'tawakkaltu', 'tawakkalt',
      // Arabic script (the Arabic recogniser writes Arabic letters)
      'حسبي الله', 'حسبي', 'عليه توكلت', 'توكلت',
    ],
    source: 'Tevbe Suresi 129',
  ),
  Dhikr(
    id: 15,
    nameTr: 'Ya Latif', nameEn: 'Ya Latif', nameAr: 'يا لطيف',
    arabicText: 'يَا لَطِيفُ',
    meaningTr: 'Ey lütuf sahibi, ince işleri gören Allah',
    meaningEn: 'O Most Subtle One',
    targetCount: 129,
    keywords: [
      'ya latif', 'ya latifu', 'ya latıf',
      'latif', 'latifu', 'latıf',
      'letif', 'leytif',
      'lati', 'leti',
      // Arabic script (the Arabic recogniser writes Arabic letters)
      'يا لطيف', 'لطيف',
    ],
    source: 'Şûrâ Suresi 19 (Esmâ-i Hüsnâ)',
  ),
  Dhikr(
    id: 16,
    nameTr: 'Ya Rahman Ya Rahim', nameEn: 'Ya Rahman Ya Rahim',
    nameAr: 'يا رحمن يا رحيم',
    arabicText: 'يَا رَحْمَنُ يَا رَحِيمُ',
    meaningTr: 'Ey Rahman, ey Rahim olan Allah',
    meaningEn: 'O Most Gracious, O Most Merciful',
    targetCount: 100,
    keywords: [
      'ya rahman ya rahim', 'ya rahmanu ya rahimu',
      'ya rahman', 'ya rahim',
      'rahman', 'rahim',
      'rahm',
      // Arabic script (the Arabic recogniser writes Arabic letters)
      'يا رحمن يا رحيم', 'يا رحمن', 'يا رحيم', 'رحمن', 'رحيم',
    ],
    source: 'İsrâ Suresi 110',
  ),
  Dhikr(
    id: 17,
    nameTr: 'Tevbe Estağfirullah', nameEn: 'Tawbah', nameAr: 'توبة',
    arabicText: 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ',
    meaningTr: "Allah'tan bağışlanma diler ve O'na tevbe ederim",
    meaningEn: 'I seek forgiveness from Allah and repent to Him',
    targetCount: 100,
    keywords: [
      'tevbe estağfirullah', 'tövbe estağfirullah',
      'tövbe', 'tevbe', 'etübü',
      'tovbe', 'tevb', 'etub',
      'atubu', 'wa atubu', 'atubu ilayh', 'tawbah',
      // Arabic script (the Arabic recogniser writes Arabic letters)
      'أستغفر الله وأتوب إليه', 'أتوب إليه', 'أتوب', 'توبة',
    ],
    source: 'Buhârî, Deavât 3',
  ),
  Dhikr(
    id: 18,
    nameTr: 'Subhanallahi ve Bihamdihi',
    nameEn: 'Subhanallahi wa Bihamdihi',
    nameAr: 'سبحان الله وبحمده',
    arabicText: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
    meaningTr: "Allah'ı hamd ile tenzih ederim",
    meaningEn: 'Glory be to Allah and His is the praise',
    targetCount: 100,
    keywords: [
      'subhanallahi ve bihamdihi', 'sübhanallahi ve bihamdihi',
      'subhanallahi wa bihamdihi',
      'bihamdihi', 've bihamdihi', 'bihamdi',
      'vebih', 'bihamde',
      // Arabic script (the Arabic recogniser writes Arabic letters)
      'سبحان الله وبحمده', 'وبحمده', 'بحمده', 'بحمد',
    ],
    source: 'Buhârî, Deavât 65; Müslim, Zikir 28',
  ),
  Dhikr(
    id: 19,
    nameTr: 'Tefrice', nameEn: 'Tefrice', nameAr: 'الصلاة التفريجية',
    arabicText:
        'Allahümme salli salâten kâmileten ve sellim selâmen tâmmen alâ Seyyidinâ Muhammed...',
    meaningTr: "Hz. Muhammed'e tam ve kâmil salât ve selâm",
    meaningEn: 'Complete Salawat upon Prophet Muhammad',
    targetCount: 41,
    keywords: [
      'allahümme salli salaten kamileten',
      'salaten kamileten', 'tenfericü bihil', 'tenhallü bihil',
      'tenferic', 'tenhal', 'kamileten',
      'tefrice', 'nariye',
      'tenfer', 'tenha', 'kamil',
      // Arabic script (the Arabic recogniser writes Arabic letters)
      'اللهم صل صلاة كاملة', 'صلاة كاملة', 'كاملة', 'تنفرج به العقد',
      'تنفرج', 'تنحل', 'التفريجية', 'النارية',
    ],
    source: 'Salavat mecmuaları (temel hadis kaynaklarında yer almaz)',
  ),
  Dhikr(
    id: 20,
    nameTr: 'Münciye', nameEn: 'Münciye', nameAr: 'الصلاة المنجية',
    arabicText: 'Allâhumme salli alâ Seyyidinâ Muhammedin ve alâ âli Seyyidinâ Muhammed...',
    meaningTr: 'Bizi her türlü tehlikeden kurtaracak salât',
    meaningEn: 'The Saving Salawat upon Prophet Muhammad',
    targetCount: 41,
    keywords: [
      'allahümme salli ala seyyidina muhammed ve ala ali',
      'allahümme salli ala seyyidina',
      'tüncina biha', 'tüncina', 'tuncina',
      'tütahhiruna', 'tutahhiruna',
      'münciye', 'munciye',
      // Arabic script (the Arabic recogniser writes Arabic letters)
      'اللهم صل على سيدنا محمد وعلى آل سيدنا محمد', 'تنجينا', 'تطهرنا',
      'المنجية', 'منجية',
    ],
    source: 'Salavat mecmuaları (temel hadis kaynaklarında yer almaz)',
  ),
  Dhikr(
    id: 22,
    nameTr: 'Kulhuvallah', nameEn: 'Qul Huwallah', nameAr: 'قل هو الله أحد',
    arabicText: 'قُلْ هُوَ اللَّهُ أَحَدٌ',
    meaningTr: 'İhlas Suresi — Allah birdir, her şeyden müstağnidir',
    meaningEn: 'Al-Ikhlas — Say: He is Allah, the One',
    targetCount: 1000,
    keywords: [
      'kulhuvallahu ahad', 'kulhuvallah', 'kulhuvallahu',
      'külhüvallahu', 'külhüvallah', 'kulhüvallah',
      'gulhuvallahu', 'gulhuvallah', 'gulhü', 'gulhu',
      'kulhu allahu', 'kulhu allah',
      'külhü', 'kulhü', 'kulhu',
      'kulh', 'kul hu', 'kul hü',
      'qul huwa', 'qulhu', 'qul hu', 'huwallahu ahad', 'huwa allahu ahad',
      // Arabic script (the Arabic recogniser writes Arabic letters)
      'قل هو الله أحد', 'قل هو الله', 'قل هو', 'هو الله أحد',
    ],
    source: 'İhlâs Suresi 1',
  ),
  Dhikr(
    id: 21,
    nameTr: 'Bismillahillezi', nameEn: 'Bismillahillezi',
    nameAr: 'بسم الله الذي لا يضر',
    arabicText:
        'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
    meaningTr:
        "İsmiyle birlikte yerde ve gökte hiçbir şeyin zarar veremeyeceği Allah'ın adıyla",
    meaningEn:
        'In the name of Allah, with Whose name nothing can cause harm on earth or in heaven',
    targetCount: 3,
    keywords: [
      'bismillahillezi la yedurru', 'bismillahillezi',
      'bismillahilla', 'lezi la yedurr',
      'yedurru', 'yadurru', 'yedurr',
      'durru', 'fissema', 'semiul',
      // Arabic script (the Arabic recogniser writes Arabic letters)
      'بسم الله الذي لا يضر', 'لا يضر', 'يضر', 'السميع العليم',
      'في الأرض ولا في السماء',
    ],
    source: 'Ebû Dâvûd, Edeb 101; Tirmizî, Deavât 13',
  ),
];
