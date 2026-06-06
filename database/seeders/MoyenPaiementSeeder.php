<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class MoyenPaiementSeeder extends Seeder
{
    public function run(): void
    {
        DB::table('moyens_paiement')->insert([
            [
                'libelle' => 'Orange Money',
                'code' => 'orange_money',
                'description' => 'Paiement via Orange Money',
                'est_actif' => 1,
                'created_at' => now(),
                'updated_at' => now(),
            ],
            [
                'libelle' => 'MTN Mobile Money',
                'code' => 'mtn_momo',
                'description' => 'Paiement via MTN MoMo',
                'est_actif' => 1,
                'created_at' => now(),
                'updated_at' => now(),
            ],
        ]);
    }
}
