-- ServerScriptService.EduSystem.Data.QuestionBank
-- Bank soal SERVER-ONLY (200 soal, Level 1–10).
-- Distribusi tepat: 140 easy (70%), 50 medium (25%), 10 challenge (5%).
-- Seluruh 13 soal awal Fase 1 tetap dipertahankan dengan ID asli.

local QuestionBank = {}

local VALID_TYPES = {
	multiple_choice = true,
	true_false = true,
	text_input = true,
	logic_puzzle = true,
}

local VALID_DIFFICULTIES = {
	easy = true,
	medium = true,
	challenge = true,
}

local VALID_TOPICS = {
	hewan = true,
	tumbuhan = true,
	matematika = true,
	tata_surya = true,
	sejarah = true,
	labirin_logika = true,
	fisika = true,
	umum_tekateki = true,
	logika_lanjut = true,
	semua = true,
}

local function mc(id, topic, diff, prompt, options, answer, hint, explanation)
	return {
		id = id,
		topic = topic,
		type = "multiple_choice",
		difficulty = diff,
		prompt = prompt,
		options = options,
		answer = answer,
		hint = hint,
		explanation = explanation,
		points = (diff == "challenge" and 150) or (diff == "medium" and 120) or 100,
		xp = (diff == "challenge" and 40) or (diff == "medium" and 30) or 25,
	}
end

local function tf(id, topic, diff, prompt, answer, hint, explanation)
	return {
		id = id,
		topic = topic,
		type = "true_false",
		difficulty = diff,
		prompt = prompt,
		options = { "Benar", "Salah" },
		answer = answer,
		hint = hint,
		explanation = explanation,
		points = (diff == "challenge" and 150) or (diff == "medium" and 120) or 100,
		xp = (diff == "challenge" and 40) or (diff == "medium" and 30) or 25,
	}
end

