<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Concours extends Model
{
    use HasFactory;

    protected $table = 'concours';

    protected $guarded = [];

    protected $casts = [
        'date_ouverture' => 'date',
        'date_cloture' => 'date',
        'montant_inscription' => 'decimal:2',
        'est_actif' => 'boolean',
    ];

    public function inscriptions(): HasMany
    {
        return $this->hasMany(Inscription::class);
    }

    public function estOuvert(): bool
    {
        return $this->est_actif && now()->between($this->date_ouverture, $this->date_cloture);
    }
}
