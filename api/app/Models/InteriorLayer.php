<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class InteriorLayer extends Model
{
    use HasFactory, HasUuids;

    protected $fillable = [
        'planet_id',
        'layer_name',
        'description',
        'depth_km',
        'temperature_c',
        'image_url',
        'fun_fact',
    ];

    public function planet()
    {
        return $this->belongsTo(Planet::class);
    }
}
