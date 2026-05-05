<?php

namespace App\Services;

use App\Models\Inscription;
use App\Models\Concours;
use App\Models\Paiement;
use App\Enums\StatutInscription;
use App\Enums\StatutPaiement;
use App\Exceptions\Inscription\ConcoursFermeException;
use App\Exceptions\Inscription\InscriptionDoublonException;
use App\Events\InscriptionCreee;

class InscriptionService
{
    public function creer(array $data): Inscription
    {
        $concours = Concours::findOrFail($data['concours_id']);

        if (!$concours->estOuvert()) {
            throw ConcoursFermeException::make();
        }

        $doublon = Inscription::where('candidat_id', $data['candidat_id'])
            ->where('concours_id', $data['concours_id'])
            ->exists();

        if ($doublon) {
            throw InscriptionDoublonException::make();
        }

        $numeroInscription = 'CP-' . date('Y') . '-'
            . str_pad(Inscription::count() + 1, 5, '0', STR_PAD_LEFT);

        $inscription = Inscription::create([
            'candidat_id' => $data['candidat_id'],
            'concours_id' => $data['concours_id'],
            'numero_inscription' => $numeroInscription,
            'statut' => StatutInscription::EN_ATTENTE->value,
            'montant' => $concours->montant_inscription,
            'date_inscription' => now(),
        ]);

        Paiement::create([
            'inscription_id' => $inscription->id,
            'montant' => $concours->montant_inscription,
            'frais' => 0,
            'montant_total' => $concours->montant_inscription,
            'statut' => StatutPaiement::EN_ATTENTE->value,
            'date_demande' => now(),
        ]);

        InscriptionCreee::dispatch($inscription);

        return $inscription->load(['paiement', 'concours', 'candidat']);
    }
}
