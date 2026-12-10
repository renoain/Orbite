<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\V1\PlanetController;
use App\Http\Controllers\Api\V1\InteriorLayerController;

Route::prefix('v1')->group(function () {
    Route::get('/planets', [PlanetController::class, 'index']);
    Route::get('/planets/{id}', [PlanetController::class, 'show']);
    Route::get('/planets/{id}/layers', [PlanetController::class, 'layers']);
});

Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:sanctum');