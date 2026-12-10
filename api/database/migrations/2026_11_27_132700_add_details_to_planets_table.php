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
        Schema::table('planets', function (Blueprint $table) {
            $table->string('name_id')->nullable()->after('name');
            $table->double('distance')->nullable()->after('fun_fact');
            $table->unsignedInteger('diameter_km')->nullable()->after('distance');
            $table->double('day_length_hours')->nullable()->after('diameter_km');
            $table->unsignedInteger('orbital_period_days')->nullable()->after('day_length_hours');
            $table->unsignedInteger('moons')->nullable()->after('orbital_period_days');
            $table->double('gravity')->nullable()->after('moons');
            $table->string('texture_url')->nullable()->after('gravity');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('planets', function (Blueprint $table) {
            $table->dropColumn([
                'name_id',
                'distance',
                'diameter_km',
                'day_length_hours',
                'orbital_period_days',
                'moons',
                'gravity',
                'texture_url',
            ]);
        });
    }
};
