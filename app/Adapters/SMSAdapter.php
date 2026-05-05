<?php

namespace App\Adapters;

use App\Contracts\SMSInterface;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class SMSAdapter implements SMSInterface
{
    public function envoyer(string $telephone, string $message): bool
    {
        try {
            $response = Http::post('https://api.vonage.com/v1/sms', [
                'api_key' => config('services.sms.key'),
                'api_secret' => config('services.sms.secret'),
                'from' => config('services.sms.from'),
                'to' => $telephone,
                'text' => $message,
            ]);

            return $response->successful();
        } catch (\Exception $e) {
            Log::error('SMS send failed', [
                'telephone' => $telephone,
                'error' => $e->getMessage()
            ]);
            return false;
        }
    }
}
