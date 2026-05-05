<?php

namespace App\Events;

use App\Models\Paiement;
use Illuminate\Foundation\Events\Dispatchable;
use Illuminate\Queue\SerializesModels;

class PaiementInitie
{
    use Dispatchable, SerializesModels;

    public function __construct(public Paiement $paiement) {}
}
