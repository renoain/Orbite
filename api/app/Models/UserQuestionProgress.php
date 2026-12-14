<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class UserQuestionProgress extends Model
{
    protected $fillable = [
        'user_id',
        'question_id',
        'is_correct',
        'attempts',
        'last_answered_at',
    ];

    protected function casts(): array
    {
        return [
            'is_correct' => 'boolean',
            'attempts' => 'integer',
            'last_answered_at' => 'datetime',
        ];
    }
}
