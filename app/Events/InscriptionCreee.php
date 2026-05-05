<?php

namespace App\Events;

use App\Models\Inscription;
use Illuminate\Foundation\Events\Dispatchable;
use Illuminate\Queue\SerializesModels;

class InscriptionCreee
{
    use Dispatchable, SerializesModels;

    public function __construct(public Inscription $inscription) {}
}
