<?php

namespace Database\Seeders;

use App\Models\QuizQuestion;
use Illuminate\Database\Seeder;

class QuizQuestionSeeder extends Seeder
{
    public function run(): void
    {
        foreach ($this->planetQuestions() as $planetId => $questions) {
            foreach ($questions as $index => $question) {
                QuizQuestion::updateOrCreate(
                    ['code' => $question['code']],
                    [
                        'scope' => QuizQuestion::SCOPE_PLANET,
                        'planet_id' => $planetId,
                        'question' => $question['question'],
                        'options' => $question['options'],
                        'correct_index' => $question['correct_index'],
                        'explanation' => $question['explanation'],
                        'order' => $index + 1,
                    ]
                );
            }
        }

        foreach ($this->triviaQuestions() as $index => $question) {
            QuizQuestion::updateOrCreate(
                ['code' => $question['code']],
                [
                    'scope' => QuizQuestion::SCOPE_TRIVIA,
                    'planet_id' => null,
                    'question' => $question['question'],
                    'options' => $question['options'],
                    'correct_index' => $question['correct_index'],
                    'explanation' => $question['explanation'],
                    'order' => $index + 1,
                ]
            );
        }
    }

    /**
     * @return array<string, array<int, array<string, mixed>>>
     */
    private function planetQuestions(): array
    {
        return [
            'mercury' => [
                [
                    'code' => 'planet.mercury.closest_sun',
                    'question' => 'Planet yang paling dekat dengan Matahari adalah?',
                    'options' => ['Merkurius', 'Venus', 'Mars', 'Bumi'],
                    'correct_index' => 0,
                    'explanation' => 'Merkurius mengorbit Matahari pada jarak rata-rata sekitar 58 juta km.',
                ],
                [
                    'code' => 'planet.mercury.smallest_diameter',
                    'question' => 'Planet dengan diameter terkecil adalah?',
                    'options' => [
                        'Bumi (12.756 km)',
                        'Mars (6.792 km)',
                        'Merkurius (4.879 km)',
                        'Venus (12.104 km)',
                    ],
                    'correct_index' => 2,
                    'explanation' => 'Merkurius memiliki diameter sekitar 4.879 km, terkecil di antara delapan planet.',
                ],
                [
                    'code' => 'planet.mercury.diameter',
                    'question' => 'Berapa diameter Merkurius?',
                    'options' => ['4.879 km', '12.756 km', '6.792 km', '12.104 km'],
                    'correct_index' => 0,
                    'explanation' => 'Diameter Merkurius sekitar 4.879 km.',
                ],
            ],
            'venus' => [
                [
                    'code' => 'planet.venus.hottest',
                    'question' => 'Planet dengan suhu rata-rata tertinggi adalah?',
                    'options' => [
                        'Bumi (15 C)',
                        'Venus (464 C)',
                        'Mars (-65 C)',
                        'Merkurius (167 C)',
                    ],
                    'correct_index' => 1,
                    'explanation' => 'Venus memiliki suhu permukaan rata-rata sekitar 464 C akibat efek rumah kaca.',
                ],
                [
                    'code' => 'planet.venus.diameter',
                    'question' => 'Berapa diameter Venus?',
                    'options' => ['12.104 km', '4.879 km', '12.756 km', '6.792 km'],
                    'correct_index' => 0,
                    'explanation' => 'Diameter Venus sekitar 12.104 km.',
                ],
            ],
            'earth' => [
                [
                    'code' => 'planet.earth.diameter',
                    'question' => 'Berapa diameter Bumi?',
                    'options' => ['6.792 km', '12.104 km', '4.879 km', '12.756 km'],
                    'correct_index' => 3,
                    'explanation' => 'Diameter Bumi sekitar 12.756 km.',
                ],
            ],
            'mars' => [
                [
                    'code' => 'planet.mars.diameter',
                    'question' => 'Berapa diameter Mars?',
                    'options' => ['6.792 km', '4.879 km', '12.104 km', '12.756 km'],
                    'correct_index' => 0,
                    'explanation' => 'Diameter Mars sekitar 6.792 km.',
                ],
            ],
            'jupiter' => [
                [
                    'code' => 'planet.jupiter.largest_diameter',
                    'question' => 'Planet dengan diameter terbesar adalah?',
                    'options' => ['Neptunus', 'Jupiter', 'Uranus', 'Saturnus'],
                    'correct_index' => 1,
                    'explanation' => 'Jupiter adalah planet terbesar dengan diameter sekitar 142.984 km.',
                ],
                [
                    'code' => 'planet.jupiter.gravity',
                    'question' => 'Planet dengan gravitasi permukaan terbesar adalah?',
                    'options' => ['Neptunus', 'Saturnus', 'Bumi', 'Jupiter'],
                    'correct_index' => 3,
                    'explanation' => 'Gravitasi Jupiter sekitar 24,8 m/s2, terbesar di tata surya.',
                ],
                [
                    'code' => 'planet.jupiter.diameter',
                    'question' => 'Berapa diameter Jupiter?',
                    'options' => ['142.984 km', '12.104 km', '4.879 km', '12.756 km'],
                    'correct_index' => 0,
                    'explanation' => 'Diameter Jupiter sekitar 142.984 km.',
                ],
            ],
            'saturn' => [
                [
                    'code' => 'planet.saturn.moons',
                    'question' => 'Planet dengan jumlah bulan terbanyak menurut dataset adalah?',
                    'options' => [
                        'Neptunus (14 bulan)',
                        'Saturnus (82 bulan)',
                        'Uranus (27 bulan)',
                        'Jupiter (79 bulan)',
                    ],
                    'correct_index' => 1,
                    'explanation' => 'Menurut dataset aplikasi, Saturnus memiliki 82 bulan.',
                ],
                [
                    'code' => 'planet.saturn.diameter',
                    'question' => 'Berapa diameter Saturnus?',
                    'options' => ['12.756 km', '120.536 km', '4.879 km', '12.104 km'],
                    'correct_index' => 1,
                    'explanation' => 'Diameter Saturnus sekitar 120.536 km.',
                ],
            ],
            'uranus' => [
                [
                    'code' => 'planet.uranus.diameter',
                    'question' => 'Berapa diameter Uranus?',
                    'options' => ['4.879 km', '12.756 km', '12.104 km', '51.118 km'],
                    'correct_index' => 3,
                    'explanation' => 'Diameter Uranus sekitar 51.118 km.',
                ],
            ],
            'neptune' => [
                [
                    'code' => 'planet.neptune.farthest',
                    'question' => 'Planet yang paling jauh dari Matahari adalah?',
                    'options' => ['Jupiter', 'Saturnus', 'Uranus', 'Neptunus'],
                    'correct_index' => 3,
                    'explanation' => 'Neptunus adalah planet dengan orbit terjauh dari Matahari.',
                ],
                [
                    'code' => 'planet.neptune.diameter',
                    'question' => 'Berapa diameter Neptunus?',
                    'options' => ['12.756 km', '12.104 km', '49.528 km', '4.879 km'],
                    'correct_index' => 2,
                    'explanation' => 'Diameter Neptunus sekitar 49.528 km.',
                ],
            ],
        ];
    }