local QUESTIONS = {
	-- =====================================================================
	-- LEVEL 1: HEWAN (14 easy, 5 medium, 1 challenge)
	-- =====================================================================
	mc("hew_001","hewan","easy","Hewan darat terbesar di dunia adalah...",{"Jerapah","Gajah","Kuda nil","Badak"},2,"Hewan ini memiliki belalai panjang.","Gajah adalah hewan darat terbesar di dunia."),
	mc("hew_002","hewan","easy","Hewan yang bernapas menggunakan insang adalah...",{"Kucing","Burung","Ikan","Kelinci"},3,"Hewan ini hidup di dalam air.","Ikan bernapas di air menggunakan insang."),
	mc("hew_003","hewan","easy","Hewan berleher paling panjang adalah...",{"Jerapah","Zebra","Rusa","Kuda"},1,"Hewan ini memakan daun di pohon tinggi.","Jerapah memiliki leher terpanjang di antara hewan darat."),
	mc("hew_004","hewan","easy","Hewan yang menghasilkan susu paling umum diminum manusia adalah...",{"Sapi","Elang","Ular","Katak"},1,"Hewan ternak berwarna hitam putih atau cokelat.","Sapi adalah sumber susu utama yang banyak dikonsumsi."),
	mc("hew_005","hewan","easy","Burung yang aktif berburu pada malam hari adalah...",{"Ayam","Bebek","Burung hantu","Merpati"},3,"Matanya besar dan suaranya sering terdengar malam hari.","Burung hantu adalah hewan nokturnal yang aktif di malam hari."),
	mc("hew_006","hewan","easy","Hewan yang membawa cangkang keras di punggungnya adalah...",{"Cacing","Siput","Lalat","Semut"},2,"Hewan ini berjalan sangat lambat.","Siput memiliki cangkang untuk melindungi tubuhnya."),
	mc("hew_007","hewan","easy","Hewan yang bisa hidup di darat dan di air disebut...",{"Amfibi","Serangga","Burung","Ikan"},1,"Contohnya adalah katak.","Amfibi seperti katak hidup di dua alam, darat dan air."),
	mc("hew_008","hewan","easy","Serangga yang menghasilkan madu adalah...",{"Nyamuk","Lebah","Lalat","Kumbang"},2,"Serangga ini sering hinggap di bunga.","Lebah mengumpulkan nektar dan menghasilkan madu."),
	mc("hew_009","hewan","easy","Hewan berkantung asal Australia yang suka melompat adalah...",{"Koala","Panda","Kanguru","Beruang"},3,"Induknya membawa anak di kantung perut.","Kanguru bergerak cepat dengan melompat."),
	mc("hew_010","hewan","easy","Hewan yang makan daging disebut...",{"Herbivora","Karnivora","Omnivora","Insektivora"},2,"Contohnya singa dan harimau.","Karnivora adalah kelompok hewan pemakan daging."),
	mc("hew_011","hewan","easy","Hewan yang tidak bisa terbang dan hidup di kutub selatan adalah...",{"Penguin","Elang","Beo","Nuri"},1,"Bulunya hitam putih dan pandai berenang.","Penguin adalah burung yang pandai berenang di air dingin."),
	mc("hew_012","hewan","easy","Hewan pengerat kecil yang suka keju dan biji-bijian adalah...",{"Tikus","Serigala","Singa","Buaya"},1,"Ukurannya kecil dan berekor panjang.","Tikus termasuk hewan pengerat."),
	mc("hew_013","hewan","easy","Mamalia terbesar yang hidup di laut adalah...",{"Hiu putih","Paus biru","Lumba-lumba","Gurita"},2,"Ukurannya jauh lebih besar dari gajah.","Paus biru adalah mamalia laut terbesar di dunia."),
	tf("hew_014","hewan","easy","Lumba-lumba termasuk jenis mamalia yang bernapas dengan paru-paru.",true,"Lumba-lumba sering muncul ke permukaan air.","Benar, lumba-lumba adalah mamalia laut."),
	mc("hew_015","hewan","medium","Perubahan bentuk dari ulat menjadi kupu-kupu disebut...",{"Fotosintesis","Metamorfosis","Hibernasi","Migrasi"},2,"Artinya perubahan bentuk tubuh hewan.","Kupu-kupu mengalami metamorfosis sempurna."),
	mc("hew_016","hewan","medium","Hewan pemakan tumbuhan dan daging sekaligus disebut...",{"Herbivora","Karnivora","Omnivora","Amfibi"},3,"Contohnya beruang dan ayam.","Omnivora memakan baik tumbuhan maupun daging."),
	mc("hew_017","hewan","medium","Kemampuan kelelawar terbang di gelap dengan pantulan suara disebut...",{"Ekolokasi","Kamuflase","Mimikri","Autotomi"},1,"Kata dasarnya berasal dari gema atau echo.","Kelelawar memakai ekolokasi untuk navigasi."),
	mc("hew_018","hewan","medium","Cicak memutuskan ekornya saat terancam. Kemampuan ini disebut...",{"Hibernasi","Autotomi","Ekolokasi","Migrasi"},2,"Terjadi untuk mengelabui pemangsa.","Autotomi adalah kemampuan melepas bagian tubuh."),
	mc("hew_019","hewan","medium","Hewan yang tidur panjang di musim dingin untuk hemat energi melakukan...",{"Migrasi","Hibernasi","Metamorfosis","Respirasi"},2,"Sering dilakukan oleh beruang di daerah bersalju.","Hibernasi membantu hewan bertahan saat cuaca sangat dingin."),
	mc("hew_020","hewan","challenge","Mengapa bunglon mengubah warna kulitnya?",{"Agar bisa terbang","Untuk kamuflase dan komunikasi","Agar tubuhnya menjadi besar","Untuk bernapas di air"},2,"Bunglon menyesuaikan warna agar sulit terlihat atau menunjukkan suasana.","Bunglon berubah warna untuk kamuflase dan sinyal komunikasi."),

	-- =====================================================================
	-- LEVEL 2: TUMBUHAN (14 easy, 5 medium, 1 challenge)
	-- =====================================================================
	mc("tum_001","tumbuhan","easy","Bagian tumbuhan yang menyerap air dari tanah adalah...",{"Daun","Bunga","Akar","Buah"},3,"Letaknya berada di dalam tanah.","Akar berfungsi menyerap air dan zat hara dari tanah."),
	mc("tum_002","tumbuhan","easy","Tempat utama terjadinya pembuatan makanan pada tumbuhan adalah...",{"Akar","Daun","Kulit kayu","Biji"},2,"Bagian ini berwarna hijau karena klorofil.","Daun adalah tempat utama fotosintesis."),
	mc("tum_003","tumbuhan","easy","Proses tumbuhan membuat makanan dengan bantuan cahaya matahari disebut...",{"Fotosintesis","Penguapan","Penyerbukan","Perkecambahan"},1,"Memerlukan sinar matahari, air, dan karbon dioksida.","Fotosintesis menghasilkan makanan dan oksigen."),
	mc("tum_004","tumbuhan","easy","Zat hijau pada daun yang menangkap sinar matahari adalah...",{"Oksigen","Klorofil","Stomata","Nektar"},2,"Membuat daun tampak berwarna hijau.","Klorofil menyerap energi cahaya matahari."),
	mc("tum_005","tumbuhan","easy","Gas yang dihasilkan tumbuhan saat fotosintesis adalah...",{"Karbon dioksida","Nitrogen","Oksigen","Argon"},3,"Gas ini dibutuhkan manusia untuk bernapas.","Fotosintesis melepaskan oksigen ke udara."),
	mc("tum_006","tumbuhan","easy","Bagian tumbuhan yang sering menjadi alat perkembangbiakan adalah...",{"Bunga","Duri","Batang tua","Akar serabut"},1,"Berwarna menarik agar dikunjungi lebah.","Bunga menghasilkan biji setelah penyerbukan."),
	mc("tum_007","tumbuhan","easy","Tumbuhan gurun yang menyimpan air di batang dan berdaun duri adalah...",{"Kaktus","Teratai","Eceng gondok","Lumut"},1,"Banyak tumbuh di padang pasir.","Kaktus beradaptasi dengan duri untuk mengurangi penguapan."),
	mc("tum_008","tumbuhan","easy","Bagian tumbuhan yang menopang daun dan bunga adalah...",{"Batang","Biji","Buah","Kuncup"},1,"Menjadi jalur air dari akar ke daun.","Batang menopang tumbuhan dan menyalurkan air."),
	mc("tum_009","tumbuhan","easy","Tumbuhan yang hidup mengapung di permukaan air adalah...",{"Teratai","Cemara","Kaktus","Bambu"},1,"Daunnya lebar dan tipis.","Teratai beradaptasi hidup di perairan."),
	mc("tum_010","tumbuhan","easy","Biji tumbuhan biasanya terlindungi di dalam...",{"Akar","Buah","Stomata","Ranting"},2,"Contohnya biji mangga atau apel.","Buah melindungi biji dan membantu penyebarannya."),
	mc("tum_011","tumbuhan","easy","Contoh tumbuhan yang akarnya dapat dimakan adalah...",{"Wortel","Bayam","Kol","Mawar"},1,"Berwarna oranye dan renyah.","Wortel adalah umbi akar yang kaya vitamin."),
	mc("tum_012","tumbuhan","easy","Lubang-lubang kecil di daun tempat keluar masuknya gas disebut...",{"Stomata","Xilem","Floem","Petal"},1,"Ukurannya sangat kecil dan terlihat dengan mikroskop.","Stomata membantu pertukaran gas di daun."),
	mc("tum_013","tumbuhan","easy","Warna hijau pada sebagian besar daun menandakan adanya...",{"Garam","Klorofil","Besi","Minyak"},2,"Zat ini penting untuk fotosintesis.","Klorofil memberi warna hijau pada daun."),
	tf("tum_014","tumbuhan","easy","Tumbuhan memerlukan sinar matahari, air, dan udara untuk tumbuh sehat.",true,"Bayangkan menanam tanaman di pot.","Benar, ketiga hal itu dibutuhkan tumbuhan."),
	mc("tum_015","tumbuhan","medium","Jaringan pengangkut air dari akar menuju daun disebut...",{"Floem","Xilem","Stomata","Kambium"},2,"Ingat: X untuk air naik ke atas.","Xilem mengangkut air dan mineral dari akar."),
	mc("tum_016","tumbuhan","medium","Jaringan yang mengangkut hasil fotosintesis dari daun ke seluruh tubuh tumbuhan adalah...",{"Floem","Xilem","Korteks","Akar rambut"},1,"Pasangan dari xilem.","Floem mengedarkan makanan hasil fotosintesis."),
	mc("tum_017","tumbuhan","medium","Proses jatuhnya serbuk sari ke kepala putik disebut...",{"Fotosintesis","Penyerbukan","Penguapan","Fermentasi"},2,"Sering dibantu oleh lebah atau angin.","Penyerbukan adalah awal terbentuknya buah dan biji."),
	mc("tum_018","tumbuhan","medium","Mengapa daun teratai lebar dan tipis?",{"Agar mudah tenggelam","Untuk mempercepat penguapan air","Agar bisa menangkap serangga","Agar akarnya kuat"},2,"Lingkungannya selalu penuh air.","Daun lebar memperluas area penguapan pada tumbuhan air."),
	mc("tum_019","tumbuhan","medium","Biji tanaman kelapa sering disebarkan oleh...",{"Angin","Air laut","Serangga kecil","Katak"},2,"Kelapa punya sabut yang ringan dan tahan air.","Kelapa mengapung sehingga terbawa arus air."),
	mc("tum_020","tumbuhan","challenge","Mengapa tumbuhan hijau disebut produsen dalam rantai makanan?",{"Karena menjual oksigen","Karena mampu membuat makanannya sendiri","Karena memakan hewan kecil","Karena selalu tumbuh tinggi"},2,"Tumbuhan tidak bergantung memakan makhluk lain.","Produsen menghasilkan makanan sendiri lewat fotosintesis."),

	-- =====================================================================
	-- LEVEL 3: MATEMATIKA (14 easy, 5 medium, 1 challenge)
	-- =====================================================================
	mc("mat_001","matematika","easy","Hasil dari 7 + 8 adalah...",{"13","14","15","16"},3,"Hitung maju 8 langkah dari 7.","7 + 8 = 15."),
	mc("mat_002","matematika","easy","Hasil dari 20 - 6 adalah...",{"12","14","15","16"},2,"Kurangkan 6 dari 20.","20 - 6 = 14."),
	mc("mat_003","matematika","easy","Hasil dari 4 × 6 adalah...",{"20","22","24","28"},3,"6 ditambah 6 sebanyak 4 kali.","4 × 6 = 24."),
	mc("mat_004","matematika","easy","Hasil dari 18 ÷ 3 adalah...",{"5","6","7","8"},2,"3 dikali berapa yang hasilnya 18?","18 ÷ 3 = 6."),
	mc("mat_005","matematika","easy","Bangun datar yang memiliki 3 sisi disebut...",{"Persegi","Segitiga","Lingkaran","Persegi panjang"},2,"Jumlah sudutnya juga 3.","Segitiga memiliki 3 sisi dan 3 sudut."),
	mc("mat_006","matematika","easy","Berapa jumlah sisi pada bangun persegi?",{"3","4","5","6"},2,"Keempat sisinya sama panjang.","Persegi memiliki 4 sisi sama panjang."),
	mc("mat_007","matematika","easy","Bilangan genap di antara angka berikut adalah...",{"7","9","12","15"},3,"Bilangan genap habis dibagi 2.","12 habis dibagi 2, jadi bilangan genap."),
	mc("mat_008","matematika","easy","1 jam terdiri dari berapa menit?",{"30 menit","45 menit","60 menit","100 menit"},3,"Lihat satu putaran penuh jarum menit.","1 jam = 60 menit."),
	mc("mat_009","matematika","easy","Setengah dari 16 adalah...",{"6","7","8","9"},3,"Bagilah 16 dengan 2.","16 ÷ 2 = 8."),
	mc("mat_010","matematika","easy","Hasil dari 12 × 2 adalah...",{"20","22","24","26"},3,"12 + 12.","12 × 2 = 24."),
	mc("mat_011","matematika","easy","Berapa sudut siku-siku besarnya?",{"45 derajat","60 derajat","90 derajat","180 derajat"},3,"Seperti sudut pojok buku tulis.","Sudut siku-siku besarnya 90 derajat."),
	mc("mat_012","matematika","easy","Hasil dari 50 + 25 adalah...",{"65","70","75","80"},3,"Tambahkan puluhan lalu satuannya.","50 + 25 = 75."),
	mc("mat_013","matematika","easy","Pecahan setengah ditulis dalam bentuk angka sebagai...",{"1/3","1/2","1/4","2/3"},2,"Satu bagian dari dua bagian sama besar.","Setengah ditulis 1/2."),
	tf("mat_014","matematika","easy","Semua bilangan yang dikalikan 0 hasilnya adalah 0.",true,"Coba hitung 5 × 0.","Benar, angka berapa pun dikali 0 hasilnya 0."),
	mc("mat_015","matematika","medium","Keliling persegi dengan panjang sisi 5 cm adalah...",{"10 cm","15 cm","20 cm","25 cm"},3,"Keliling = 4 × sisi.","4 × 5 cm = 20 cm."),
	mc("mat_016","matematika","medium","Luas persegi panjang dengan panjang 6 cm dan lebar 4 cm adalah...",{"10 cm²","20 cm²","24 cm²","28 cm²"},3,"Luas = panjang × lebar.","6 × 4 = 24 cm²."),
	mc("mat_017","matematika","medium","Hasil dari 3 + 4 × 2 adalah...",{"14","11","10","9"},2,"Kerjakan perkalian lebih dulu.","4 × 2 = 8, lalu 3 + 8 = 11."),
	mc("mat_018","matematika","medium","Nilai dari 25% dari 40 adalah...",{"5","10","15","20"},2,"25% sama dengan seperempat (1/4).","40 ÷ 4 = 10."),
	mc("mat_019","matematika","medium","Bilangan prima terkecil adalah...",{"1","2","3","5"},2,"Bilangan prima hanya punya 2 faktor: 1 dan dirinya sendiri.","2 adalah bilangan prima terkecil dan satu-satunya yang genap."),
	mc("mat_020","matematika","challenge","Sebuah toko menjual 3 pensil seharga Rp6.000. Harga 5 pensil adalah...",{"Rp8.000","Rp9.000","Rp10.000","Rp12.000"},3,"Cari harga 1 pensil dulu (6.000 ÷ 3).","1 pensil = Rp2.000, maka 5 pensil = Rp10.000."),

	-- =====================================================================
	-- LEVEL 4: TATA SURYA (14 easy, 5 medium, 1 challenge)
	-- =====================================================================
	mc("sur_001","tata_surya","easy","Pusat dari Tata Surya kita adalah...",{"Bumi","Bulan","Matahari","Jupiter"},3,"Bintang terang yang memberi cahaya di siang hari.","Matahari adalah bintang pusat Tata Surya."),
	mc("sur_002","tata_surya","easy","Planet terdekat dari Matahari adalah...",{"Venus","Bumi","Merkurius","Mars"},3,"Ukurannya paling kecil di Tata Surya.","Merkurius adalah planet pertama dari Matahari."),
	mc("sur_003","tata_surya","easy","Planet yang dikenal sebagai Planet Merah adalah...",{"Mars","Venus","Saturnus","Neptunus"},1,"Warnanya kemerahan karena debu besi.","Mars dijuluki Planet Merah."),
	mc("sur_004","tata_surya","easy","Planet terbesar di Tata Surya adalah...",{"Bumi","Jupiter","Saturnus","Uranus"},2,"Merupakan planet gas raksasa.","Jupiter adalah planet terbesar."),
	mc("sur_005","tata_surya","easy","Planet yang terkenal dengan cincin besarnya adalah...",{"Mars","Saturnus","Merkurius","Bumi"},2,"Cincinnya tersusun dari es dan batu.","Saturnus terkenal karena cincinnya yang indah."),
	mc("sur_006","tata_surya","easy","Satelit alami yang mengorbit Bumi adalah...",{"Bulan","Matahari","Komet","Asteroid"},1,"Tampak bersinar di langit malam.","Bulan adalah satelit alami Bumi."),
	mc("sur_007","tata_surya","easy","Planet tempat manusia tinggal adalah...",{"Mars","Venus","Bumi","Uranus"},3,"Sering disebut Planet Biru.","Bumi adalah satu-satunya planet yang diketahui memiliki kehidupan."),
	mc("sur_008","tata_surya","easy","Berapa jumlah planet utama dalam Tata Surya saat ini?",{"6","7","8","9"},3,"Dari Merkurius sampai Neptunus.","Tata Surya memiliki 8 planet utama."),
	mc("sur_009","tata_surya","easy","Peristiwa siang dan malam terjadi karena Bumi...",{"Berputar pada porosnya","Berhenti bergerak","Menjauhi Bulan","Mengecil"},1,"Disebut juga rotasi Bumi.","Rotasi Bumi menyebabkan pergantian siang dan malam."),
	mc("sur_010","tata_surya","easy","Planet yang paling jauh dari Matahari adalah...",{"Uranus","Neptunus","Jupiter","Mars"},2,"Planet berwarna biru tua di urutan ke-8.","Neptunus adalah planet terjauh dari Matahari."),
	mc("sur_011","tata_surya","easy","Planet yang sering disebut Bintang Kejora atau paling terang adalah...",{"Venus","Mars","Saturnus","Uranus"},1,"Terletak di urutan kedua dari Matahari.","Venus memantulkan cahaya matahari dengan sangat terang."),
	mc("sur_012","tata_surya","easy","Satu kali Bumi berputar penuh mengelilingi Matahari memakan waktu...",{"1 hari","1 minggu","1 bulan","1 tahun"},4,"Disebut revolusi Bumi.","Revolusi Bumi memakan waktu sekitar 365 hari (1 tahun)."),
	mc("sur_013","tata_surya","easy","Benda langit yang memiliki ekor bercahaya saat mendekati Matahari adalah...",{"Komet","Bumi","Satelit","Awan"},1,"Sering disebut bintang berekor.","Komet membentuk ekor debu dan gas saat dekat Matahari."),
	tf("sur_014","tata_surya","easy","Matahari memancarkan cahaya sendiri karena merupakan bintang.",true,"Bulan hanya memantulkan cahaya Matahari.","Benar, Matahari adalah bintang."),
	mc("sur_015","tata_surya","medium","Urutan 4 planet terdekat dari Matahari adalah...",{"Merkurius, Venus, Bumi, Mars","Venus, Merkurius, Mars, Bumi","Bumi, Mars, Jupiter, Saturnus","Mars, Bumi, Venus, Merkurius"},1,"Mulai dari yang paling dekat.","Keempat planet dalam adalah Merkurius, Venus, Bumi, dan Mars."),
	mc("sur_016","tata_surya","medium","Mengapa Venus lebih panas daripada Merkurius?",{"Venus lebih besar","Atmosfer Venus tebal memerangkap panas","Venus tidak punya malam","Venus memiliki dua matahari"},2,"Efek rumah kaca yang sangat kuat.","Atmosfer karbon dioksida Venus memerangkap panas."),
	mc("sur_017","tata_surya","medium","Gerhana matahari terjadi saat posisi berada dalam urutan...",{"Matahari - Bumi - Bulan","Matahari - Bulan - Bumi","Bulan - Matahari - Bumi","Bumi - Matahari - Mars"},2,"Bulan menghalangi cahaya Matahari ke Bumi.","Pada gerhana matahari, Bulan berada di antara Matahari dan Bumi."),
	mc("sur_018","tata_surya","medium","Nama galaksi tempat Tata Surya kita berada adalah...",{"Andromeda","Bima Sakti","Orion","Pegasus"},2,"Dalam bahasa Inggris disebut Milky Way.","Tata Surya berada di Galaksi Bima Sakti."),
	mc("sur_019","tata_surya","medium","Sabuk asteroid utama terletak di antara orbit planet...",{"Bumi dan Mars","Mars dan Jupiter","Jupiter dan Saturnus","Uranus dan Neptunus"},2,"Di antara planet batuan dan planet gas raksasa.","Sabuk asteroid memisahkan Mars dan Jupiter."),
	mc("sur_020","tata_surya","challenge","Mengapa Bulan selalu terlihat berubah bentuk (fase bulan) dari Bumi?",{"Bulan berubah ukuran","Sudut bagian Bulan yang terkena cahaya Matahari berubah saat mengorbit Bumi","Bulan sering pecah","Awan menutupinya setiap malam"},2,"Perhatikan posisi Bulan, Bumi, dan Matahari.","Fase bulan terjadi karena posisi relatif Bulan terhadap Bumi dan Matahari."),

	-- =====================================================================
	-- LEVEL 5: SEJARAH (3 existing preserved + 11 easy, 5 medium, 1 challenge)
	-- =====================================================================
	{ id = "hist_001", topic = "sejarah", type = "multiple_choice", difficulty = "easy", prompt = "Siapa presiden pertama Indonesia?", options = { "Soekarno", "Mohammad Hatta", "Soeharto", "B.J. Habibie" }, answer = 1, hint = "Beliau adalah tokoh yang membacakan teks Proklamasi pada 17 Agustus 1945.", explanation = "Ir. Soekarno adalah Presiden pertama Republik Indonesia.", points = 100, xp = 25 },
	{ id = "hist_002", topic = "sejarah", type = "multiple_choice", difficulty = "easy", prompt = "Proklamasi kemerdekaan Indonesia dibacakan pada tanggal berapa?", options = { "1 Juni 1945", "17 Agustus 1945", "20 Mei 1945", "10 November 1945" }, answer = 2, hint = "Setiap tahun kita merayakan Hari Kemerdekaan Indonesia di bulan Agustus.", explanation = "Indonesia memproklamasikan kemerdekaan pada 17 Agustus 1945.", points = 100, xp = 25 },
	{ id = "hist_003", topic = "sejarah", type = "multiple_choice", difficulty = "easy", prompt = "Candi Borobudur berada di provinsi mana?", options = { "Jawa Barat", "Jawa Timur", "Jawa Tengah", "Bali" }, answer = 3, hint = "Candi ini terletak di Magelang, di tengah Pulau Jawa.", explanation = "Candi Borobudur berada di Kabupaten Magelang, Provinsi Jawa Tengah.", points = 100, xp = 25 },
	mc("hist_004","sejarah","easy","Siapa wakil presiden pertama Indonesia?",{"Mohammad Hatta","Sudirman","Diponegoro","Tan Malaka"},1,"Beliau mendampingi Soekarno saat Proklamasi.","Drs. Mohammad Hatta adalah Wakil Presiden pertama RI."),
	mc("hist_005","sejarah","easy","Warna bendera negara Indonesia adalah...",{"Merah dan Putih","Biru dan Putih","Merah dan Kuning","Hijau dan Putih"},1,"Dikenal sebagai Sang Saka Merah Putih.","Bendera Indonesia terdiri dari merah di atas dan putih di bawah."),
	mc("hist_006","sejarah","easy","Hari Pahlawan di Indonesia diperingati setiap tanggal...",{"17 Agustus","10 November","21 April","2 Mei"},2,"Mengenang pertempuran di Surabaya.","10 November diperingati sebagai Hari Pahlawan."),
	mc("hist_007","sejarah","easy","Pahlawan wanita yang memperjuangkan pendidikan perempuan Indonesia adalah...",{"R.A. Kartini","Dewi Sartika","Martha Christina","Nyi Ageng Serang"},1,"Bukunya terkenal: Habis Gelap Terbitlah Terang.","R.A. Kartini lahir di Jepara dan diperingati setiap 21 April."),
	mc("hist_008","sejarah","easy","Piramida kuno yang sangat terkenal berada di negara...",{"India","Mesir","Jepang","Brasil"},2,"Terletak dekat Kota Kairo.","Piramida Giza adalah peninggalan Mesir Kuno."),
	mc("hist_009","sejarah","easy","Tembok Besar (Great Wall) berada di negara...",{"Tiongkok","Korea","Rusia","Thailand"},1,"Dibangun untuk pertahanan di masa lampau.","Tembok Besar berada di Tiongkok (China)."),
	mc("hist_010","sejarah","easy","Candi Prambanan merupakan candi peninggalan agama...",{"Hindu","Buddha","Konghucu","Sikh"},1,"Memiliki kisah Roro Jonggrang.","Candi Prambanan adalah candi Hindu terbesar di Indonesia."),
	mc("hist_011","sejarah","easy","Pencipta lagu kebangsaan Indonesia Raya adalah...",{"W.R. Supratman","Ismail Marzuki","Ibu Sud","Kusbini"},1,"Dinyanyikan pertama kali pada Sumpah Pemuda 1928.","Wage Rudolf Supratman menciptakan Indonesia Raya."),
	mc("hist_012","sejarah","easy","Hari Pendidikan Nasional di Indonesia diperingati setiap tanggal...",{"2 Mei","1 Juni","17 Agustus","28 Oktober"},1,"Mengenang kelahiran Ki Hadjar Dewantara.","2 Mei ditetapkan sebagai Hari Pendidikan Nasional."),
	mc("hist_013","sejarah","easy","Kerajaan Majapahit mencapai puncak kejayaan pada masa raja...",{"Hayam Wuruk","Mulawarman","Purnawarman","Ken Arok"},1,"Didampingi oleh Patih Gajah Mada.","Hayam Wuruk dan Gajah Mada membawa Majapahit berjaya."),
	tf("hist_014","sejarah","easy","Sumpah Pemuda diucapkan pada tanggal 28 Oktober 1928.",true,"Satu nusa, satu bangsa, satu bahasa.","Benar, Sumpah Pemuda terjadi 28 Oktober 1928."),
	mc("hist_015","sejarah","medium","Siapa tokoh yang mengetik naskah Proklamasi Indonesia?",{"Sayuti Melik","Sukarni","Wikana","Ahmad Soebardjo"},1,"Namanya diawali huruf S.","Sayuti Melik mengetik naskah Proklamasi."),
	mc("hist_016","sejarah","medium","Semboyan Bhinneka Tunggal Ika berasal dari kitab...",{"Sutasoma","Negarakertagama","Pararaton","Arjunawiwaha"},1,"Ditulis oleh Mpu Tantular.","Bhinneka Tunggal Ika tertulis di Kitab Sutasoma."),
	mc("hist_017","sejarah","medium","Organisasi pergerakan nasional pertama di Indonesia yang berdiri 20 Mei 1908 adalah...",{"Budi Utomo","Sarekat Islam","Indische Partij","Muhammadiyah"},1,"Tanggal berdirinya jadi Hari Kebangkitan Nasional.","Budi Utomo berdiri pada 20 Mei 1908."),
	mc("hist_018","sejarah","medium","Penemu mesin cetak yang mengubah penyebaran buku di dunia adalah...",{"Johannes Gutenberg","Thomas Edison","Galileo Galilei","Isaac Newton"},1,"Berasal dari Jerman pada abad ke-15.","Johannes Gutenberg mempopulerkan mesin cetak huruf lepas."),
	mc("hist_019","sejarah","medium","Konferensi Asia-Afrika tahun 1955 diadakan di kota...",{"Jakarta","Bandung","Surabaya","Yogyakarta"},2,"Dikenal juga sebagai Konferensi Bandung.","Gedung Merdeka di Bandung menjadi tempat KAA 1955."),
	mc("hist_020","sejarah","challenge","Apa tujuan utama Sumpah Pemuda 1928 bagi bangsa Indonesia?",{"Membuat mata uang baru","Menyatukan seluruh pemuda Nusantara dalam satu bangsa","Mendirikan kerajaan baru","Membuka jalur perdagangan ke Eropa"},2,"Menegaskan persatuan meski berasal dari beragam daerah.","Sumpah Pemuda menyatukan tekad satu tanah air, bangsa, dan bahasa."),

	-- =====================================================================
	-- LEVEL 6: LABIRIN & LOGIKA (2 existing preserved + 12 easy, 5 medium, 1 challenge)
	-- =====================================================================
	{ id = "maze_001", topic = "labirin_logika", type = "multiple_choice", difficulty = "easy", prompt = "Lanjutkan pola berikut: 2, 4, 6, 8, ...", options = { "9", "10", "11", "12" }, answer = 2, hint = "Setiap angka bertambah 2 dari angka sebelumnya.", explanation = "Ini adalah pola bilangan genap (+2), jadi setelah 8 adalah 10.", points = 100, xp = 25 },
	{ id = "maze_002", topic = "labirin_logika", type = "true_false", difficulty = "easy", prompt = "Jika semua kucing adalah hewan, apakah kucing termasuk hewan?", options = { "Benar", "Salah" }, answer = true, hint = "Baca kembali kalimat pertamanya baik-baik.", explanation = "Benar, karena pernyataan menyebutkan semua kucing adalah hewan.", points = 100, xp = 25 },
	mc("maze_003","labirin_logika","easy","Lanjutkan pola: 5, 10, 15, 20, ...",{"22","24","25","30"},3,"Setiap angka bertambah 5.","Pola kelipatan 5, angka berikutnya adalah 25."),
	mc("maze_004","labirin_logika","easy","Arah yang berlawanan dengan Utara adalah...",{"Timur","Barat","Selatan","Tenggara"},3,"Bayangkan kompas.","Selatan berlawanan langsung dengan Utara."),
	mc("maze_005","labirin_logika","easy","Lanjutkan pola huruf: A, B, C, D, ...",{"E","F","G","H"},1,"Urutan alfabet biasa.","Setelah huruf D adalah huruf E."),
	mc("maze_006","labirin_logika","easy","Arah matahari terbit di pagi hari adalah arah...",{"Barat","Timur","Utara","Selatan"},2,"Tempat munculnya matahari.","Matahari selalu terbit dari arah Timur."),
	mc("maze_007","labirin_logika","easy","Lanjutkan pola: 10, 9, 8, 7, ...",{"5","6","7","8"},2,"Angka berkurang 1 setiap langkah.","Hitung mundur dari 7 adalah 6."),
	mc("maze_008","labirin_logika","easy","Jika Andi lebih tinggi dari Budi, siapa yang lebih pendek?",{"Andi","Budi","Sama tinggi","Tidak tahu"},2,"Baca siapa yang lebih tinggi.","Jika Andi lebih tinggi, maka Budi lebih pendek."),
	mc("maze_009","labirin_logika","easy","Lanjutkan pola: 1, 3, 5, 7, ...",{"8","9","10","11"},2,"Pola bilangan ganjil (+2).","Setelah 7 adalah 9."),
	mc("maze_010","labirin_logika","easy","Mana yang tidak termasuk kelompok buah?",{"Apel","Jeruk","Kursi","Pisang"},3,"Tiga pilihan bisa dimakan.","Kursi adalah perabot, bukan buah."),
	mc("maze_011","labirin_logika","easy","Lanjutkan pola: Merah, Biru, Merah, Biru, ...",{"Hijau","Kuning","Merah","Ungu"},3,"Warnanya bergantian setiap langkah.","Setelah Biru kembali ke Merah."),
	mc("maze_012","labirin_logika","easy","Jika kamu menghadap ke Timur lalu berbalik 180 derajat, kamu menghadap ke...",{"Utara","Selatan","Barat","Timur"},3,"Lawan arah Timur adalah...","Berbalik arah dari Timur mengarah ke Barat."),
	mc("maze_013","labirin_logika","easy","Lanjutkan pola: 3, 6, 9, 12, ...",{"14","15","16","18"},2,"Pola kelipatan 3 (+3).","12 + 3 = 15."),
	tf("maze_014","labirin_logika","easy","Di dalam labirin, menandai jalan yang sudah dilewati membantu agar tidak berputar-putar.",true,"Bayangkan meninggalkan jejak kapur.","Benar, penanda membantu navigasi labirin."),
	mc("maze_015","labirin_logika","medium","Lanjutkan pola: 2, 4, 8, 16, ...",{"20","24","32","36"},3,"Setiap angka dikalikan 2.","16 × 2 = 32."),
	mc("maze_016","labirin_logika","medium","Rina berdiri di depan Sita, dan Sita di depan Dito. Siapa paling belakang?",{"Rina","Sita","Dito","Semuanya sejajar"},3,"Urutkan: Rina -> Sita -> Dito.","Dito berada paling belakang."),
	mc("maze_017","labirin_logika","medium","Lanjutkan pola: 1, 2, 4, 7, 11, ...",{"14","15","16","17"},3,"Selisihnya bertambah: +1, +2, +3, +4, +5.","11 + 5 = 16."),
	mc("maze_018","labirin_logika","medium","Jika lampu A menyala, pintu B terbuka. Ternyata pintu B tertutup. Berarti...",{"Lampu A menyala","Lampu A tidak menyala","Pintu B rusak","Lampu B menyala"},2,"Kalau A nyala pasti B terbuka.","Karena B tertutup, maka lampu A tidak menyala."),
	mc("maze_019","labirin_logika","medium","Kamu punya 3 kunci dan 1 pintu. Paling banyak berapa kali mencoba agar pasti terbuka?",{"1 kali","2 kali","3 kali","4 kali"},3,"Jika dua kunci pertama salah, kunci ketiga pasti benar.","Paling banyak 3 percobaan untuk 3 kunci."),
	mc("maze_020","labirin_logika","challenge","Lanjutkan pola: 1, 1, 2, 3, 5, 8, ...",{"11","12","13","15"},3,"Jumlahkan dua angka sebelumnya (5 + 8).","Ini pola Fibonacci: 5 + 8 = 13."),

	-- =====================================================================
	-- LEVEL 7: FISIKA DASAR (3 existing preserved + 11 easy, 4 medium, 1 challenge + 1 medium = 14E/5M/1C)
	-- =====================================================================
	{ id = "phys_001", topic = "fisika", type = "multiple_choice", difficulty = "easy", prompt = "Apa yang membuat benda jatuh ke tanah?", options = { "Gaya magnet", "Gaya gravitasi", "Gaya gesek", "Energi cahaya" }, answer = 2, hint = "Gaya tarik bumi ini selalu menarik benda ke arah bawah.", explanation = "Gaya gravitasi bumi menarik benda sehingga jatuh ke tanah.", points = 100, xp = 25 },
	{ id = "phys_002", topic = "fisika", type = "multiple_choice", difficulty = "medium", prompt = "Apa satuan dasar untuk mengukur suhu dalam SI?", options = { "Celsius", "Fahrenheit", "Kelvin", "Meter" }, answer = 3, hint = "Satuan internasional (SI) untuk suhu diawali huruf K.", explanation = "Satuan dasar suhu dalam Sistem Internasional (SI) adalah Kelvin (K).", points = 120, xp = 30 },
	{ id = "phys_003", topic = "fisika", type = "multiple_choice", difficulty = "easy", prompt = "Apa yang terjadi jika gaya diberikan pada benda diam (dan tidak ada penghalang)?", options = { "Benda akan bergerak", "Benda menghilang", "Benda menjadi cair", "Tidak ada perubahan sama sekali" }, answer = 1, hint = "Bayangkan kamu mendorong bola yang sedang diam di lantai.", explanation = "Gaya berupa dorongan atau tarikan dapat membuat benda diam menjadi bergerak.", points = 100, xp = 25 },
	mc("phys_004","fisika","easy","Satuan SI untuk mengukur panjang adalah...",{"Kilogram","Meter","Detik","Liter"},2,"Biasa dipakai mengukur tinggi badan atau jarak.","Meter (m) adalah satuan panjang dalam SI."),
	mc("phys_005","fisika","easy","Satuan SI untuk mengukur waktu adalah...",{"Menit","Jam","Detik","Hari"},3,"Satuan terkecil yang umum pada stopwatch.","Detik atau sekon (s) adalah satuan waktu SI."),
	mc("phys_006","fisika","easy","Gaya yang menghambat gerak benda saat bergesekan dengan lantai disebut...",{"Gaya gesek","Gaya magnet","Gaya pegas","Gaya listrik"},1,"Membuat sepatu tidak mudah terpeleset.","Gaya gesek bekerja berlawanan arah gerak."),
	mc("phys_007","fisika","easy","Alat yang digunakan untuk mengukur suhu adalah...",{"Penggaris","Termometer","Timbangan","Kompas"},2,"Dipakai saat seseorang demam.","Termometer digunakan untuk mengukur suhu."),
	mc("phys_008","fisika","easy","Energi yang dihasilkan oleh lampu yang menyala adalah energi cahaya dan...",{"Energi panas","Energi angin","Energi kimia","Energi nuklir"},1,"Coba dekatkan tanganmu ke bohlam lama.","Lampu mengubah listrik menjadi cahaya dan sedikit panas."),
	mc("phys_009","fisika","easy","Benda yang dapat ditarik oleh magnet biasanya terbuat dari...",{"Kayu","Plastik","Besi","Kertas"},3,"Logam magnetik umum.","Besi dan baja tertarik oleh magnet."),
	mc("phys_010","fisika","easy","Suara dapat terdengar oleh telinga kita karena adanya...",{"Getaran","Cahaya","Bayangan","Magnet"},1,"Coba petik senar gitar.","Bunyi dihasilkan oleh benda yang bergetar."),
	mc("phys_011","fisika","easy","Air berubah menjadi uap saat dipanaskan. Peristiwa ini disebut...",{"Membeku","Menguap","Mencair","Mengembun"},2,"Lihat panci air mendidih.","Penguapan adalah perubahan cair menjadi gas."),
	mc("phys_012","fisika","easy","Air berubah menjadi es saat didinginkan. Peristiwa ini disebut...",{"Membeku","Menguap","Menyublim","Mencair"},1,"Terjadi di dalam freezer.","Membeku adalah perubahan cair menjadi padat."),
	mc("phys_013","fisika","easy","Bola yang menggelinding di lantai kasar akan berhenti lebih cepat karena...",{"Gaya gesek lebih besar","Gravitasi hilang","Bola jadi ringan","Tidak ada udara"},1,"Permukaan kasar menghambat gerak.","Gesekan yang besar memperlambat laju bola."),
	tf("phys_014","fisika","easy","Dorongan dan tarikan adalah dua bentuk gaya dalam kehidupan sehari-hari.",true,"Pintu bisa dibuka dengan didorong atau ditarik.","Benar, gaya berupa dorongan atau tarikan."),
	mc("phys_015","fisika","medium","Mengapa astronaut melayang di stasiun luar angkasa?",{"Tidak memakai sepatu","Gaya gravitasi yang dirasakan sangat kecil","Udara terlalu tebal","Stasiun berputar mundur"},2,"Lingkungan di orbit disebut mikrogravitasi.","Di orbit, astronaut berada dalam kondisi jatuh bebas / mikrogravitasi."),
	mc("phys_016","fisika","medium","Energi yang dimiliki benda karena posisinya yang tinggi disebut energi...",{"Potensial","Bunyi","Cahaya","Kimia"},1,"Makin tinggi letak benda, makin besar energi ini.","Energi potensial gravitasi bergantung pada ketinggian."),
	mc("phys_017","fisika","medium","Energi yang dimiliki benda yang sedang bergerak disebut energi...",{"Kinetik","Potensial","Panas","Listrik"},1,"Kata kinetik berkaitan dengan gerak.","Energi kinetik adalah energi gerak."),
	mc("phys_018","fisika","medium","Jika dua kutub magnet yang SAMA (Utara-Utara) didekatkan, keduanya akan...",{"Tarik-menarik","Tolak-menolak","Menghilang","Berubah menjadi plastik"},2,"Kutub berbeda menarik, kutub sama...","Kutub magnet senama selalu tolak-menolak."),
	mc("phys_019","fisika","easy","Benda yang menghantarkan listrik dengan baik disebut...",{"Isolator","Konduktor","Reflektor","Filter"},2,"Contohnya tembaga di dalam kabel.","Konduktor mudah mengalirkan arus listrik."),
	mc("phys_020","fisika","challenge","Mengapa es batu yang mengapung di air tidak tenggelam?",{"Es lebih berat dari air","Massa jenis es lebih kecil daripada air cair","Air menolak benda dingin","Es mengandung udara panas"},2,"Perhatikan perbandingan berat per volume.","Es memiliki massa jenis lebih rendah sehingga mengapung di air."),

	-- =====================================================================
	-- LEVEL 8: CLOWN'S CHALLENGE (3 existing preserved + 11 easy, 5 medium, 1 challenge)
	-- =====================================================================
	{ id = "clown_001", topic = "umum_tekateki", type = "multiple_choice", difficulty = "easy", prompt = "Apa yang memiliki jarum tetapi tidak bisa menjahit?", options = { "Gunting", "Jam dinding", "Penggaris", "Kancing" }, answer = 2, hint = "Benda ini ada di dinding dan menunjukkan waktu.", explanation = "Jam dinding memiliki jarum jam dan jarum menit, bukan jarum jahit.", points = 100, xp = 25 },
	{ id = "clown_002", topic = "umum_tekateki", type = "multiple_choice", difficulty = "easy", prompt = "Berapa jumlah hari dalam satu minggu?", options = { "5 hari", "6 hari", "7 hari", "8 hari" }, answer = 3, hint = "Hitung dari Senin sampai Minggu.", explanation = "Satu minggu terdiri dari 7 hari.", points = 100, xp = 25 },
	{ id = "clown_003", topic = "umum_tekateki", type = "multiple_choice", difficulty = "easy", prompt = "Hewan apa yang dikenal sebagai raja hutan?", options = { "Singa", "Jerapah", "Gajah", "Rusa" }, answer = 1, hint = "Hewan ini memiliki surai lebat di sekitar kepalanya.", explanation = "Singa dijuluki sebagai raja hutan.", points = 100, xp = 25 },
	mc("clown_004","umum_tekateki","easy","Apa yang punya leher tetapi tidak punya kepala?",{"Botol","Bola","Meja","Buku"},1,"Benda untuk menyimpan air minum.","Botol memiliki bagian leher botol tetapi tidak punya kepala."),
	mc("clown_005","umum_tekateki","easy","Berapa jumlah bulan dalam satu tahun?",{"10 bulan","11 bulan","12 bulan","14 bulan"},3,"Januari sampai Desember.","Satu tahun terdiri dari 12 bulan."),
	mc("clown_006","umum_tekateki","easy","Apa ibu kota negara Indonesia?",{"Bandung","Jakarta","Surabaya","Medan"},2,"Terletak di bagian barat laut Pulau Jawa.","Jakarta adalah ibu kota Indonesia."),
	mc("clown_007","umum_tekateki","easy","Apa yang makin sering dipotong tetapi tetap makin panjang?",{"Rambut","Kue","Roti","Pita"},1,"Biasanya dipotong di barbershop.","Rambut tetap tumbuh meski dipotong."),
	mc("clown_008","umum_tekateki","easy","Benda apa yang bisa pecah bahkan tanpa disentuh, hanya dengan berteriak?",{"Kaca tebal","Keheningan","Batu","Kayu"},2,"Suara keras akan merusaknya.","Keheningan 'pecah' ketika ada suara."),
	mc("clown_009","umum_tekateki","easy","Apa yang memiliki banyak gigi tetapi tidak bisa menggigit?",{"Sisir","Garpu","Sendok","Piring"},1,"Dipakai merapikan rambut.","Sisir punya gigi-gigi kecil untuk merapikan rambut."),
	mc("clown_010","umum_tekateki","easy","Warna hasil campuran biru dan kuning adalah...",{"Ungu","Hijau","Oranye","Cokelat"},2,"Sering terlihat pada daun dan rumput.","Biru + kuning menghasilkan warna hijau."),
	mc("clown_011","umum_tekateki","easy","Apa yang selalu datang besok tetapi tidak pernah sampai hari ini?",{"Kemarin","Hari esok","Pagi","Malam"},2,"Ketika tiba, ia disebut hari ini.","Hari esok selalu menjadi hari ini ketika kita mengalaminya."),
	mc("clown_012","umum_tekateki","easy","Berapa warna utama dalam pelangi?",{"5 warna","6 warna","7 warna","8 warna"},3,"Ingat singkatan Me-Ji-Ku-Hi-Bi-Ni-U.","Pelangi memiliki 7 warna."),
	mc("clown_013","umum_tekateki","easy","Alat musik yang dimainkan dengan cara dipukul adalah...",{"Gitar","Drum","Suling","Biola"},2,"Biasanya menggunakan stik.","Drum adalah alat musik perkusi yang dipukul."),
	tf("clown_014","umum_tekateki","easy","Bulan Januari memiliki 31 hari.",true,"Bulan pertama dalam kalender Masehi.","Benar, Januari selalu memiliki 31 hari."),
	mc("clown_015","umum_tekateki","medium","Aku penuh dengan lubang tetapi tetap bisa menahan air. Aku adalah...",{"Ember pecah","Spons","Kertas","Botol"},2,"Dipakai mencuci piring.","Spons menyerap dan menahan air di pori-porinya."),
	mc("clown_016","umum_tekateki","medium","Apa yang naik tetapi tidak pernah turun?",{"Bola","Umur","Lift","Pesawat"},2,"Setiap ulang tahun bertambah 1.","Umur terus bertambah dan tidak bisa berkurang."),
	mc("clown_017","umum_tekateki","medium","Benua terbesar di dunia adalah...",{"Afrika","Eropa","Asia","Australia"},3,"Indonesia terletak di benua ini.","Asia adalah benua terluas dan terpadat di dunia."),
	mc("clown_018","umum_tekateki","medium","Semakin banyak yang kamu ambil, semakin besar yang kamu tinggalkan. Apa itu?",{"Langkah kaki","Makanan","Mainan","Uang"},1,"Terlihat di pasir pantai.","Semakin banyak langkah kaki, semakin besar jejaknya."),
	mc("clown_019","umum_tekateki","medium","Bahasa yang paling banyak dipakai di negara Brasil adalah...",{"Spanyol","Portugis","Inggris","Prancis"},2,"Berbeda dari sebagian besar negara Amerika Selatan.","Brasil menggunakan bahasa Portugis."),
	mc("clown_020","umum_tekateki","challenge","Aku punya kota tanpa rumah, hutan tanpa pohon, dan sungai tanpa air. Aku adalah...",{"Lukisan awan","Peta","Buku dongeng","Kaca"},2,"Digunakan untuk melihat lokasi tempat.","Peta menggambarkan kota, hutan, dan sungai di kertas."),

	-- =====================================================================
	-- LEVEL 9: LOGIC DIMENSION (2 existing preserved + 12 easy, 5 medium, 1 challenge)
	-- =====================================================================
	{ id = "logic_001", topic = "logika_lanjut", type = "multiple_choice", difficulty = "easy", prompt = "Jika hari ini Senin, tiga hari lagi hari apa?", options = { "Selasa", "Rabu", "Kamis", "Jumat" }, answer = 3, hint = "Hitung maju: 1 = Selasa, 2 = Rabu, 3 = ...", explanation = "Tiga hari setelah Senin adalah hari Kamis.", points = 100, xp = 25 },
	{ id = "logic_002", topic = "logika_lanjut", type = "multiple_choice", difficulty = "easy", prompt = "Jika 5 orang masing-masing memiliki 2 apel, berapa jumlah seluruh apel?", options = { "7 apel", "8 apel", "10 apel", "12 apel" }, answer = 3, hint = "Kalikan jumlah orang dengan jumlah apel per orang (5 × 2).", explanation = "5 orang × 2 apel = 10 apel.", points = 100, xp = 25 },
	mc("logic_003","logika_lanjut","easy","Jika kemarin hari Minggu, hari ini adalah hari...",{"Sabtu","Senin","Selasa","Rabu"},2,"Setelah Minggu adalah...","Jika kemarin Minggu, maka hari ini Senin."),
	mc("logic_004","logika_lanjut","easy","Budi punya 12 kelereng lalu memberikan 4 ke adiknya. Sisa kelereng Budi...",{"6","7","8","9"},3,"12 dikurangi 4.","12 - 4 = 8 kelereng."),
	mc("logic_005","logika_lanjut","easy","Lanjutkan pola: 10, 20, 30, 40, ...",{"45","50","55","60"},2,"Bertambah 10 setiap langkah.","Setelah 40 adalah 50."),
	mc("logic_006","logika_lanjut","easy","Manakah yang lebih berat: 1 kg kapas atau 1 kg besi?",{"1 kg kapas","1 kg besi","Sama berat","Tidak bisa dibandingkan"},3,"Lihat angka beratnya sama-sama 1 kg.","Keduanya sama-sama seberat 1 kilogram."),
	mc("logic_007","logika_lanjut","easy","Jika 3 kotak masing-masing berisi 4 bola, jumlah seluruh bola adalah...",{"7","10","12","16"},3,"Hitung 3 × 4.","3 × 4 = 12 bola."),
	mc("logic_008","logika_lanjut","easy","Sari masuk kelas jam 07.00 dan pulang 3 jam kemudian. Ia pulang jam...",{"09.00","10.00","11.00","12.00"},2,"07.00 + 3 jam.","07.00 + 3 = 10.00."),
	mc("logic_009","logika_lanjut","easy","Jika semua burung punya sayap dan merpati adalah burung, maka merpati...",{"Tidak punya sayap","Punya sayap","Hidup di laut","Adalah ikan"},2,"Ikuti pernyataan pertama.","Merpati pasti punya sayap."),
	mc("logic_010","logika_lanjut","easy","Lanjutkan pola: 100, 90, 80, 70, ...",{"50","60","65","75"},2,"Berkurang 10 setiap langkah.","Setelah 70 adalah 60."),
	mc("logic_011","logika_lanjut","easy","Satu tahun memiliki 12 bulan. Setengah tahun ada berapa bulan?",{"4 bulan","5 bulan","6 bulan","7 bulan"},3,"12 ÷ 2.","Setengah tahun = 6 bulan."),
	mc("logic_012","logika_lanjut","easy","Jika A = 1, B = 2, C = 3, maka D adalah...",{"3","4","5","6"},2,"Huruf keempat dalam alfabet.","D berada di urutan ke-4."),
	mc("logic_013","logika_lanjut","easy","Dalam lomba lari, kamu menyalip orang di posisi ke-2. Sekarang kamu di posisi...",{"Ke-1","Ke-2","Ke-3","Ke-4"},2,"Kamu mengambil alih posisinya.","Menyalip posisi ke-2 menempatkanmu di posisi ke-2."),
	tf("logic_014","logika_lanjut","easy","Dua angka genap jika dijumlahkan selalu menghasilkan angka genap.",true,"Contoh: 2 + 4 = 6, 6 + 8 = 14.","Benar, genap + genap = genap."),
	mc("logic_015","logika_lanjut","medium","Dina punya 20 kue. Ia membagikannya rata ke 4 teman. Setiap teman dapat...",{"4 kue","5 kue","6 kue","8 kue"},2,"20 ÷ 4.","Setiap teman mendapat 5 kue."),
	mc("logic_016","logika_lanjut","medium","Lanjutkan pola: 4, 9, 14, 19, ...",{"22","23","24","25"},3,"Setiap angka bertambah 5.","19 + 5 = 24."),
	mc("logic_017","logika_lanjut","medium","Jika 2 pensil berharga Rp4.000, maka harga 3 pensil adalah...",{"Rp5.000","Rp6.000","Rp7.000","Rp8.000"},2,"1 pensil = Rp2.000.","3 × Rp2.000 = Rp6.000."),
	mc("logic_018","logika_lanjut","medium","Sebuah bus berangkat pukul 08.30 dan tiba pukul 09.15. Lama perjalanan adalah...",{"30 menit","45 menit","50 menit","60 menit"},2,"08.30 ke 09.00 (30m) + 15m.","Lama perjalanan adalah 45 menit."),
	mc("logic_019","logika_lanjut","medium","Angka mana yang melengkapi: 3, 6, 12, 24, ...?",{"30","36","42","48"},4,"Setiap angka dikalikan 2.","24 × 2 = 48."),
	mc("logic_020","logika_lanjut","challenge","Ayah punya 3 anak: Tono, Tini, dan siapa anak ketiga jika Ibu menyebut nama mereka 'Tono, Tini, dan ...'?",{"Tuna","Nama tidak disebutkan di soal","Tono","Rini"},2,"Periksa apakah nama anak ketiga disebutkan.","Soal ini tidak menyebut nama anak ketiga secara langsung."),

	-- =====================================================================
	-- LEVEL 10: ULTIMATE KNOWLEDGE — SINTESIS L1–L9 (14 easy, 5 medium, 1 challenge)
	-- =====================================================================
	mc("ult_001","semua","easy","[Hewan] Hewan pemakan tumbuhan disebut...",{"Karnivora","Herbivora","Omnivora","Amfibi"},2,"Contohnya sapi dan kelinci.","Herbivora adalah hewan pemakan tumbuhan."),
	mc("ult_002","semua","easy","[Tumbuhan] Bagian tumbuhan yang berubah menjadi buah biasanya berasal dari...",{"Akar","Bunga","Batang","Daun tua"},2,"Setelah penyerbukan selesai.","Bunga berkembang menjadi buah yang menyimpan biji."),
	mc("ult_003","semua","easy","[Matematika] Hasil dari 9 + 6 - 5 adalah...",{"9","10","11","12"},2,"9 + 6 = 15, lalu kurangi 5.","15 - 5 = 10."),
	mc("ult_004","semua","easy","[Tata Surya] Planet yang memiliki cincin paling terkenal adalah...",{"Mars","Bumi","Saturnus","Venus"},3,"Terletak setelah Jupiter.","Saturnus terkenal dengan sistem cincinnya."),
	mc("ult_005","semua","easy","[Sejarah] Teks Proklamasi Indonesia dibacakan di kota...",{"Bandung","Jakarta","Surabaya","Medan"},2,"Ibu kota Indonesia.","Proklamasi dibacakan di Jakarta pada 17 Agustus 1945."),
	mc("ult_006","semua","easy","[Logika] Lanjutkan pola: 5, 15, 25, 35, ...",{"40","45","50","55"},2,"Bertambah 10 tiap langkah.","35 + 10 = 45."),
	mc("ult_007","semua","easy","[Fisika] Energi yang kita dapat dari makanan adalah energi...",{"Kimia","Magnet","Listrik","Bunyi"},1,"Makanan diolah tubuh menjadi tenaga.","Makanan menyimpan energi kimia."),
	mc("ult_008","semua","easy","[Pengetahuan Umum] Samudra terbesar di dunia adalah...",{"Samudra Hindia","Samudra Atlantik","Samudra Pasifik","Samudra Arktik"},3,"Membentang di antara Asia dan Amerika.","Samudra Pasifik adalah samudra terluas."),
	mc("ult_009","semua","easy","[Matematika] Bangun ruang yang berbentuk seperti bola sepak disebut...",{"Kubus","Bola","Tabung","Balok"},2,"Tidak memiliki sudut maupun rusuk.","Bentuk itu disebut bola."),
	mc("ult_010","semua","easy","[Hewan] Burung terbesar di dunia yang tidak bisa terbang adalah...",{"Burung unta","Elang","Bangau","Flamingo"},1,"Berlari sangat cepat di sabana Afrika.","Burung unta adalah burung terbesar."),
	mc("ult_011","semua","easy","[Tumbuhan] Sumber energi utama bagi proses fotosintesis adalah...",{"Bulan","Matahari","Batu","Angin"},2,"Cahaya yang datang di siang hari.","Fotosintesis memanfaatkan energi cahaya matahari."),
	mc("ult_012","semua","easy","[Tata Surya] Satelit alami Bumi adalah...",{"Bulan","Phobos","Titan","Europa"},1,"Tampak di langit malam.","Bulan mengorbit Bumi."),
	mc("ult_013","semua","easy","[Fisika] Alat pengukur berat atau massa benda disebut...",{"Termometer","Timbangan","Penggaris","Jam"},2,"Biasa dipakai di pasar.","Timbangan mengukur massa/berat benda."),
	tf("ult_014","semua","easy","Gabungan pengetahuan dari banyak bidang membantu menyelesaikan tantangan dengan lebih mudah.",true,"Seperti perjalanan dari Level 1 sampai 10.","Benar, setiap level melatih keterampilan berbeda."),
	mc("ult_015","semua","medium","[Sejarah & Geografi] Negara asal Candi Borobudur dan Candi Prambanan adalah...",{"Thailand","Indonesia","Kamboja","India"},2,"Keduanya terletak di Pulau Jawa.","Borobudur dan Prambanan berada di Indonesia."),
	mc("ult_016","semua","medium","[Fisika & Tata Surya] Gaya yang menjaga planet tetap mengorbit Matahari adalah...",{"Gaya gesek","Gaya gravitasi","Gaya pegas","Gaya listrik"},2,"Gaya tarik-menarik antarbenda bermassa.","Gravitasi Matahari menjaga orbit planet."),
	mc("ult_017","semua","medium","[Tumbuhan & Fisika] Warna hijau daun terlihat karena daun memantulkan cahaya warna...",{"Merah","Hijau","Biru","Kuning"},2,"Warna yang dipantulkan itulah yang dilihat mata.","Klorofil memantulkan cahaya hijau."),
	mc("ult_018","semua","medium","[Matematika & Logika] Jika 1 hari = 24 jam, berapa jam dalam 2 hari?",{"36 jam","40 jam","48 jam","50 jam"},3,"24 × 2.","2 hari = 48 jam."),
	mc("ult_019","semua","medium","[Hewan & Ekologi] Lebah membantu tumbuhan berkembang biak melalui proses...",{"Fotosintesis","Penyerbukan","Penguapan","Ekolokasi"},2,"Serbuk sari menempel di tubuh lebah.","Lebah membantu penyerbukan bunga."),
	mc("ult_020","semua","challenge","[Lintas Topik] Urutan yang benar dari paling kecil ke paling besar adalah...",{"Bumi, Matahari, Bulan","Bulan, Bumi, Matahari","Matahari, Bumi, Bulan","Bulan, Matahari, Bumi"},2,"Bulan lebih kecil dari Bumi, dan Matahari jauh lebih besar.","Urutan ukuran: Bulan < Bumi < Matahari."),
}

