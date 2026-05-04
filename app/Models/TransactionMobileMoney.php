<?php

namespace App\Models;

use App\Enums\StatutPaiement;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class TransactionMobileMoney extends Model
{
    use HasFactory;

    protected $table = 'transactions_mobile_money';

    protected $guarded = [];

    protected $casts = [
        'statut' => StatutPaiement::class,
        'payload_webhook' => 'array',
        'date_initiation' => 'datetime',
        'date_confirmation' => 'datetime',
    ];

    public function paiement(): BelongsTo
    {
        return $this->belongsTo(Paiement::class);
    }

    public function fournisseur(): BelongsTo
    {
        return $this->belongsTo(FournisseurMobileMoney::class, 'fournisseur_id');
    }
}