    /**
     * @return array<int, array<string, mixed>>
     */
    private function triviaQuestions(): array
    {
        return [
            [
                'code' => 'trivia.largest_planet',
                'question' => 'Planet terbesar di tata surya adalah?',
                'options' => ['Mars', 'Jupiter', 'Saturnus', 'Neptunus'],
                'correct_index' => 1,
                'explanation' => 'Jupiter adalah planet terbesar dengan diameter sekitar 143.000 km.',
            ],
            [
                'code' => 'trivia.red_planet',
                'question' => 'Planet merah dikenal sebagai?',
                'options' => ['Venus', 'Mars', 'Merkurius', 'Jupiter'],
                'correct_index' => 1,
                'explanation' => 'Mars disebut planet merah karena oksida besi di permukaannya.',
            ],
            [
                'code' => 'trivia.famous_rings',
                'question' => 'Planet dengan cincin paling terkenal?',
                'options' => ['Uranus', 'Neptunus', 'Saturnus', 'Jupiter'],
                'correct_index' => 2,
                'explanation' => 'Saturnus memiliki cincin paling mencolok dan terang.',
            ],
            [
                'code' => 'trivia.closest_sun',
                'question' => 'Planet terdekat dengan Matahari?',
                'options' => ['Venus', 'Merkurius', 'Bumi', 'Mars'],
                'correct_index' => 1,
                'explanation' => 'Merkurius adalah planet terdekat dengan Matahari.',
            ],
            [
                'code' => 'trivia.thick_atmosphere',
                'question' => 'Planet yang memiliki atmosfer tebal?',
                'options' => ['Merkurius', 'Venus', 'Bumi', 'Mars'],
                'correct_index' => 1,
                'explanation' => 'Venus memiliki atmosfer tebal dari karbon dioksida.',
            ],
            [
                'code' => 'trivia.match_thick_atmosphere',
                'question' => 'Pada planet apa atmosfer tebal?',
                'options' => ['Mars', 'Jupiter', 'Saturnus', 'Uranus'],
                'correct_index' => 1,
                'explanation' => 'Jupiter memiliki atmosfer tebal dari hidrogen dan helium.',
            ],
            [
                'code' => 'trivia.match_red_surface',
                'question' => 'Pada planet apa surface merah?',
                'options' => ['Venus', 'Mars', 'Merkurius', 'Jupiter'],
                'correct_index' => 1,
                'explanation' => 'Mars disebut planet merah karena oksida besi di permukaannya.',
            ],
            [
                'code' => 'trivia.match_rings',
                'question' => 'Pada planet apa terdapat cincin?',
                'options' => ['Uranus', 'Neptunus', 'Saturnus', 'Jupiter'],
                'correct_index' => 2,
                'explanation' => 'Saturnus memiliki cincin paling mencolok dan terang.',
            ],
            [
                'code' => 'trivia.jupiter_moons',
                'question' => 'Benar: Jupiter memiliki 79 bulan yang tercatat.',
                'options' => ['Benar', 'Salah'],
                'correct_index' => 0,
                'explanation' => 'Menurut dataset aplikasi, Jupiter memiliki 79 bulan yang tercatat.',
            ],
            [
                'code' => 'trivia.venus_closest_earth',
                'question' => 'Benar: Venus adalah planet terdekat dari Bumi.',
                'options' => ['Benar', 'Salah'],
                'correct_index' => 0,
                'explanation' => 'Benar. Venus adalah planet yang paling dekat dengan Bumi.',
            ],
        ];
    }
}
