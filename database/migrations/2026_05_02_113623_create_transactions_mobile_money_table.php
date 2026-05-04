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
        Schema::create('transactions_mobile_money', function (Blueprint $table) {
            $table->id();
            $table->foreignId('paiement_id')->unique()->constrained('paiements')->onDelete('cascade');
            $table->foreignId('fournisseur_id')->constrained('fournisseurs_mobile_money')->onDelete('cascade');
            $table->string('numero_telephone', 20);
            $table->string('reference_externe', 100)->unique()->nullable();
            $table->string('statut')->default('INITIEE');
            $table->string('code_reponse', 20)->nullable();
            $table->string('message_reponse', 255)->nullable();
            $table->json('payload_webhook')->nullable();
            $table->timestamp('date_initiation')->useCurrent();
            $table->timestamp('date_confirmation')->nullable();
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('transactions_mobile_money');
    }
};
