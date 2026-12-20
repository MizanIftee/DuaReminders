import Foundation

enum DuaLibrary {
    static let all: [Dua] = [
        Dua(
            id: "mercy-and-direction",
            title: "Give Us Mercy and Sound Direction",
            arabic: "رَبَّنَا لَا تُزِغْ قُلُوبَنَا بَعْدَ إِذْ هَدَيْتَنَا وَهَبْ لَنَا مِن لَّدُنكَ رَحْمَةً ۚ إِنَّكَ أَنتَ الْوَهَّابُ",
            transliteration: "Rabbana la tuzigh quloobana ba'da idh hadaytana wa hab lana min ladunka rahmah; innaka antal-Wahhab.",
            translation: "Our Lord, do not let our hearts deviate after You have guided us, and grant us mercy from Yourself. Surely You are the Bestower.",
            banglaTranslation: "হে আমাদের রব, তুমি আমাদের সৎপথ দেখানোর পর আমাদের অন্তরকে বক্র হতে দিয়ো না। তোমার পক্ষ থেকে আমাদের রহমত দান করো। নিশ্চয়ই তুমিই মহাদাতা।",
            reference: .quran(surah: "Ali 'Imran", banglaSurah: "আলে ইমরান", chapter: 3, verses: "8"),
            categories: [.heartPurity, .akhirah, .quranic],
            reflection: "A foundational dua for steadiness, sincerity, and protection from inward drift."
        ),
        Dua(
            id: "expand-my-chest",
            title: "Expand My Chest",
            arabic: "رَبِّ اشْرَحْ لِي صَدْرِي وَيَسِّرْ لِي أَمْرِي",
            transliteration: "Rabbi ishrah li sadri wa yassir li amri.",
            translation: "My Lord, expand my chest for me and make my task easy for me.",
            banglaTranslation: "হে আমার রব, আমার বক্ষ প্রশস্ত করে দাও এবং আমার কাজ সহজ করে দাও।",
            reference: .quran(surah: "Ta-Ha", banglaSurah: "ত্বা-হা", chapter: 20, verses: "25-26"),
            categories: [.heartPurity, .sorrowAnxiety, .quranic],
            reflection: "Beautiful for moments of pressure, public speaking, study, and emotional tightness."
        ),
        Dua(
            id: "do-not-leave-me-to-myself",
            title: "Do Not Leave Me to Myself",
            arabic: "يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ أَصْلِحْ لِي شَأْنِي كُلَّهُ وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ",
            transliteration: "Ya Hayyu ya Qayyum, birahmatika astaghith, aslih li sha'ni kullahu wa la takilni ila nafsi tarfata 'ayn.",
            translation: "O Ever-Living, O Sustainer of all, I seek help through Your mercy. Set right all my affairs and do not leave me to myself for the blink of an eye.",
            banglaTranslation: "হে চিরঞ্জীব, হে সবকিছুর ধারক ও রক্ষক, তোমার রহমতের মাধ্যমে আমি সাহায্য চাই। আমার সব বিষয় সংশোধন করে দাও এবং চোখের পলকের জন্যও আমাকে আমার নিজের ওপর ছেড়ে দিয়ো না।",
            reference: .hadith(collection: "Sunan an-Nasa'i al-Kubra", book: "Adornment (Kitab az-Zinah), Book 64", number: "9955", path: "urn/8449775"),
            categories: [.heartPurity, .wellbeing],
            reflection: "A direct plea for inner reform and dependence on Allah instead of ego or weakness."
        ),
        Dua(
            id: "remove-anxiety-and-sorrow",
            title: "Remove Anxiety and Sorrow",
            arabic: "اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ وَالْعَجْزِ وَالْكَسَلِ وَالْجُبْنِ وَالْبُخْلِ وَضَلَعِ الدَّيْنِ وَغَلَبَةِ الرِّجَالِ",
            transliteration: "Allahumma inni a'udhu bika min al-hammi wal-hazan, wal-'ajzi wal-kasal, wal-jubni wal-bukhl, wa dala'id-dayn wa ghalabatir-rijal.",
            translation: "O Allah, I seek refuge in You from worry and grief, from incapacity and laziness, from cowardice and miserliness, and from the burden of debt and being overpowered by people.",
            banglaTranslation: "হে আল্লাহ, আমি তোমার আশ্রয় চাই দুশ্চিন্তা ও দুঃখ থেকে, অক্ষমতা ও অলসতা থেকে, ভীরুতা ও কৃপণতা থেকে, ঋণের ভার এবং মানুষের দমন-পীড়ন থেকে।",
            reference: .hadith(collection: "Sahih al-Bukhari", book: "Invocations (Kitab ad-Da'awat), Book 80", number: "6369", path: "bukhari:6369"),
            categories: [.sorrowAnxiety, .wellbeing],
            reflection: "One of the most comprehensive daily duas for emotional, practical, and social burdens."
        ),
        Dua(
            id: "only-you-we-worship",
            title: "Only You We Worship and Seek Help From",
            arabic: "إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ",
            transliteration: "Iyyaka na'budu wa iyyaka nasta'in.",
            translation: "You alone we worship, and You alone we ask for help.",
            banglaTranslation: "আমরা একমাত্র তোমারই ইবাদত করি এবং একমাত্র তোমারই কাছে সাহায্য চাই।",
            reference: .quran(surah: "Al-Fatihah", banglaSurah: "আল-ফাতিহা", chapter: 1, verses: "5"),
            categories: [.sorrowAnxiety, .heartPurity, .quranic],
            reflection: "This is the daily center of reliance, humility, and worship."
        ),
        Dua(
            id: "when-pain-touches-me",
            title: "When Pain Touches Me",
            arabic: "أَنِّي مَسَّنِيَ الضُّرُّ وَأَنتَ أَرْحَمُ الرَّاحِمِينَ",
            transliteration: "Anni massaniya d-durru wa anta arhamur-rahimin.",
            translation: "Indeed, adversity has touched me, and You are the Most Merciful of those who show mercy.",
            banglaTranslation: "নিশ্চয়ই আমি দুঃখ-কষ্টে আক্রান্ত হয়েছি, আর তুমি দয়ালুদের মধ্যে সর্বাধিক দয়ালু।",
            reference: .quran(surah: "Al-Anbiya", banglaSurah: "আল-আম্বিয়া", chapter: 21, verses: "83"),
            categories: [.sorrowAnxiety, .wellbeing, .quranic],
            reflection: "The dua of Ayyub عليه السلام teaches dignified complaint to Allah without despair."
        ),
        Dua(
            id: "distress-of-yunus",
            title: "Distress of Yunus",
            arabic: "لَا إِلَٰهَ إِلَّا أَنتَ سُبْحَانَكَ إِنِّي كُنتُ مِنَ الظَّالِمِينَ",
            transliteration: "La ilaha illa anta subhanaka inni kuntu minaz-zalimin.",
            translation: "There is no god except You; exalted are You. Indeed, I have been among the wrongdoers.",
            banglaTranslation: "তুমি ছাড়া কোনো উপাস্য নেই। তুমি পবিত্র ও মহান। নিশ্চয়ই আমি জালিমদের অন্তর্ভুক্ত ছিলাম।",
            reference: .quran(surah: "Al-Anbiya", banglaSurah: "আল-আম্বিয়া", chapter: 21, verses: "87"),
            categories: [.sorrowAnxiety, .heartPurity, .quranic],
            reflection: "A powerful dua for distress, repentance, and returning to Allah with honesty."
        ),
        Dua(
            id: "sufficient-for-us-is-allah",
            title: "Sufficient for Us is Allah",
            arabic: "حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ",
            transliteration: "Hasbunallahu wa ni'mal-wakil.",
            translation: "Sufficient for us is Allah, and He is the best Disposer of affairs.",
            banglaTranslation: "আল্লাহই আমাদের জন্য যথেষ্ট, আর তিনি কতই না উত্তম কর্মবিধায়ক ও অভিভাবক।",
            reference: .quran(surah: "Ali 'Imran", banglaSurah: "আলে ইমরান", chapter: 3, verses: "173"),
            categories: [.sorrowAnxiety, .heartPurity, .quranic],
            reflection: "A short anchor for fear, pressure, and moments when control slips away."
        ),
        Dua(
            id: "pour-patience-upon-us",
            title: "Pour Patience Upon Us",
            arabic: "رَبَّنَا أَفْرِغْ عَلَيْنَا صَبْرًا وَتَوَفَّنَا مُسْلِمِينَ",
            transliteration: "Rabbana afrigh 'alayna sabran wa tawaffana muslimin.",
            translation: "Our Lord, pour upon us patience and let us die as Muslims.",
            banglaTranslation: "হে আমাদের রব, আমাদের ওপর ধৈর্য ঢেলে দাও এবং তোমার অনুগত মুসলিম অবস্থায় আমাদের মৃত্যু দাও।",
            reference: .quran(surah: "Al-A'raf", banglaSurah: "আল-আরাফ", chapter: 7, verses: "126"),
            categories: [.sorrowAnxiety, .akhirah, .quranic],
            reflection: "A dua for resilience that keeps the akhirah in view during hardship."
        ),
        Dua(
            id: "our-lord-forgive-us",
            title: "Our Lord, Forgive Us",
            arabic: "رَبَّنَا إِنَّنَا آمَنَّا فَاغْفِرْ لَنَا ذُنُوبَنَا وَقِنَا عَذَابَ النَّارِ",
            transliteration: "Rabbana innana amanna faghfir lana dhunubana wa qina 'adhaban-nar.",
            translation: "Our Lord, indeed we have believed, so forgive us our sins and protect us from the punishment of the Fire.",
            banglaTranslation: "হে আমাদের রব, আমরা ঈমান এনেছি। তাই আমাদের পাপ ক্ষমা করো এবং আগুনের শাস্তি থেকে আমাদের রক্ষা করো।",
            reference: .quran(surah: "Ali 'Imran", banglaSurah: "আলে ইমরান", chapter: 3, verses: "16"),
            categories: [.akhirah, .quranic],
            reflection: "A simple and complete dua for faith, forgiveness, and salvation."
        ),
        Dua(
            id: "good-in-this-world-and-next",
            title: "Good in This World and the Next",
            arabic: "رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ",
            transliteration: "Rabbana atina fid-dunya hasanah wa fil-akhirati hasanah wa qina 'adhaban-nar.",
            translation: "Our Lord, give us good in this world and good in the Hereafter, and protect us from the punishment of the Fire.",
            banglaTranslation: "হে আমাদের রব, আমাদের দুনিয়াতে কল্যাণ দাও, আখিরাতেও কল্যাণ দাও এবং আগুনের শাস্তি থেকে আমাদের রক্ষা করো।",
            reference: .quran(surah: "Al-Baqarah", banglaSurah: "আল-বাকারা", chapter: 2, verses: "201"),
            categories: [.worldlyHappiness, .akhirah, .quranic],
            reflection: "One of the most balanced duas, combining dunya, akhirah, and safety."
        ),
        Dua(
            id: "comfort-in-spouses-and-children",
            title: "Grant Us From Our Spouses and Children Comfort",
            arabic: "رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا",
            transliteration: "Rabbana hab lana min azwajina wa dhurriyyatina qurrata a'yunin waj'alna lil-muttaqina imama.",
            translation: "Our Lord, grant us from our spouses and our children comfort to our eyes and make us leaders for the righteous.",
            banglaTranslation: "হে আমাদের রব, আমাদের জীবনসঙ্গী ও সন্তানদের আমাদের চোখের শীতলতা বানিয়ে দাও এবং আমাদের মুত্তাকিদের জন্য আদর্শ করো।",
            reference: .quran(surah: "Al-Furqan", banglaSurah: "আল-ফুরকান", chapter: 25, verses: "74"),
            categories: [.worldlyHappiness, .heartPurity, .quranic],
            reflection: "A family-centered dua that ties home life to taqwa and leadership in goodness."
        ),
        Dua(
            id: "increase-me-in-knowledge",
            title: "Increase Me in Knowledge",
            arabic: "رَبِّ زِدْنِي عِلْمًا",
            transliteration: "Rabbi zidni 'ilma.",
            translation: "My Lord, increase me in knowledge.",
            banglaTranslation: "হে আমার রব, আমার জ্ঞান বাড়িয়ে দাও।",
            reference: .quran(surah: "Ta-Ha", banglaSurah: "ত্বা-হা", chapter: 20, verses: "114"),
            categories: [.worldlyHappiness, .heartPurity, .quranic],
            reflection: "Short, memorable, and perfect for students, work, and lifelong growth."
        ),
        Dua(
            id: "entrance-of-truth",
            title: "Enter Me by an Entrance of Truth",
            arabic: "رَبِّ أَدْخِلْنِي مُدْخَلَ صِدْقٍ وَأَخْرِجْنِي مُخْرَجَ صِدْقٍ وَاجْعَل لِّي مِن لَّدُنكَ سُلْطَانًا نَّصِيرًا",
            transliteration: "Rabbi adkhilni mudkhala sidqin wa akhrijni mukhraja sidqin waj'al li min ladunka sultanan nasira.",
            translation: "My Lord, cause me to enter with truth and exit with truth, and grant me from Yourself a supporting authority.",
            banglaTranslation: "হে আমার রব, আমাকে সত্যনিষ্ঠভাবে প্রবেশ করাও এবং সত্যনিষ্ঠভাবে বের করো। আর তোমার পক্ষ থেকে আমাকে সাহায্যকারী শক্তি দান করো।",
            reference: .quran(surah: "Al-Isra", banglaSurah: "আল-ইসরা", chapter: 17, verses: "80"),
            categories: [.worldlyHappiness, .sorrowAnxiety, .quranic],
            reflection: "A dua for transitions, new beginnings, and integrity in movement."
        ),
        Dua(
            id: "do-not-burden-us",
            title: "Do Not Burden Us Beyond Our Capacity",
            arabic: "رَبَّنَا وَلَا تُحَمِّلْنَا مَا لَا طَاقَةَ لَنَا بِهِ وَاعْفُ عَنَّا وَاغْفِرْ لَنَا وَارْحَمْنَا",
            transliteration: "Rabbana wa la tuhammilna ma la taqata lana bih, wa'fu 'anna waghfir lana warhamna.",
            translation: "Our Lord, do not burden us with what we have no strength to bear; pardon us, forgive us, and have mercy on us.",
            banglaTranslation: "হে আমাদের রব, যে বোঝা বহনের শক্তি আমাদের নেই তা আমাদের ওপর চাপিয়ে দিয়ো না। আমাদের অপরাধ মার্জনা করো, আমাদের ক্ষমা করো এবং আমাদের প্রতি দয়া করো।",
            reference: .quran(surah: "Al-Baqarah", banglaSurah: "আল-বাকারা", chapter: 2, verses: "286"),
            categories: [.sorrowAnxiety, .akhirah, .quranic],
            reflection: "A deep dua for emotional overwhelm and for Allah's pardon and mercy."
        ),
        Dua(
            id: "accept-from-us",
            title: "Accept From Us",
            arabic: "رَبَّنَا تَقَبَّلْ مِنَّا ۖ إِنَّكَ أَنتَ السَّمِيعُ الْعَلِيمُ",
            transliteration: "Rabbana taqabbal minna innaka antas-Sami'ul-'Alim.",
            translation: "Our Lord, accept from us. Surely You are the All-Hearing, the All-Knowing.",
            banglaTranslation: "হে আমাদের রব, আমাদের পক্ষ থেকে কবুল করো। নিশ্চয়ই তুমি সর্বশ্রোতা, সর্বজ্ঞ।",
            reference: .quran(surah: "Al-Baqarah", banglaSurah: "আল-বাকারা", chapter: 2, verses: "127"),
            categories: [.heartPurity, .akhirah, .quranic],
            reflection: "For sincerity after worship, charity, effort, or any act done for Allah."
        ),
        Dua(
            id: "join-me-with-the-righteous",
            title: "Join Me With the Righteous",
            arabic: "رَبِّ هَبْ لِي حُكْمًا وَأَلْحِقْنِي بِالصَّالِحِينَ",
            transliteration: "Rabbi hab li hukman wa alhiqni bis-salihin.",
            translation: "My Lord, grant me sound judgment and join me with the righteous.",
            banglaTranslation: "হে আমার রব, আমাকে প্রজ্ঞা দান করো এবং আমাকে সৎকর্মশীলদের সঙ্গে শামিল করো।",
            reference: .quran(surah: "Ash-Shu'ara", banglaSurah: "আশ-শুআরা", chapter: 26, verses: "83"),
            categories: [.akhirah, .heartPurity, .quranic],
            reflection: "A dua for wise living now and righteous company in the end."
        ),
        Dua(
            id: "forgive-parents-and-believers",
            title: "Forgive Me, My Parents, and the Believers",
            arabic: "رَبَّنَا اغْفِرْ لِي وَلِوَالِدَيَّ وَلِلْمُؤْمِنِينَ يَوْمَ يَقُومُ الْحِسَابُ",
            transliteration: "Rabbana ighfir li wa liwalidayya wa lil-mu'minina yawma yaqumul-hisab.",
            translation: "Our Lord, forgive me, my parents, and the believers on the Day the account is established.",
            banglaTranslation: "হে আমাদের রব, যেদিন হিসাব অনুষ্ঠিত হবে সেদিন আমাকে, আমার পিতা-মাতাকে এবং মুমিনদের ক্ষমা করো।",
            reference: .quran(surah: "Ibrahim", banglaSurah: "ইবরাহিম", chapter: 14, verses: "41"),
            categories: [.akhirah, .quranic],
            reflection: "A dua that widens concern beyond the self and keeps the Day of Judgment in sight."
        ),
        Dua(
            id: "forgive-and-have-mercy",
            title: "My Lord, Forgive and Have Mercy",
            arabic: "رَبِّ اغْفِرْ وَارْحَمْ وَأَنتَ خَيْرُ الرَّاحِمِينَ",
            transliteration: "Rabbi ighfir warham wa anta khayrur-rahimin.",
            translation: "My Lord, forgive and have mercy, for You are the best of those who show mercy.",
            banglaTranslation: "হে আমার রব, ক্ষমা করো এবং দয়া করো। তুমিই দয়ালুদের মধ্যে শ্রেষ্ঠ।",
            reference: .quran(surah: "Al-Mu'minun", banglaSurah: "আল-মুমিনুন", chapter: 23, verses: "118"),
            categories: [.akhirah, .wellbeing, .quranic],
            reflection: "Short, profound, and suitable for constant repetition."
        ),
        Dua(
            id: "goodness-to-be-grateful",
            title: "Grant Me Goodness to Be Grateful",
            arabic: "رَبِّ أَوْزِعْنِي أَنْ أَشْكُرَ نِعْمَتَكَ الَّتِي أَنْعَمْتَ عَلَيَّ وَعَلَىٰ وَالِدَيَّ وَأَنْ أَعْمَلَ صَالِحًا تَرْضَاهُ",
            transliteration: "Rabbi awzi'ni an ashkura ni'mataka allati an'amta 'alayya wa 'ala walidayya wa an a'mala salihan tardah.",
            translation: "My Lord, inspire me to be grateful for Your favor which You have bestowed upon me and upon my parents, and to do righteousness that pleases You.",
            banglaTranslation: "হে আমার রব, তুমি আমাকে ও আমার পিতা-মাতাকে যে নিয়ামত দিয়েছ তার কৃতজ্ঞতা প্রকাশের এবং তোমার পছন্দের সৎকাজ করার তাওফিক দাও।",
            reference: .quran(surah: "An-Naml", banglaSurah: "আন-নামল", chapter: 27, verses: "19"),
            categories: [.heartPurity, .worldlyHappiness, .quranic],
            reflection: "A dua for gratitude, action, and using blessings well."
        ),
        Dua(
            id: "protect-us-from-hell",
            title: "Protect Us From Hell",
            arabic: "رَبَّنَا اصْرِفْ عَنَّا عَذَابَ جَهَنَّمَ ۖ إِنَّ عَذَابَهَا كَانَ غَرَامًا",
            transliteration: "Rabbanasrif 'anna 'adhaba jahannam, inna 'adhabaha kana gharama.",
            translation: "Our Lord, turn away from us the punishment of Hell. Indeed, its punishment is ever adhering.",
            banglaTranslation: "হে আমাদের রব, জাহান্নামের শাস্তি আমাদের থেকে দূরে সরিয়ে দাও। নিশ্চয়ই তার শাস্তি অবিরাম লেগে থাকার মতো।",
            reference: .quran(surah: "Al-Furqan", banglaSurah: "আল-ফুরকান", chapter: 25, verses: "65"),
            categories: [.akhirah, .quranic],
            reflection: "A serious dua from the عباد الرحمن, keeping salvation central."
        ),
        Dua(
            id: "refuge-in-perfect-words",
            title: "I Seek Refuge in Perfect Words",
            arabic: "أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ",
            transliteration: "A'udhu bikalimatillahit-tammati min sharri ma khalaq.",
            translation: "I seek refuge in the perfect words of Allah from the evil of what He has created.",
            banglaTranslation: "আল্লাহ যা সৃষ্টি করেছেন তার অনিষ্ট থেকে আমি তাঁর পরিপূর্ণ বাণীসমূহের আশ্রয় চাই।",
            reference: .hadith(collection: "Sahih Muslim", book: "Remembrance, Supplication, Repentance and Seeking Forgiveness, Book 48", number: "2708a", path: "muslim:2708a"),
            categories: [.wellbeing, .sorrowAnxiety],
            reflection: "A concise protection dua, often read in the evening or when entering a place."
        ),
        Dua(
            id: "wellbeing-in-faith-and-body",
            title: "Well-Being in Faith and Body",
            arabic: "اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي دِينِي وَدُنْيَايَ وَأَهْلِي وَمَالِي",
            transliteration: "Allahumma inni as'alukal-'afwa wal-'afiyah fi dini wa dunyaya wa ahli wa mali.",
            translation: "O Allah, I ask You for pardon and well-being in my religion, my worldly life, my family, and my wealth.",
            banglaTranslation: "হে আল্লাহ, আমি তোমার কাছে আমার দ্বীন, দুনিয়া, পরিবার ও সম্পদের ব্যাপারে ক্ষমা ও নিরাপত্তা চাই।",
            reference: .hadith(collection: "Sunan Abi Dawud", book: "General Behavior (Kitab al-Adab), Book 43", number: "5074", path: "abudawud:5074"),
            categories: [.wellbeing, .worldlyHappiness],
            reflection: "A balanced dua for protection and wholesome stability across life."
        ),
        Dua(
            id: "wellbeing-body-hearing-sight",
            title: "Well-Being in Body, Hearing, and Sight",
            arabic: "اللَّهُمَّ عَافِنِي فِي بَدَنِي اللَّهُمَّ عَافِنِي فِي سَمْعِي اللَّهُمَّ عَافِنِي فِي بَصَرِي لَا إِلَٰهَ إِلَّا أَنْتَ",
            transliteration: "Allahumma 'afini fi badani, Allahumma 'afini fi sam'i, Allahumma 'afini fi basari, la ilaha illa ant.",
            translation: "O Allah, grant well-being to my body, my hearing, and my sight. There is no god except You.",
            banglaTranslation: "হে আল্লাহ, আমার শরীরে সুস্থতা দাও। হে আল্লাহ, আমার শ্রবণশক্তিতে সুস্থতা দাও। হে আল্লাহ, আমার দৃষ্টিশক্তিতে সুস্থতা দাও। তুমি ছাড়া কোনো উপাস্য নেই।",
            reference: .hadith(collection: "Sunan Abi Dawud", book: "General Behavior (Kitab al-Adab), Book 43", number: "5090", path: "abudawud:5090"),
            categories: [.wellbeing],
            reflection: "A daily reminder to ask for preservation of health and faculties."
        ),
        Dua(
            id: "keep-my-heart-firm",
            title: "Keep My Heart Firm",
            arabic: "يَا مُقَلِّبَ الْقُلُوبِ ثَبِّتْ قَلْبِي عَلَىٰ دِينِكَ",
            transliteration: "Ya Muqallibal-qulub, thabbit qalbi 'ala dinik.",
            translation: "O Turner of hearts, keep my heart firm upon Your religion.",
            banglaTranslation: "হে অন্তরসমূহের পরিবর্তনকারী, আমার অন্তরকে তোমার দ্বীনের ওপর অটল রাখো।",
            reference: .hadith(collection: "Jami' at-Tirmidhi", book: "Divine Decree (Al-Qadar), Book 32", number: "2140", path: "tirmidhi:2140"),
            categories: [.heartPurity, .akhirah],
            reflection: "A beloved prophetic dua for spiritual consistency and fear of deviation."
        ),
        Dua(
            id: "help-me-remember-and-worship",
            title: "Help Me Remember and Worship You Well",
            arabic: "اللَّهُمَّ أَعِنِّي عَلَىٰ ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ",
            transliteration: "Allahumma a'inni 'ala dhikrika wa shukrika wa husni 'ibadatik.",
            translation: "O Allah, help me remember You, thank You, and worship You in the best manner.",
            banglaTranslation: "হে আল্লাহ, তোমার স্মরণে, তোমার কৃতজ্ঞতা প্রকাশে এবং সুন্দরভাবে তোমার ইবাদত করতে আমাকে সাহায্য করো।",
            reference: .hadith(collection: "Sunan Abi Dawud", book: "Prayer: Detailed Injunctions about Witr (Kitab al-Witr), Book 8", number: "1522", path: "abudawud:1522"),
            categories: [.heartPurity, .akhirah, .wellbeing],
            reflection: "Excellent after prayers and for anyone wanting more consistency in worship."
        ),
        Dua(
            id: "guide-us-to-straight-path",
            title: "Guide Us to the Straight Path",
            arabic: "اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ",
            transliteration: "Ihdinas-siratal-mustaqim.",
            translation: "Guide us to the straight path.",
            banglaTranslation: "আমাদের সরল পথে পরিচালিত করো।",
            reference: .quran(surah: "Al-Fatihah", banglaSurah: "আল-ফাতিহা", chapter: 1, verses: "6"),
            categories: [.heartPurity, .akhirah, .quranic],
            reflection: "The daily dua of al-Fatihah, seeking guidance again and again."
        ),
        Dua(
            id: "we-have-wronged-ourselves",
            title: "We Have Wronged Ourselves",
            arabic: "رَبَّنَا ظَلَمْنَا أَنفُسَنَا وَإِن لَّمْ تَغْفِرْ لَنَا وَتَرْحَمْنَا لَنَكُونَنَّ مِنَ الْخَاسِرِينَ",
            transliteration: "Rabbana zalamna anfusana wa illam taghfir lana wa tarhamna lanakunanna minal-khasirin.",
            translation: "Our Lord, we have wronged ourselves, and if You do not forgive us and have mercy on us, we will surely be among the losers.",
            banglaTranslation: "হে আমাদের রব, আমরা নিজেদের ওপর জুলুম করেছি। তুমি যদি আমাদের ক্ষমা না করো এবং দয়া না করো, তবে আমরা অবশ্যই ক্ষতিগ্রস্তদের অন্তর্ভুক্ত হব।",
            reference: .quran(surah: "Al-A'raf", banglaSurah: "আল-আরাফ", chapter: 7, verses: "23"),
            categories: [.heartPurity, .akhirah, .quranic],
            reflection: "A central dua of repentance, humility, and hope in divine mercy."
        ),
        Dua(
            id: "in-need-of-your-good",
            title: "I Am in Need of the Good You Send",
            arabic: "رَبِّ إِنِّي لِمَا أَنزَلْتَ إِلَيَّ مِنْ خَيْرٍ فَقِيرٌ",
            transliteration: "Rabbi inni lima anzalta ilayya min khayrin faqir.",
            translation: "My Lord, truly I am in need of whatever good You send down to me.",
            banglaTranslation: "হে আমার রব, তুমি আমার প্রতি যে কল্যাণই নাজিল করো, আমি তার মুখাপেক্ষী।",
            reference: .quran(surah: "Al-Qasas", banglaSurah: "আল-কাসাস", chapter: 28, verses: "24"),
            categories: [.worldlyHappiness, .wellbeing, .quranic],
            reflection: "A beautiful dua for provision, openings, and honest dependence on Allah."
        ),
        Dua(
            id: "have-mercy-on-my-parents",
            title: "Have Mercy on My Parents",
            arabic: "رَبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا",
            transliteration: "Rabbi irhamhuma kama rabbayani saghira.",
            translation: "My Lord, have mercy upon them as they raised me when I was small.",
            banglaTranslation: "হে আমার রব, আমার পিতা-মাতার প্রতি দয়া করো, যেমন তাঁরা আমাকে ছোটবেলায় লালন-পালন করেছেন।",
            reference: .quran(surah: "Al-Isra", banglaSurah: "আল-ইসরা", chapter: 17, verses: "24"),
            categories: [.heartPurity, .akhirah, .quranic],
            reflection: "This dua nurtures gratitude, mercy, and dutifulness toward parents."
        ),
        Dua(
            id: "decide-between-us-in-truth",
            title: "Decide Between Us in Truth",
            arabic: "رَبَّنَا افْتَحْ بَيْنَنَا وَبَيْنَ قَوْمِنَا بِالْحَقِّ وَأَنتَ خَيْرُ الْفَاتِحِينَ",
            transliteration: "Rabbana iftah baynana wa bayna qawmina bil-haqqi wa anta khayrul-fatihin.",
            translation: "Our Lord, decide between us and our people in truth, for You are the best of those who give judgment.",
            banglaTranslation: "হে আমাদের রব, আমাদের ও আমাদের সম্প্রদায়ের মধ্যে ন্যায়সঙ্গত ফয়সালা করে দাও। তুমিই শ্রেষ্ঠ ফয়সালাকারী।",
            reference: .quran(surah: "Al-A'raf", banglaSurah: "আল-আরাফ", chapter: 7, verses: "89"),
            categories: [.sorrowAnxiety, .quranic],
            reflection: "Helpful when facing injustice, conflict, or a need for Allah's fair judgment."
        )
    ]
}
