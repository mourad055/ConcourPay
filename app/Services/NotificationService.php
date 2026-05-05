<?php

namespace App\Services;

use App\Models\Inscription;
use App\Models\Notification;
use App\Contracts\SMSInterface;
use App\Enums\CanalNotification;
use App\Enums\TypeNotification;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\Log;

class NotificationService
{
    public function __construct(private SMSInterface $sms) {}

    public function envoyerConfirmation(Inscription $inscription): void
    {
        $this->envoyerSMS($inscription);
        $this->envoyerEmail($inscription);
    }

    private function envoyerSMS(Inscription $inscription): void
    {
        $message = "ConcoursPay : Votre inscription au concours "
            . $inscription->concours->titre
            . " est confirmée. N° : "
            . $inscription->numero_inscription
            . ". Bonne chance !";

        $envoye = $this->sms->envoyer($inscription->candidat->telephone, $message);

        Notification::create([
            'paiement_id' => $inscription->paiement->id,
            'type' => TypeNotification::CONFIRMATION->value,
            'canal' => CanalNotification::SMS->value,
            'destinataire' => $inscription->candidat->telephone,
            'message' => $message,
            'statut' => $envoye ? 'ENVOYEE' : 'ECHEC',
            'tentatives' => 1,
            'date_envoi' => $envoye ? now() : null,
        ]);
    }

    private function envoyerEmail(Inscription $inscription): void
    {
        try {
            Log::info('Email confirmation inscription', [
                'email' => $inscription->candidat->email,
                'numero' => $inscription->numero_inscription,
            ]);

            Notification::create([
                'paiement_id' => $inscription->paiement->id,
                'type' => TypeNotification::CONFIRMATION->value,
                'canal' => CanalNotification::EMAIL->value,
                'destinataire' => $inscription->candidat->email,
                'message' => 'Email de confirmation envoyé pour ' . $inscription->numero_inscription,
                'statut' => 'ENVOYEE',
                'tentatives' => 1,
                'date_envoi' => now(),
            ]);
        } catch (\Exception $e) {
            Log::error('Email confirmation failed', [
                'error' => $e->getMessage(),
                'inscription' => $inscription->id,
            ]);

            Notification::create([
                'paiement_id' => $inscription->paiement->id,
                'type' => TypeNotification::CONFIRMATION->value,
                'canal' => CanalNotification::EMAIL->value,
                'destinataire' => $inscription->candidat->email,
                'message' => 'Echec envoi email confirmation',
                'statut' => 'ECHEC',
                'tentatives' => 1,
            ]);
        }
    }
}

