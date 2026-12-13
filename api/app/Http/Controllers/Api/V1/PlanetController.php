<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\Planet;

class PlanetController extends Controller
{
    /**
     * Get a list of planets.
     */
    public function index()
    {
        $planets = Planet::orderBy('order')->get();

        return response()->json([
            'data' => $planets->map(fn (Planet $planet) => $this->transform($planet)),
        ]);
    }

    /**
     * Get a single planet by ID.
     */
    public function show(string $id)
    {
        $planet = Planet::with('interiorLayers')->findOrFail($id);

        return response()->json([
            'data' => $this->transform($planet) + [
                'atmosphere' => $planet->description,
                'surface_temp' => '',
            ],
        ]);
    }

    /**
     * Get interior layers for a planet.
     */
    public function layers(string $id)
    {
        $planet = Planet::findOrFail($id);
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

    private function transform(Planet $planet): array
    {
        return [
            'id' => $planet->id,
            'name' => $planet->name,
            'name_id' => $planet->name_id,
            'order' => $planet->order,
            'description' => $planet->description,
            'fun_fact' => $planet->fun_fact,
            'image_url' => $planet->image_url,
            'texture_url' => $planet->texture_url,
            'distance' => $planet->distance,
            'diameter_km' => $planet->diameter_km,
            'day_length_hours' => $planet->day_length_hours,
            'orbital_period_days' => $planet->orbital_period_days,
            'moons' => $planet->moons,
            'gravity' => $planet->gravity,
            'mean_temperature_c' => $planet->mean_temperature_c,
        ];
    }
}
