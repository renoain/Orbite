<?php

namespace Database\Seeders;

use App\Models\InteriorLayer;
use Illuminate\Database\Seeder;

class InteriorLayerSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $planetNames = ['Mercury', 'Venus', 'Earth', 'Mars', 'Jupiter', 'Saturn', 'Uranus', 'Neptune'];
        $planets = \App\Models\Planet::whereIn('name', $planetNames)->get()->keyBy('name');

        $layers = [
            [
                'planet_name' => 'Mercury',
                'layer_name' => 'Crust',
                'description' => 'Kerak Merkurius adalah lapisan batuan terluar yang tebalnya diperkirakan mencapai 350 km. Permukaannya dipenuhi kawah tumbukan dan bekas aliran lava kuno yang membeku. Kerak ini kaya silikat dan logam, dengan suhu yang berubah ekstrem antara siang dan malam. Karena atmosfernya hampir tidak ada, kerak Merkurius terus terpapar angin Matahari dan radiasi.',
                'depth_km' => '0-350',
                'temperature_c' => '-180 to 430',
                'image_url' => 'assets/images/interior/mercury_interior.jpg',
                'fun_fact' => 'Kerak Merkurius sebagian besar tersusun dari silikat dan logam.',
            ],
            [
                'planet_name' => 'Venus',
                'layer_name' => 'Crust',
                'description' => 'Kerak Venus berupa batuan basaltik yang tebalnya sekitar 50 km. Meski mirip Bumi, Venus tidak memiliki lempeng tektonik aktif seperti yang membentuk benua di Bumi. Sebagian besar permukaannya tertutup dataran vulkanik dan kubah raksasa. Suhu di permukaan tetap sekitar 465°C akibat atmosfer yang sangat tebal.',
                'depth_km' => '0-50',
                'temperature_c' => '465 (rata-rata)',
                'image_url' => 'assets/images/interior/venus_interior.jpg',
                'fun_fact' => 'Kerak Venus mirip Bumi, tetapi tanpa lempeng tektonik.',
            ],
            [
                'planet_name' => 'Earth',
                'layer_name' => 'Crust',
                'description' => 'Kerak Bumi adalah lapisan padat terluar dengan ketebalan 5 sampai 70 km. Kerak samudra lebih tipis dan padat, sedangkan kerak benua lebih tebal dan ringan. Lempeng-lempeng kerak bergerak di atas mantel dan menghasilkan gempa, gunung berapi, serta pegunungan. Kerak inilah tempat semua kehidupan darat dan laut berkembang.',
                'depth_km' => '0-70',
                'temperature_c' => '-20 to 50',
                'image_url' => 'assets/images/earth_crust.jpg',
                'fun_fact' => 'Kerak Bumi adalah lapisan padat terluar planet kita.',
            ],
            [
                'planet_name' => 'Mars',
                'layer_name' => 'Crust',
                'description' => 'Kerak Mars diperkirakan setebal 50 km dan kaya akan besi oksida yang memberi warna merah. Di bawah dataran rendah utara, keraknya lebih tipis sehingga memungkinkan aktivitas vulkanik di masa lalu. Kawah, lembah, dan gunung berapi raksasa menjadi bukti sejarah geologis yang panjang. Suhu permukaannya sangat dingin, berkisar antara -125°C hingga 20°C.',
                'depth_km' => '0-50',
                'temperature_c' => '-125 to 20',
                'image_url' => 'assets/images/interior/mars_interior.jpg',
                'fun_fact' => 'Kerak Mars lebih tipis dari Bumi di beberapa wilayah, memungkinkan aktivitas vulkanik.',
            ],
            [
                'planet_name' => 'Jupiter',
                'layer_name' => 'Atmosphere',
                'description' => 'Jupiter tidak memiliki permukaan padat; atmosfernya langsung menyatu dengan lapisan gas dan cairan di bawahnya. Atmosfer ini didominasi hidrogen dan helium dengan pita awan berwarna terang dan gelap. Bintik Merah Besar adalah badai antisiklon raksasa yang telah berlangsung berabad-abad. Tekanan dan suhu meningkat drastis saat kita masuk lebih dalam ke planet gas ini.',
                'depth_km' => '0-3,000',
                'temperature_c' => '-145 to 21',
                'image_url' => 'assets/images/interior/jupiter_interior.jpg',
                'fun_fact' => 'Bintik Merah Besar Jupiter adalah badai yang lebih besar dari Bumi dan telah berlangsung berabad-abad.',
            ],
            [
                'planet_name' => 'Saturn',
                'layer_name' => 'Atmosphere',
                'description' => 'Atmosfer Saturnus terutama terdiri dari hidrogen dan helium. Pita awan tipis dan badai besar bergerak di lapisan atas, sementara angin kencang mengelilingi planet. Suhu atmosfer bagian atas mencapai sekitar -140°C. Cincin es dan batuan yang mengelilingi Saturnus menjadikannya salah satu objek paling ikonik di Tata Surya.',
                'depth_km' => '0-2,000',
                'temperature_c' => '134 to -170',
                'image_url' => 'assets/images/interior/saturn_interior.jpg',
                'fun_fact' => 'Sistem cincin Saturnus membentang hingga 282.000 km dari planet.',
            ],
            [
                'planet_name' => 'Uranus',
                'layer_name' => 'Atmosphere',
                'description' => 'Atmosfer Uranus didominasi hidrogen, helium, dan metana. Metana menyerap cahaya merah sehingga planet tampak biru-hijau. Suhu atmosfer teratasnya sangat dingin, sekitar -195°C hingga -210°C. Uranus berotasi miring 98 derajat, membuat musimnya berlangsung sangat ekstrem.',
                'depth_km' => '0 ke lapisan lebih dalam',
                'temperature_c' => '-210 to -195',
                'image_url' => 'assets/images/interior/uranus_interior.jpg',
                'fun_fact' => 'Uranus berotasi miring dengan kemiringan sumbu 98 derajat.',
            ],
            [
                'planet_name' => 'Neptune',
                'layer_name' => 'Atmosphere',
                'description' => 'Atmosfer Neptunus tersusun dari hidrogen, helium, dan metana yang memberi warna biru pekat. Di lapisan atasnya bertiup angin tercepat di Tata Surya, mencapai 2.100 km/jam. Badai besar seperti Bintik Gelap Besar pernah teramati dan kemudian menghilang. Suhu rata-rata atmosfernya sekitar -200°C.',
                'depth_km' => '0 ke lapisan lebih dalam',
                'temperature_c' => '-200 to -190',
                'image_url' => 'assets/images/interior/neptune_interior.jpg',
                'fun_fact' => 'Neptunus adalah planet pertama yang ditemukan lewat prediksi matematis sebelum diamati dengan teleskop.',
            ],
        ];

        foreach ($layers as $layer) {
            $planet = $planets[$layer['planet_name']] ?? null;
            if ($planet === null) {
                continue;
            }

            InteriorLayer::updateOrCreate(
                [
                    'planet_id' => $planet->id,
                    'layer_name' => $layer['layer_name'],
                ],
                [
                    'description' => $layer['description'],
                    'depth_km' => $layer['depth_km'],
                    'temperature_c' => $layer['temperature_c'],
                    'image_url' => $layer['image_url'],
                    'fun_fact' => $layer['fun_fact'],
                ],
            );
        }
    }
}
