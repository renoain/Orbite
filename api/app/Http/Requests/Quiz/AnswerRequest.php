<?php

namespace App\Http\Requests\Quiz;

use Illuminate\Foundation\Http\FormRequest;

class AnswerRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'question_id' => ['required', 'integer', 'exists:quiz_questions,id'],
            'choice_index' => ['required', 'integer', 'min:0'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'question_id.required' => 'ID pertanyaan wajib diisi.',
            'question_id.exists' => 'Pertanyaan tidak ditemukan.',
            'choice_index.required' => 'Pilihan jawaban wajib diisi.',
            'choice_index.min' => 'Pilihan jawaban tidak valid.',
        ];
    }
}
