<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class FournisseurMobileMoneySeeder extends Seeder
{
    public function run(): void
    {
        DB::table('fournisseurs_mobile_money')->insert([
            [
                'nom' => 'Orange Money Cameroun',
                'code' => 'OM_CM',
                'prefixes' => json_encode(['690','691','692','693','694','695','696','697','698','699']),
                'est_actif' => 1,
                'created_at' => now(),
                'updated_at' => now(),
            ],
            [
                'nom' => 'MTN Mobile Money Cameroun',
                'code' => 'MTN_CM',
                'prefixes' => json_encode(['650','651','652','653','654','655','670','671','672','673','674','675','676','677','678','679']),
                'est_actif' => 1,
                'created_at' => now(),
                'updated_at' => now(),
            ],
        ]);
    }
}
