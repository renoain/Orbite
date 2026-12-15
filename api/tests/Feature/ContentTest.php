<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ContentTest extends TestCase
{
    use RefreshDatabase;

    public function test_zodiac_returns_expected_shape_for_planet(): void
    {
        $response = $this->getJson('/api/v1/quizzes/zodiac?planet_id=mars');

        $response->assertOk()
            ->assertJsonPath('data.planet_id', 'mars')
            ->assertJsonStructure([
                'data' => [
                    'planet_id',
                    'sign',
                    'element',
                    'traits',
                ],
            ]);
    }

    public function test_zodiac_defaults_to_earth_for_unknown_planet(): void
    {
        $response = $this->getJson('/api/v1/quizzes/zodiac?planet_id=unknown');

        $response->assertOk()
            ->assertJsonPath('data.planet_id', 'unknown')
            ->assertJsonPath('data.sign', 'Life');
    }

    public function test_daily_fact_returns_expected_shape_for_planet(): void
    {
        $response = $this->getJson('/api/v1/quizzes/daily-fact?planet_id=neptune');

        $response->assertOk()
            ->assertJsonPath('data.planet_id', 'neptune')
            ->assertJsonStructure([
                'data' => [
                    'planet_id',
                    'fact',
                ],
            ]);
    }

    public function test_daily_fact_defaults_to_earth_for_unknown_planet(): void
    {
        $response = $this->getJson('/api/v1/quizzes/daily-fact?planet_id=unknown');

        $response->assertOk()
            ->assertJsonPath('data.planet_id', 'unknown');

        $this->assertNotEmpty($response->json('data.fact'));
    }
}
