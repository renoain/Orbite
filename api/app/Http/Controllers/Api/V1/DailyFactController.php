<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DailyFactController extends Controller
{
    public function get(Request $request): JsonResponse
    {
        $planetId = strtolower((string) $request->query('planet_id', 'earth'));

        $facts = [
            'mercury' => 'Merkurius bergerak paling cepat mengelilingi Matahari, menyelesaikan orbit dalam 88 hari.',
            'venus' => 'Satu hari di Venus lebih panjang dari setahun Venus: rotasi 243 hari Bumi, orbit 225 hari Bumi.',
            'earth' => 'Bumi satu-satunya planet yang diketahui memiliki air cair di permukaannya.',
            'mars' => 'Olympus Mons di Mars adalah gunung tertinggi di tata surya.',
            'jupiter' => 'Bintik Merah Besar Jupiter adalah badai yang telah berlangsung lebih dari 350 tahun.',
            'saturn' => 'Cincin Saturnus terbuat dari es dan batuan yang memantulkan cahaya Matahari.',
            'uranus' => 'Uranus berotasi miring hampir 98 derajat, seolah menggelinding mengelilingi Matahari.',
            'neptune' => 'Neptunus memiliki angin tercepat di tata surya, mencapai 2.100 km/jam.',
        ];

        return response()->json([
            'data' => [
                'planet_id' => $planetId,
                'fact' => $facts[$planetId] ?? $facts['earth'],
            ],
        ]);
    }
}
