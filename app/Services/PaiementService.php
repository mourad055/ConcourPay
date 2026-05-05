<?php

namespace App\Services;

use App\Models\Paiement;
use App\Models\Inscription;
use App\Models\TransactionMobileMoney;
use App\Models\FournisseurMobileMoney;
use App\Contracts\AgregateurInterface;
use App\Enums\StatutInscription;
use App\Enums\StatutPaiement;
use App\Exceptions\Paiement\PaiementImpossibleException;
use App\Exceptions\Paiement\AgregateurException;
use App\Exceptions\Paiement\WebhookSignatureException;
use App\Events\PaiementInitie;
use App\Events\InscriptionPayee;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

class PaiementService
{
    public function __construct(private AgregateurInterface $agregateur) {}

    public function initier(array $data): Paiement
    {
        $inscription = Inscription::findOrFail($data['inscription_id']);

        if ($inscription->statut !== StatutInscription::EN_ATTENTE) {
            throw PaiementImpossibleException::make();
        }

        $paiement = $inscription->paiement;

        if ($paiement->statut !== StatutPaiement::EN_ATTENTE) {
            throw PaiementImpossibleException::make();
        }

        $prefixe = substr($data['telephone'], 0, 3);
        $fournisseur = FournisseurMobileMoney::where('est_actif', true)
            ->get()
            ->first(function ($f) use ($prefixe) {
                return in_array($prefixe, $f->prefixes);
            });

        $transaction = TransactionMobileMoney::create([
            'paiement_id' => $paiement->id,
            'fournisseur_id' => $fournisseur?->id ?? 1,
            'numero_telephone' => $data['telephone'],
            'statut' => StatutPaiement::INITIEE->value,
            'date_initiation' => now(),
        ]);

        $result = $this->agregateur->initierPaiement([
            'montant' => $paiement->montant_total,
            'telephone' => $data['telephone'],
            'canal' => $data['canal'] ?? 'mobile_money',
            'reference_interne' => 'CP-PAY-' . $paiement->id,
        ]);

        if (!$result['success']) {
            $transaction->update(['statut' => StatutPaiement::ECHEC->value]);
            throw AgregateurException::make();
        }

        $transaction->update([
            'reference_externe' => $result['reference_externe'],
            'statut' => StatutPaiement::EN_ATTENTE->value,
        ]);

        $paiement->update([
            'statut' => StatutPaiement::EN_ATTENTE_VALIDATION->value,
            'moyen_paiement_id' => $data['moyen_paiement_id'],
        ]);

        PaiementInitie::dispatch($paiement);

        return $paiement->load(['inscription', 'transactionMobileMoney']);
    }

    public function traiterWebhook(array $payload, string $signature): void
    {
        if (!$this->agregateur->verifierSignatureWebhook(json_encode($payload), $signature)) {
            throw WebhookSignatureException::make();
        }

        $referenceExterne = $payload['transaction_id'] ?? null;

        if (!$referenceExterne) {
            Log::warning('Webhook reçu sans transaction_id', $payload);
            return;
        }

        $transaction = TransactionMobileMoney::where('reference_externe', $referenceExterne)->first();

        if (!$transaction) {
            Log::warning('Transaction introuvable', ['ref' => $referenceExterne]);
            return;
        }

        if (in_array($transaction->statut, [StatutPaiement::CONFIRMEE, StatutPaiement::ECHEC])) {
            return;
        }

        DB::transaction(function () use ($transaction, $payload) {
            $estSucces = strtoupper($payload['status'] ?? '') === 'SUCCESS';

            $transaction->update([
                'statut' => $estSucces ? StatutPaiement::CONFIRMEE->value : StatutPaiement::ECHEC->value,
                'code_reponse' => $payload['code'] ?? null,
                'message_reponse' => $payload['message'] ?? null,
                'payload_webhook' => json_encode($payload),
                'date_confirmation' => $estSucces ? now() : null,
            ]);

            $paiement = $transaction->paiement;
            $inscription = $paiement->inscription;

            if ($estSucces) {
                $paiement->update([
                    'statut' => StatutPaiement::CONFIRMEE->value,
                    'date_confirmation' => now(),
                ]);
                $inscription->update([
                    'statut' => StatutInscription::PAYEE->value,
                ]);
                InscriptionPayee::dispatch($inscription);
            } else {
                $paiement->update(['statut' => StatutPaiement::ECHEC->value]);
                $inscription->update(['statut' => StatutInscription::ECHOUEE->value]);
            }
        });
    }
}
