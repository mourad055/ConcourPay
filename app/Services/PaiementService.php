<?php

namespace App\Services;

use App\Models\Inscription;
use App\Models\Paiement;
use App\Models\TransactionMobileMoney;
use App\Models\FournisseurMobileMoney;
use App\Enums\StatutPaiement;
use App\Contracts\AgregateurInterface;
use App\Exceptions\Paiement\PaiementImpossibleException;
use App\Exceptions\Paiement\WebhookSignatureException;
use Illuminate\Support\Str;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

class PaiementService
{
    public function __construct(
        private AgregateurInterface $agregateur
    ) {}

    public function initier(Inscription $inscription, string $telephone): Paiement
    {
        return DB::transaction(function () use ($inscription, $telephone) {
            $paiement = Paiement::where('inscription_id', $inscription->id)->first();

            if ($paiement && $paiement->statut === StatutPaiement::CONFIRME) {
                throw PaiementImpossibleException::make();
            }

            if ($paiement && $paiement->statut === StatutPaiement::EN_ATTENTE) {
                return $paiement;
            }

            $fournisseur = $this->detecterFournisseur($telephone);
            if (!$fournisseur) {
                throw PaiementImpossibleException::make();
            }

            $frais = $this->calculerFrais($inscription->montant, $fournisseur);
            $montantTotal = bcadd($inscription->montant, $frais, 2);

            $paiement = new Paiement();
            $paiement->inscription_id = $inscription->id;
            $paiement->moyen_paiement_id = null;
            $paiement->montant = $inscription->montant;
            $paiement->frais = $frais;
            $paiement->montant_total = $montantTotal;
            $paiement->statut = StatutPaiement::EN_ATTENTE;
            $paiement->date_demande = now();
            $paiement->save();

            event(new \App\Events\PaiementInitie($paiement));

            $this->appelerAgregateurAPI($paiement, $telephone, $fournisseur);

            return $paiement->fresh();
        });
    }

    public function confirmerViaWebhook(string $payload, string $signature): void
    {
        if (!$this->agregateur->verifierSignatureWebhook($payload, $signature)) {
            throw WebhookSignatureException::make();
        }

        $donnees = json_decode($payload, true);
        $referenceExterne = $donnees['reference_externe'] ?? null;

        if (!$referenceExterne) {
            Log::warning('Webhook invalide : pas de reference_externe');
            return;
        }

        DB::transaction(function () use ($donnees, $referenceExterne) {
            $transaction = TransactionMobileMoney::where('reference_externe', $referenceExterne)
                ->lockForUpdate()
                ->first();

            if (!$transaction) {
                Log::warning('Transaction non trouvée', ['reference_externe' => $referenceExterne]);
                return;
            }

            $statut = $donnees['statut'] ?? 'ECHOUEE';

            $transaction->update([
                'statut' => $statut,
                'code_reponse' => $donnees['code_reponse'] ?? null,
                'message_reponse' => $donnees['message_reponse'] ?? null,
                'payload_webhook' => $donnees,
                'date_confirmation' => now(),
            ]);

            if ($statut === 'CONFIRMEE') {
                $paiement = $transaction->paiement;
                $paiement->update([
                    'statut' => StatutPaiement::CONFIRME,
                    'date_confirmation' => now(),
                ]);

                $inscription = $paiement->inscription;
                $inscription->update(['statut' => \App\Enums\StatutInscription::CONFIRMEE]);

                event(new \App\Events\PaiementConfirme($paiement, $transaction));
            } else {
                $paiement = $transaction->paiement;
                $paiement->update(['statut' => StatutPaiement::ECHOUE]);
            }
        });
    }

    public function obtenir(int $id): Paiement
    {
        return Paiement::with(['inscription', 'transactionMobileMoney'])->findOrFail($id);
    }

    private function detecterFournisseur(string $telephone): ?FournisseurMobileMoney
    {
        $telephone = preg_replace('/[^\d]/', '', $telephone);
        $prefix = substr($telephone, -9, 3);

        return FournisseurMobileMoney::where('est_actif', true)
            ->get()
            ->first(function ($fournisseur) use ($prefix) {
                return in_array($prefix, $fournisseur->prefixes ?? []);
            });
    }

    private function calculerFrais(string $montant, FournisseurMobileMoney $fournisseur): string
    {
        $taux = match ($fournisseur->code) {
            'MTN' => 0.03,
            'ORANGE' => 0.025,
            'MOOV' => 0.025,
            default => 0.03,
        };

        return bcmul($montant, (string)$taux, 2);
    }

    private function appelerAgregateurAPI(Paiement $paiement, string $telephone, FournisseurMobileMoney $fournisseur): void
    {
        try {
            $reponse = $this->agregateur->initierPaiement([
                'montant' => $paiement->montant_total,
                'telephone' => $telephone,
                'canal' => $fournisseur->code,
                'reference_interne' => Str::uuid(),
            ]);

            if ($reponse['success']) {
                TransactionMobileMoney::create([
                    'paiement_id' => $paiement->id,
                    'fournisseur_id' => $fournisseur->id,
                    'numero_telephone' => $telephone,
                    'reference_externe' => $reponse['reference_externe'],
                    'statut' => StatutPaiement::EN_ATTENTE,
                    'date_initiation' => now(),
                ]);
            }
        } catch (\Exception $e) {
            Log::error('Erreur appel API Agrégateur', [
                'paiement_id' => $paiement->id,
                'error' => $e->getMessage(),
            ]);
            throw $e;
        }
    }
}
