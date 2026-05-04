<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class FournisseurMobileMoney extends Model
{
    use HasFactory;

    protected $table = 'fournisseurs_mobile_money';

    protected $guarded = [];

    protected $casts = [
        'prefixes' => 'array',
        'est_actif' => 'boolean',
    ];

    public function transactions(): HasMany
    {
        return $this->hasMany(TransactionMobileMoney::class, 'fournisseur_id');
    }
}
