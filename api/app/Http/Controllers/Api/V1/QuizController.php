<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Quiz\AnswerRequest;
use App\Models\QuizQuestion;
use App\Models\User;
use App\Models\UserQuestionProgress;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class QuizController extends Controller
{
    public function planet(Request $request, string $planetId): JsonResponse
    {
        $questions = QuizQuestion::query()
            ->where('scope', QuizQuestion::SCOPE_PLANET)
            ->where('planet_id', $planetId)
            ->orderBy('order')
            ->orderBy('id')
            ->get();

        if ($questions->isEmpty()) {
            return response()->json([
                'message' => 'Kuis planet belum tersedia.',
            ], 404);
        }

        return response()->json([
            'data' => [
                'planet_id' => $planetId,
                'total' => $questions->count(),
                'questions' => $questions->map->toPublicArray()->values(),
                'progress' => $this->progressFor(
                    $request->user('sanctum'),
                    QuizQuestion::SCOPE_PLANET,
                    $planetId
                ),
            ],
        ]);
    }

    public function trivia(Request $request): JsonResponse
    {
        $questions = QuizQuestion::query()
            ->where('scope', QuizQuestion::SCOPE_TRIVIA)
            ->orderBy('order')
            ->orderBy('id')
            ->get();

        return response()->json([
            'data' => [
                'total' => $questions->count(),
                'questions' => $questions->map->toPublicArray()->values(),
                'progress' => $this->progressFor(
                    $request->user('sanctum'),
                    QuizQuestion::SCOPE_TRIVIA,
                    null
                ),
            ],
        ]);
    }

    public function answer(AnswerRequest $request): JsonResponse
    {
        $question = QuizQuestion::findOrFail($request->integer('question_id'));
        $choice = $request->integer('choice_index');

        if ($choice >= count($question->options)) {
            return response()->json([
                'message' => 'Pilihan jawaban tidak valid.',
            ], 422);
        }

        $correct = $choice === $question->correct_index;
        $user = $request->user('sanctum');

        if ($user instanceof User) {
            $progress = UserQuestionProgress::firstOrNew([
                'user_id' => $user->id,
                'question_id' => $question->id,
            ]);
            $progress->attempts = ($progress->attempts ?? 0) + 1;
            $progress->is_correct = ($progress->is_correct ?? false) || $correct;
            $progress->last_answered_at = now();
            $progress->save();
        }

        return response()->json([
            'data' => [
                'question_id' => $question->id,
                'correct' => $correct,
                'correct_index' => $question->correct_index,
                'explanation' => $question->explanation,
                'scope' => $question->scope,
                'planet_id' => $question->planet_id,
                'progress' => $user instanceof User
                    ? $this->progressFor($user, $question->scope, $question->planet_id)
                    : null,
            ],
        ]);
    }

    /**
     * @return array<string, mixed>|null
     */
    private function progressFor(
        ?User $user,
        string $scope,
        ?string $planetId
    ): ?array {
        if (! $user instanceof User) {
            return null;
        }

        $query = QuizQuestion::query()->where('scope', $scope);
        if ($planetId !== null) {
            $query->where('planet_id', $planetId);
        }

        $questionIds = $query->pluck('id');
        $total = $questionIds->count();

        $correctIds = UserQuestionProgress::query()
            ->where('user_id', $user->id)
            ->where('is_correct', true)
            ->whereIn('question_id', $questionIds)
            ->pluck('question_id')
            ->map(fn ($id) => (int) $id)
            ->values()
            ->all();

        return [
            'total' => $total,
            'correct' => count($correctIds),
            'completed' => $total > 0 && count($correctIds) === $total,
            'completed_question_ids' => $correctIds,
        ];
    }
}
