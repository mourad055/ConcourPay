<?php

namespace App\Services;

use App\Models\Paiement;
use App\Models\RecuPaiement;
use App\Contracts\PDFInterface;

class RecuService
{
    public function __construct(private PDFInterface $pdf) {}

    public function generer(Paiement $paiement): RecuPaiement
    {
        $paiement->load([
            'inscription.candidat',
            'inscription.concours',
        ]);

        $numeroRecu = 'RECU-' . date('Y') . '-'
            . str_pad($paiement->id, 6, '0', STR_PAD_LEFT);

        $fichierPath = $this->pdf->generer('pdf.recu_paiement', [
            'paiement' => $paiement,
            'numero_recu' => $numeroRecu,
            'candidat' => $paiement->inscription->candidat,
            'concours' => $paiement->inscription->concours,
            'inscription' => $paiement->inscription,
        ]);

        return RecuPaiement::create([
            'paiement_id' => $paiement->id,
            'numero_recu' => $numeroRecu,
            'fichier_path' => $fichierPath,
            'date_generation' => now(),
        ]);
    }
}

