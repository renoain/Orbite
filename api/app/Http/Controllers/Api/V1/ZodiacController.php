<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ZodiacController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $planetId = strtolower((string) $request->query('planet_id', 'earth'));

        $zodiacSigns = [
            'mercury' => ['sign' => 'Messenger', 'element' => 'Earth', 'traits' => ['curious', 'analytical', 'communicative']],
            'venus' => ['sign' => 'Beauty', 'element' => 'Earth', 'traits' => ['charming', 'artistic', 'affectionate']],
            'earth' => ['sign' => 'Life', 'element' => 'Earth', 'traits' => ['stable', 'nurturing', 'practical']],
            'mars' => ['sign' => 'Warrior', 'element' => 'Fire', 'traits' => ['energetic', 'courageous', 'impulsive']],
            'jupiter' => ['sign' => 'Expansion', 'element' => 'Fire', 'traits' => ['optimistic', 'generous', 'fortunate']],
            'saturn' => ['sign' => 'Taskmaster', 'element' => 'Earth', 'traits' => ['disciplined', 'responsible', 'structured']],
            'uranus' => ['sign' => 'Rebel', 'element' => 'Air', 'traits' => ['innovative', 'unconventional', 'independent']],
            'neptune' => ['sign' => 'Mystic', 'element' => 'Water', 'traits' => ['imaginative', 'intuitive', 'spiritual']],
            'pluto' => ['sign' => 'Transformer', 'element' => 'Water', 'traits' => ['intense', 'transformative', 'powerful']],
        ];

        $sign = $zodiacSigns[$planetId] ?? $zodiacSigns['earth'];

        return response()->json([
            'data' => [
                'planet_id' => $planetId,
                'sign' => $sign['sign'],
                'element' => $sign['element'],
                'traits' => $sign['traits'],
            ],
        ]);
    }
}
