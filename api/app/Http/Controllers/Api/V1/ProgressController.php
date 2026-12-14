<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\UserProgress;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ProgressController extends Controller
{
    public function passport(Request $request): JsonResponse
    {
        return response()->json([
            'data' => [
                'planet_ids' => $this->exploredPlanetIds($request),
            ],
        ]);
    }

    public function markPassport(Request $request): JsonResponse
    {
        $data = $request->validate([
            'planet_id' => ['required', 'string', 'exists:planets,name_id'],
        ]);

        UserProgress::updateOrCreate(
            [
                'user_id' => $request->user()->id,
                'planet_id' => $data['planet_id'],
            ],
            [
                'is_completed' => true,
                'last_explored_at' => now(),
            ]
        );

        return response()->json([
            'data' => [
                'planet_ids' => $this->exploredPlanetIds($request),
            ],
        ]);
    }

    /**
     * @return array<int, string>
     */
    private function exploredPlanetIds(Request $request): array
    {
        return UserProgress::query()
            ->where('user_id', $request->user()->id)
            ->where('is_completed', true)
            ->orderBy('last_explored_at')
            ->pluck('planet_id')
            ->values()
            ->all();
    }
}
