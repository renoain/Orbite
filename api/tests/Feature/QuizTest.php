<?php

namespace Tests\Feature;

use App\Models\QuizQuestion;
use App\Models\User;
use Database\Seeders\PlanetSeeder;
use Database\Seeders\QuizQuestionSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class QuizTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(PlanetSeeder::class);
        $this->seed(QuizQuestionSeeder::class);
    }

    public function test_planet_quiz_does_not_expose_answer_keys(): void
    {
        $response = $this->getJson('/api/v1/planets/mercury/quiz');

        $response->assertOk()
            ->assertJsonPath('data.planet_id', 'mercury')
            ->assertJsonPath('data.total', 3)
            ->assertJsonStructure([
                'data' => [
                    'questions' => [
                        ['id', 'question', 'options'],
                    ],
                ],
            ]);

        $first = $response->json('data.questions.0');
        $this->assertArrayNotHasKey('correct_index', $first);
        $this->assertArrayNotHasKey('explanation', $first);
        $this->assertNull($response->json('data.progress'));
    }

    public function test_trivia_quiz_lists_all_questions_without_answer_keys(): void
    {
        $response = $this->getJson('/api/v1/quizzes/trivia');

        $response->assertOk()->assertJsonPath('data.total', 10);

        $first = $response->json('data.questions.0');
        $this->assertArrayHasKey('id', $first);
        $this->assertArrayHasKey('options', $first);
        $this->assertArrayNotHasKey('correct_index', $first);
        $this->assertArrayNotHasKey('explanation', $first);
    }

    public function test_guest_answer_is_scored_without_saving_progress(): void
    {
        $question = QuizQuestion::where('code', 'trivia.largest_planet')->firstOrFail();

        $response = $this->postJson('/api/v1/quizzes/answers', [
            'question_id' => $question->id,
            'choice_index' => 1,
        ]);

        $response->assertOk()
            ->assertJsonPath('data.correct', true)
            ->assertJsonPath('data.correct_index', 1)
            ->assertJsonPath('data.progress', null);

        $this->assertNotEmpty($response->json('data.explanation'));
        $this->assertDatabaseCount('user_question_progress', 0);
    }

    public function test_authenticated_answer_saves_question_progress(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->plainTextToken;
        $question = QuizQuestion::where('code', 'trivia.largest_planet')->firstOrFail();

        $response = $this->withHeader('Authorization', 'Bearer '.$token)
            ->postJson('/api/v1/quizzes/answers', [
                'question_id' => $question->id,
                'choice_index' => 1,
            ]);

        $response->assertOk()
            ->assertJsonPath('data.correct', true)
            ->assertJsonPath('data.progress.total', 10)
            ->assertJsonPath('data.progress.correct', 1)
            ->assertJsonPath('data.progress.completed', false);

        $this->assertDatabaseHas('user_question_progress', [
            'user_id' => $user->id,
            'question_id' => $question->id,
            'is_correct' => true,
            'attempts' => 1,
        ]);
    }

    public function test_wrong_answer_is_recorded_as_incorrect(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->plainTextToken;
        $question = QuizQuestion::where('code', 'trivia.largest_planet')->firstOrFail();

        $this->withHeader('Authorization', 'Bearer '.$token)
            ->postJson('/api/v1/quizzes/answers', [
                'question_id' => $question->id,
                'choice_index' => 0,
            ])
            ->assertOk()
            ->assertJsonPath('data.correct', false)
            ->assertJsonPath('data.progress.correct', 0);

        $this->assertDatabaseHas('user_question_progress', [
            'user_id' => $user->id,
            'question_id' => $question->id,
            'is_correct' => false,
        ]);
    }

    public function test_choice_index_must_be_within_options(): void
    {
        $question = QuizQuestion::where('code', 'trivia.largest_planet')->firstOrFail();

        $this->postJson('/api/v1/quizzes/answers', [
            'question_id' => $question->id,
            'choice_index' => 99,
        ])->assertUnprocessable()
            ->assertJsonPath('message', 'Pilihan jawaban tidak valid.');
    }

    public function test_passport_requires_authentication(): void
    {
        $this->getJson('/api/v1/me/passport')->assertUnauthorized();
        $this->postJson('/api/v1/me/passport', ['planet_id' => 'Bumi'])
            ->assertUnauthorized();
    }

    public function test_mark_passport_persists_explored_planet(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->plainTextToken;

        $this->withHeader('Authorization', 'Bearer '.$token)
            ->postJson('/api/v1/me/passport', ['planet_id' => 'Bumi'])
            ->assertOk()
            ->assertJsonPath('data.planet_ids', ['Bumi']);

        $this->assertDatabaseHas('user_progress', [
            'user_id' => $user->id,
            'planet_id' => 'Bumi',
            'is_completed' => true,
        ]);

        $this->withHeader('Authorization', 'Bearer '.$token)
            ->getJson('/api/v1/me/passport')
            ->assertOk()
            ->assertJsonPath('data.planet_ids', ['Bumi']);
    }

    public function test_mark_passport_rejects_unknown_planet(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->plainTextToken;

        $this->withHeader('Authorization', 'Bearer '.$token)
            ->postJson('/api/v1/me/passport', ['planet_id' => 'pluto'])
            ->assertUnprocessable()
            ->assertJsonValidationErrors('planet_id');
    }
}
