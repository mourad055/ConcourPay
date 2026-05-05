<?php

namespace App\Services;

use App\Models\Notification;
use App\Models\Paiement;
use App\Models\Candidat;
use App\Enums\CanalNotification;
use App\Enums\TypeNotification;
use App\Contracts\SMSInterface;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;

class NotificationService
{
    public function __construct(
        private SMSInterface $sms
    ) {}

    public function notifierInitiationPaiement(Paiement $paiement): void
    {
        $candidat = $paiement->inscription->candidat;

        $this->creerNotification(
            $candidat,
            TypeNotification::PAIEMENT,
            CanalNotification::SMS,
            "Veuillez confirmer votre paiement de {$paiement->montant_total} XAF pour l'inscription au concours."
        );

        $this->creerNotification(
            $candidat,
            TypeNotification::PAIEMENT,
            CanalNotification::EMAIL,
            "Confirmation de paiement demandée"
        );
    }

    public function notifierConfirmationPaiement(Paiement $paiement): void
    {
        $candidat = $paiement->inscription->candidat;
        $montant = $paiement->montant_total;

        $this->creerNotification(
            $candidat,
            TypeNotification::PAIEMENT,
            CanalNotification::SMS,
            "Paiement de {$montant} XAF confirmé. Votre inscription est validée."
        );

        $this->creerNotification(
            $candidat,
            TypeNotification::PAIEMENT,
            CanalNotification::EMAIL,
            "Paiement confirmé - Inscription validée"
        );

        $this->creerNotification(
            $candidat,
            TypeNotification::RECU,
            CanalNotification::PDF,
            "Votre récépissé de paiement est prêt"
        );
    }

    public function envoyer(Notification $notification): bool
    {
        if ($notification->canal === CanalNotification::SMS) {
            return $this->envoyerSMS($notification);
        }

        if ($notification->canal === CanalNotification::EMAIL) {
            return $this->envoyerEmail($notification);
        }

        if ($notification->canal === CanalNotification::PDF) {
            return $this->envoyerPDF($notification);
        }

        return false;
    }

    private function creerNotification(
        Candidat $candidat,
        TypeNotification $type,
        CanalNotification $canal,
        string $contenu
    ): Notification {
        return Notification::create([
            'candidat_id' => $candidat->id,
            'type' => $type,
            'canal' => $canal,
            'contenu' => $contenu,
            'statut' => 'EN_ATTENTE',
            'tentatives' => 0,
            'date_envoi' => null,
        ]);
    }

    private function envoyerSMS(Notification $notification): bool
    {
        try {
            $candidat = $notification->candidat;
            $succes = $this->sms->envoyer($candidat->telephone, $notification->contenu);

            if ($succes) {
                $notification->update([
                    'statut' => 'ENVOYEE',
                    'date_envoi' => now(),
                    'tentatives' => $notification->tentatives + 1,
                ]);

                Log::info('SMS envoyé', ['notification_id' => $notification->id]);
            } else {
                $notification->increment('tentatives');

                if ($notification->tentatives >= 5) {
                    $notification->update(['statut' => 'ECHOUEE']);
                    Log::error('SMS échoué après 5 tentatives', ['notification_id' => $notification->id]);
                }
            }

            return $succes;
        } catch (\Exception $e) {
            $notification->increment('tentatives');
            Log::error('Erreur envoi SMS', [
                'notification_id' => $notification->id,
                'error' => $e->getMessage()
            ]);
            return false;
        }
    }

    private function envoyerEmail(Notification $notification): bool
    {
        try {
            $candidat = $notification->candidat;

            Mail::send('emails.notification', [
                'candidat' => $candidat,
                'message' => $notification->contenu,
            ], function ($mail) use ($candidat, $notification) {
                $mail->to($candidat->email)
                    ->subject($notification->contenu);
            });

            $notification->update([
                'statut' => 'ENVOYEE',
                'date_envoi' => now(),
                'tentatives' => $notification->tentatives + 1,
            ]);

            Log::info('Email envoyé', ['notification_id' => $notification->id]);
            return true;
        } catch (\Exception $e) {
            $notification->increment('tentatives');
            Log::error('Erreur envoi Email', [
                'notification_id' => $notification->id,
                'error' => $e->getMessage()
            ]);
            return false;
        }
    }

    private function envoyerPDF(Notification $notification): bool
    {
        Log::info('Notification PDF en attente de génération', ['notification_id' => $notification->id]);
        return true;
    }
}
