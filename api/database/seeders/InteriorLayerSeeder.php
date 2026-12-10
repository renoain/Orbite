<?php

namespace Database\Seeders;

use App\Models\InteriorLayer;
use App\Support\ImageUrl;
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
                'description' => 'Mercury\'s crust is estimated to be about 350km thick.',
                'depth_km' => '0-350',
                'temperature_c' => '-180 to 430',
                'image_id' => 'mercury_interior',
                'image_fallback' => 'assets/textures/mercury.jpg',
                'fun_fact' => 'Mercury\'s crust is composed mainly of silicates and metals.',
            ],
            [
                'planet_name' => 'Venus',
                'layer_name' => 'Crust',
                'description' => 'Venus has a thick crust estimated at 50km depth.',
                'depth_km' => '0-50',
                'temperature_c' => '465 (rata-rata)',
                'image_id' => 'venus_interior',
                'image_fallback' => 'assets/textures/venus.jpg',
                'fun_fact' => 'Venus\' crust is similar to Earth\'s but without plate tectonics.',
            ],
            [
                'planet_name' => 'Earth',
                'layer_name' => 'Crust',
                'description' => 'Earth\'s crust varies from 5-70km thick, under oceans and continents.',
                'depth_km' => '0-70',
                'temperature_c' => '-20 to 50',
                'image_id' => 'earth_crust',
                'image_fallback' => 'assets/images/earth_crust.jpg',
                'fun_fact' => 'Earth\'s crust is the outermost solid shell of our planet.',
            ],
            [
                'planet_name' => 'Mars',
                'layer_name' => 'Crust',
                'description' => 'Mars\' crust is estimated at 50km thick beneath the northern lowlands.',
                'depth_km' => '0-50',
                'temperature_c' => '-125 to 20',
                'image_id' => 'mars_interior',
                'image_fallback' => 'assets/images/mars_interior.jpg',
                'fun_fact' => 'Mars\' crust is thinner than Earth\'s in some regions, allowing volcanic activity.',
            ],
            [
                'planet_name' => 'Jupiter',
                'layer_name' => 'Atmosphere',
                'description' => 'Jupiter is a gas giant with no solid surface, featuring banded cloud layers.',
                'depth_km' => '0-3,000',
                'temperature_c' => '-145 to 21',
                'image_id' => 'jupiter_interior',
                'image_fallback' => 'assets/textures/jupiter.jpg',
                'fun_fact' => 'Jupiter\'s Great Red Spot is a storm larger than Earth that has raged for centuries.',
            ],
            [
                'planet_name' => 'Saturn',
                'layer_name' => 'Atmosphere',
                'description' => 'Saturn\'s atmosphere is composed mostly of hydrogen and helium.',
                'depth_km' => '0-2,000',
                'temperature_c' => '134 to -170',
                'image_id' => 'saturn_interior',
                'image_fallback' => 'assets/textures/saturn.jpg',
                'fun_fact' => 'Saturn has the most extensive ring system, spanning up to 282,000km from the planet.',
            ],
            [
                'planet_name' => 'Uranus',
                'layer_name' => 'Atmosphere',
                'description' => 'Uranus\'s atmosphere is dominated by hydrogen, helium, and methane (which gives it a blue-green color).',
                'depth_km' => '0 to deeper layers',
                'temperature_c' => '-210 to -195',
                'image_id' => 'uranus_interior',
                'image_fallback' => 'assets/textures/uranus.jpg',
                'fun_fact' => 'Uranus rotates on its side, with an axial tilt of 98 degrees.',
            ],
            [
                'planet_name' => 'Neptune',
                'layer_name' => 'Atmosphere',
                'description' => 'Neptune\'s atmosphere has the strongest winds in the Solar System.',
                'depth_km' => '0 to deeper layers',
                'temperature_c' => '-200 to -190',
                'image_id' => 'neptune_interior',
                'image_fallback' => 'assets/textures/neptune.jpg',
                'fun_fact' => 'Neptune was the first planet found by mathematical prediction before being observed telescopically.',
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
                    'image_url' => ImageUrl::resolve(
                        $layer['image_id'],
                        $layer['image_fallback'],
                    ),
                    'fun_fact' => $layer['fun_fact'],
                ],
            );
        }
    }
}
