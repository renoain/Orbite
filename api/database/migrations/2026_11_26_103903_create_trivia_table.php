<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('trivia', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('planet_id');
            $table->text('question');
            $table->json('options');
            $table->char('correct_answer');
            $table->foreign('planet_id')->references('id')->on('planets')->onDelete('cascade');
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('trivia');
    }
};
