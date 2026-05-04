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
        Schema::create('paiements', function (Blueprint $table) {
            $table->id();
            $table->foreignId('inscription_id')->unique()->constrained('inscriptions')->onDelete('cascade');
            $table->foreignId('moyen_paiement_id')->nullable()->constrained('moyens_paiement')->nullOnDelete();
            $table->decimal('montant', 10, 2);
            $table->decimal('frais', 10, 2)->default(0);
            $table->decimal('montant_total', 10, 2);
            $table->string('statut')->default('EN_ATTENTE');
            $table->timestamp('date_demande')->useCurrent();
            $table->timestamp('date_confirmation')->nullable();
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('paiements');
    }
};
