<?php

namespace App\Services;

use App\Models\Paiement;
use App\Models\RecuPaiement;
use App\Contracts\PDFInterface;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Str;

class RecuService
{
    public function __construct(
        private PDFInterface $pdf
    ) {}

    public function generer(Paiement $paiement): RecuPaiement
    {
        $recu = $paiement->recuPaiement;

        if ($recu) {
            return $recu;
        }

        try {
            $donnees = $this->preparerDonnees($paiement);
            $cheminFichier = $this->pdf->generer('pdf.recu_paiement', $donnees);

            $recu = new RecuPaiement();
            $recu->paiement_id = $paiement->id;
            $recu->numero_recu = $this->genererNumeroRecu();
            $recu->chemin_fichier = $cheminFichier;
            $recu->date_generation = now();
            $recu->save();

            Log::info('Récépissé généré', [
                'recu_id' => $recu->id,
                'paiement_id' => $paiement->id,
                'chemin' => $cheminFichier,
            ]);

            return $recu;
        } catch (\Exception $e) {
            Log::error('Erreur génération récépissé', [
                'paiement_id' => $paiement->id,
                'error' => $e->getMessage(),
            ]);
            throw $e;
        }
    }

    public function obtenir(int $id): ?RecuPaiement
    {
        return RecuPaiement::find($id);
    }

    public function obtenirParPaiement(Paiement $paiement): ?RecuPaiement
    {
        return $paiement->recuPaiement;
    }

    private function preparerDonnees(Paiement $paiement): array
    {
        $inscription = $paiement->inscription;
        $candidat = $inscription->candidat;
        $concours = $inscription->concours;

        return [
            'numero_recu' => Str::random(10),
            'date_generation' => now()->format('d/m/Y H:i'),
            'candidat' => [
                'nom' => $candidat->nom,
                'prenoms' => $candidat->prenoms,
                'telephone' => $candidat->telephone,
                'email' => $candidat->email,
            ],
            'inscription' => [
                'numero' => $inscription->numero_inscription,
                'concours' => $concours->titre,
                'montant' => number_format($inscription->montant, 2, ',', ' '),
            ],
            'paiement' => [
                'montant' => number_format($paiement->montant, 2, ',', ' '),
                'frais' => number_format($paiement->frais, 2, ',', ' '),
                'total' => number_format($paiement->montant_total, 2, ',', ' '),
                'date' => $paiement->date_confirmation?->format('d/m/Y H:i') ?? now()->format('d/m/Y H:i'),
                'statut' => $paiement->statut->value,
            ],
            'signature' => 'ConcourPay - ' . now()->year,
        ];
    }

    private function genererNumeroRecu(): string
    {
        do {
            $numero = 'REC-' . date('YmdHis') . '-' . Str::random(6);
        } while (RecuPaiement::where('numero_recu', $numero)->exists());

        return $numero;
    }
}
