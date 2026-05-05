<?php

namespace App\Services;

use App\Models\Inscription;
use App\Models\Candidat;
use App\Models\Concours;
use App\Enums\StatutInscription;
use App\Exceptions\Inscription\ConcoursFermeException;
use App\Exceptions\Inscription\InscriptionDoublonException;
use Illuminate\Support\Str;

class InscriptionService
{
    public function creer(Candidat $candidat, Concours $concours, array $donnees = []): Inscription
    {
        if (!$concours->estOuvert()) {
            throw ConcoursFermeException::make();
        }

        $existante = Inscription::where('candidat_id', $candidat->id)
            ->where('concours_id', $concours->id)
            ->exists();

        if ($existante) {
            throw InscriptionDoublonException::make();
        }

        $inscription = new Inscription();
        $inscription->candidat_id = $candidat->id;
        $inscription->concours_id = $concours->id;
        $inscription->numero_inscription = $this->genererNumeroInscription();
        $inscription->montant = $concours->montant_inscription;
        $inscription->statut = StatutInscription::EN_ATTENTE;
        $inscription->date_inscription = now();
        $inscription->save();

        event(new \App\Events\InscriptionCreee($inscription));

        return $inscription;
    }

    public function changerStatut(Inscription $inscription, StatutInscription $statut): void
    {
        if ($inscription->statut === $statut) {
            return;
        }

        $inscription->update(['statut' => $statut]);

        if ($statut === StatutInscription::CONFIRMEE) {
            event(new \App\Events\InscriptionPayee($inscription, $inscription->paiement));
        }
    }

    public function obtenir(int $id): Inscription
    {
        return Inscription::findOrFail($id);
    }

    public function obtenirParCandidat(Candidat $candidat): \Illuminate\Database\Eloquent\Collection
    {
        return Inscription::where('candidat_id', $candidat->id)
            ->with(['concours', 'paiement'])
            ->get();
    }

    private function genererNumeroInscription(): string
    {
        do {
            $numero = strtoupper(Str::random(3)) . '-' . date('Y') . '-' . str_pad(rand(0, 99999), 5, '0', STR_PAD_LEFT);
        } while (Inscription::where('numero_inscription', $numero)->exists());

        return $numero;
    }
}