-- Indeks internal untuk lookup cepat
local byId = {}
local byTopic = {}

for _, q in ipairs(QUESTIONS) do
	byId[q.id] = q
	if not byTopic[q.topic] then
		byTopic[q.topic] = {}
	end
	table.insert(byTopic[q.topic], q)
end

function QuestionBank.getAll()
	return QUESTIONS
end

function QuestionBank.getById(questionId)
	if typeof(questionId) ~= "string" then
		return nil
	end
	return byId[questionId]
end

function QuestionBank.getByTopic(topic)
	if typeof(topic) ~= "string" then
		return {}
	end
	if topic == "semua" then
		return QUESTIONS
	end
	return byTopic[topic] or {}
end

function QuestionBank.getCount()
	return #QUESTIONS
end

function QuestionBank.validateSchema()
	local errors = {}
	local seenIds = {}
	local seenPrompts = {}
	local diffCounts = { easy = 0, medium = 0, challenge = 0 }

	for idx, q in ipairs(QUESTIONS) do
		local label = "Soal #" .. tostring(idx) .. " (" .. tostring(q.id) .. ")"

		if typeof(q.id) ~= "string" or q.id == "" then
			table.insert(errors, label .. ": id kosong/bukan string")
		elseif seenIds[q.id] then
			table.insert(errors, label .. ": id duplikat")
		else
			seenIds[q.id] = true
		end

		if typeof(q.topic) ~= "string" or not VALID_TOPICS[q.topic] then
			table.insert(errors, label .. ": topic tidak valid -> " .. tostring(q.topic))
		end

		if not VALID_TYPES[q.type] then
			table.insert(errors, label .. ": type tidak valid -> " .. tostring(q.type))
		end

		if not VALID_DIFFICULTIES[q.difficulty] then
			table.insert(errors, label .. ": difficulty tidak valid -> " .. tostring(q.difficulty))
		else
			diffCounts[q.difficulty] += 1
		end

		if typeof(q.prompt) ~= "string" or q.prompt == "" then
			table.insert(errors, label .. ": prompt kosong")
		else
			local normPrompt = string.lower(string.gsub(q.prompt, "%s+", " "))
			if seenPrompts[normPrompt] then
				table.insert(errors, label .. ": prompt duplikat dengan " .. seenPrompts[normPrompt])
			else
				seenPrompts[normPrompt] = q.id
			end
		end

		if q.type == "multiple_choice" then
			if typeof(q.options) ~= "table" or #q.options ~= 4 then
				table.insert(errors, label .. ": multiple_choice harus memiliki 4 opsi")
			end
			if typeof(q.answer) ~= "number" or q.answer < 1 or q.answer > 4 then
				table.insert(errors, label .. ": answer index harus 1..4")
			end
		elseif q.type == "true_false" then
			if typeof(q.answer) ~= "boolean" then
				table.insert(errors, label .. ": true_false answer harus boolean")
			end
		elseif q.type == "text_input" then
			if typeof(q.answer) ~= "string" and typeof(q.answer) ~= "table" then
				table.insert(errors, label .. ": text_input answer harus string atau table alias")
			end
		elseif q.type == "logic_puzzle" then
			if q.answer == nil then
				table.insert(errors, label .. ": logic_puzzle answer tidak boleh nil")
			end
		end

		if typeof(q.explanation) ~= "string" or q.explanation == "" then
			table.insert(errors, label .. ": explanation wajib diisi")
		end
		if typeof(q.hint) ~= "string" or q.hint == "" then
			table.insert(errors, label .. ": hint wajib diisi")
		end
	end

	return #errors == 0, errors, diffCounts
end

return QuestionBank
