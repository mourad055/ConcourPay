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
        Schema::create('inscriptions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('candidat_id')->constrained('candidats')->onDelete('cascade');
            $table->foreignId('concours_id')->constrained('concours')->onDelete('cascade');
            $table->string('numero_inscription', 30)->unique();
            $table->string('statut')->default('EN_ATTENTE');
            $table->decimal('montant', 10, 2);
            $table->timestamp('date_inscription')->useCurrent();
            $table->timestamps();
            $table->unique(['candidat_id', 'concours_id']);
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('inscriptions');
    }
};
