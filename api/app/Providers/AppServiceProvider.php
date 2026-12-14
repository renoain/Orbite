<?php

namespace App\Providers;

use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        RateLimiter::for('login', fn (Request $request) => [
            Limit::perMinute(5)
                ->by($request->input('email').'|'.$request->ip())
                ->response(fn () => response()->json([
                    'message' => 'Terlalu banyak percobaan. Coba lagi sebentar lagi.',
                ], 429)),
        ]);

        RateLimiter::for('register', fn (Request $request) => [
            Limit::perMinute(10)
                ->by($request->ip())
                ->response(fn () => response()->json([
                    'message' => 'Terlalu banyak percobaan. Coba lagi sebentar lagi.',
                ], 429)),
        ]);

        RateLimiter::for('quiz-answers', fn (Request $request) => [
            Limit::perMinute(60)
                ->by($request->user('sanctum')?->id ?? $request->ip())
                ->response(fn () => response()->json([
                    'message' => 'Terlalu banyak jawaban. Coba lagi sebentar lagi.',
                ], 429)),
        ]);
    }
}
