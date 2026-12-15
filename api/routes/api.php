<?php

use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\DailyFactController;
use App\Http\Controllers\Api\V1\PlanetController;
use App\Http\Controllers\Api\V1\ProgressController;
use App\Http\Controllers\Api\V1\QuizController;
use App\Http\Controllers\Api\V1\ZodiacController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {
    Route::get('/planets', [PlanetController::class, 'index']);
    Route::get('/planets/{id}/quiz', [QuizController::class, 'planet']);
    Route::get('/planets/{id}', [PlanetController::class, 'show']);
    Route::get('/planets/{id}/layers', [PlanetController::class, 'layers']);

    Route::get('/quizzes/trivia', [QuizController::class, 'trivia']);
    Route::post('/quizzes/answers', [QuizController::class, 'answer'])
        ->middleware('throttle:quiz-answers');

    Route::get('/quizzes/zodiac', [ZodiacController::class, 'index']);
    Route::get('/quizzes/daily-fact', [DailyFactController::class, 'get']);

    Route::post('/register', [AuthController::class, 'register'])
        ->middleware('throttle:register');
    Route::post('/login', [AuthController::class, 'login'])
        ->middleware('throttle:login');

    Route::middleware('auth:sanctum')->group(function () {
        Route::post('/logout', [AuthController::class, 'logout']);
        Route::get('/me', [AuthController::class, 'me']);
        Route::get('/me/passport', [ProgressController::class, 'passport']);
        Route::post('/me/passport', [ProgressController::class, 'markPassport']);
    });
});

Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:sanctum');
