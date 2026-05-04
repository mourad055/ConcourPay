<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class MoyenPaiement extends Model
{
    use HasFactory;

    protected $table = 'moyens_paiement';

    protected $guarded = [];

    protected $casts = [
        'est_actif' => 'boolean',
    ];

    public function paiements(): HasMany
    {
        return $this->hasMany(Paiement::class);
    }
}
