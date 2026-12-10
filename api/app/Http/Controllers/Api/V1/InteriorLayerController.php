<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\InteriorLayer;
use Illuminate\Http\Request;

class InteriorLayerController extends Controller
{
    /**
     * Get interior layers for a planet.
     */
    public function show(string $planetId)
    {
        $planet = \App\Models\Planet::findOrFail($planetId);
        $layers = $planet->interiorLayers->transform(function ($layer) {
            return [
                'layer_name' => $layer->layer_name,
                'depth_km' => $layer->depth_km,
                'temperature_c' => $layer->temperature_c,
                'composition' => $layer->description,
                'description' => $layer->description,
                'image_url' => $layer->image_url,
                'fun_fact' => $layer->fun_fact,
            ];
        });

        return response()->json([
            'data' => $layers,
        ]);
    }
}