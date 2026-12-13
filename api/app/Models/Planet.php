<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Planet extends Model
{
    use HasFactory, HasUuids;

    protected $fillable = [
        'name',
        'name_id',
        'description',
        'fun_fact',
        'image_url',
        'order',
        'distance',
        'diameter_km',
        'day_length_hours',
        'orbital_period_days',
        'moons',
        'gravity',
        'mean_temperature_c',
        'texture_url',
    ];

    public function interiorLayers()
    {
        return $this->hasMany(InteriorLayer::class);
    }
}
