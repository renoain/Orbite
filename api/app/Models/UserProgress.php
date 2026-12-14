<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class UserProgress extends Model
{
    protected $fillable = [
        'user_id',
        'planet_id',
        'is_completed',
        'last_explored_at',
    ];

    protected function casts(): array
    {
        return [
            'is_completed' => 'boolean',
            'last_explored_at' => 'datetime',
        ];
    }
}
