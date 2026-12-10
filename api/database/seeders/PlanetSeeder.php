<?php

namespace Database\Seeders;

use App\Support\ImageUrl;
use Illuminate\Database\Seeder;

class PlanetSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $planets = [
            [
                'order' => 1,
                'name' => 'Mercury',
                'name_id' => 'Merkurius',
                'description' => 'Planet terkecil dan terdekat dengan Matahari. Suhu permukaan sangat ekstrem.',
                'fun_fact' => 'Merkurius memiliki ekor komet akibat angin matahari.',
                'distance' => 57.9,
                'diameter_km' => 4879,
                'day_length_hours' => 4222.6,
                'orbital_period_days' => 88,
                'moons' => 0,
                'gravity' => 0.38,
                'texture_url' => 'assets/textures/mercury.jpg',
                'image_id' => 'mercury',
                'image_fallback' => 'assets/textures/mercury.jpg',
            ],
            [
                'order' => 2,
                'name' => 'Venus',
                'name_id' => 'Venus',
                'description' => 'Planet terpanas dengan atmosfer tebal. Rotasi berlawanan arah jarum jam.',
                'fun_fact' => 'Satu hari di Venus lebih panjang dari satu tahunnya.',
                'distance' => 108.2,
                'diameter_km' => 12104,
                'day_length_hours' => 2802,
                'orbital_period_days' => 225,
                'moons' => 0,
                'gravity' => 0.9,
                'texture_url' => 'assets/textures/venus.jpg',
                'image_id' => 'venus',
                'image_fallback' => 'assets/textures/venus.jpg',
            ],
            [
                'order' => 3,
                'name' => 'Earth',
                'name_id' => 'Bumi',
                'description' => 'Satu-satunya planet yang diketahui memiliki kehidupan. 71% permukaan adalah air.',
                'fun_fact' => 'Bumi adalah planet terpadat di tata surya.',
                'distance' => 149.6,
                'diameter_km' => 12756,
                'day_length_hours' => 24,
                'orbital_period_days' => 365,
                'moons' => 1,
                'gravity' => 1.0,
                'texture_url' => 'assets/textures/earth.jpg',
                'image_id' => 'earth',
                'image_fallback' => 'assets/textures/earth.jpg',
            ],
            [
                'order' => 4,
                'name' => 'Mars',
                'name_id' => 'Mars',
                'description' => 'Planet merah dengan gunung tertinggi di tata surya, Olympus Mons.',
                'fun_fact' => 'Mars memiliki Olympus Mons, gunung tertinggi di tata surya.',
                'distance' => 227.9,
                'diameter_km' => 6792,
                'day_length_hours' => 24.7,
                'orbital_period_days' => 687,
                'moons' => 2,
                'gravity' => 0.38,
                'texture_url' => 'assets/textures/mars.jpg',
                'image_id' => 'mars',
                'image_fallback' => 'assets/textures/mars.jpg',
            ],
            [
                'order' => 5,
                'name' => 'Jupiter',
                'name_id' => 'Jupiter',
                'description' => 'Planet terbesar dengan Bintik Merah Besar, badai raksasa yang sudah ada ratusan tahun.',
                'fun_fact' => 'Jupiter memiliki medan magnet terkuat di tata surya.',
                'distance' => 778.5,
                'diameter_km' => 142984,
                'day_length_hours' => 9.9,
                'orbital_period_days' => 4333,
                'moons' => 95,
                'gravity' => 2.53,
                'texture_url' => 'assets/textures/jupiter.jpg',
                'image_id' => 'jupiter',
                'image_fallback' => 'assets/textures/jupiter.jpg',
            ],
            [
                'order' => 6,
                'name' => 'Saturn',
                'name_id' => 'Saturnus',
                'description' => 'Terkenal dengan cincin indah yang terdiri dari es dan batuan.',
                'fun_fact' => 'Saturnus bisa mengapung di air karena densitasnya rendah.',
                'distance' => 1432,
                'diameter_km' => 120536,
                'day_length_hours' => 10.7,
                'orbital_period_days' => 10759,
                'moons' => 146,
                'gravity' => 1.07,
                'texture_url' => 'assets/textures/saturn.jpg',
                'image_id' => 'saturn',
                'image_fallback' => 'assets/textures/saturn.jpg',
            ],
            [
                'order' => 7,
                'name' => 'Uranus',
                'name_id' => 'Uranus',
                'description' => 'Planet yang berotasi miring 98 derajat. Memiliki cincin tipis.',
                'fun_fact' => 'Uranus berotasi miring hampir 90 derajat.',
                'distance' => 2867,
                'diameter_km' => 51118,
                'day_length_hours' => 17.2,
                'orbital_period_days' => 30687,
                'moons' => 27,
                'gravity' => 0.89,
                'texture_url' => 'assets/textures/uranus.jpg',
                'image_id' => 'uranus',
                'image_fallback' => 'assets/textures/uranus.jpg',
            ],
            [
                'order' => 8,
                'name' => 'Neptune',
                'name_id' => 'Neptunus',
                'description' => 'Planet terjauh dengan angin tercepat di tata surya, hingga 2100 km/jam.',
                'fun_fact' => 'Neptunus memiliki angin tercepat di tata surya.',
                'distance' => 4515,
                'diameter_km' => 49528,
                'day_length_hours' => 16.1,
                'orbital_period_days' => 60190,
                'moons' => 14,
                'gravity' => 1.14,
                'texture_url' => 'assets/textures/neptune.jpg',
                'image_id' => 'neptune',
                'image_fallback' => 'assets/textures/neptune.jpg',
            ],
        ];

        foreach ($planets as $planet) {
            $attributes = $planet;
            $attributes['image_url'] = ImageUrl::resolve(
                $planet['image_id'],
                $planet['image_fallback'],
            );
            unset($attributes['image_id'], $attributes['image_fallback']);

            \App\Models\Planet::updateOrCreate(
                ['order' => $attributes['order']],
                $attributes,
            );
        }
    }
}
