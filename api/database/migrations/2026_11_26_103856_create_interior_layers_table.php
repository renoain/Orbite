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
        Schema::create('interior_layers', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('planet_id');
            $table->string('layer_name');
            $table->text('description');
            $table->string('depth_km');
            $table->string('temperature_c');
            $table->string('image_url');
            $table->text('fun_fact');
            $table->foreign('planet_id')->references('id')->on('planets')->onDelete('cascade');
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('interior_layers');
    }
};
