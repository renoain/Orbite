<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class QuizQuestion extends Model
{
    public const SCOPE_PLANET = 'planet';

    public const SCOPE_TRIVIA = 'trivia';

    protected $fillable = [
        'scope',
        'planet_id',
        'code',
        'question',
        'options',
        'correct_index',
        'explanation',
        'order',
    ];

    protected function casts(): array
    {
        return [
            'options' => 'array',
            'correct_index' => 'integer',
            'order' => 'integer',
        ];
    }

    public function toPublicArray(): array
    {
        return [
            'id' => $this->id,
            'question' => $this->question,
            'options' => array_values($this->options),
        ];
    }
}
