<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class ConcoursSeeder extends Seeder
{
    public function run(): void
    {
        DB::table('concours')->insert([
            [
                'titre' => "Concours d'entrée GSA/GSI 2026",
                'description' => "Concours d'accès aux filières GSA et GSI",
                'date_ouverture' => now()->format('Y-m-d'),
                'date_cloture' => now()->addDays(30)->format('Y-m-d'),
                'montant_inscription' => 15000,
                'est_actif' => 1,
                'created_at' => now(),
                'updated_at' => now(),
            ],
            [
                'titre' => "Concours d'entrée MLS 2026",
                'description' => "Concours d'accès à la filière MLS",
                'date_ouverture' => now()->format('Y-m-d'),
                'date_cloture' => now()->addDays(30)->format('Y-m-d'),
                'montant_inscription' => 12000,
                'est_actif' => 1,
                'created_at' => now(),
                'updated_at' => now(),
            ],
        ]);
    }
}
