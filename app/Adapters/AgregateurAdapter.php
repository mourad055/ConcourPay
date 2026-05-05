<?php

namespace App\Adapters;

use App\Contracts\AgregateurInterface;
use Illuminate\Support\Facades\Http;
use App\Exceptions\Paiement\AgregateurException;

class AgregateurAdapter implements AgregateurInterface
{
    private string $apiKey;
    private string $apiSecret;
    private string $baseUrl;
    private string $webhookSecret;

    public function __construct()
    {
        $this->apiKey = config('services.agregateur.api_key');
        $this->apiSecret = config('services.agregateur.api_secret');
        $this->baseUrl = config('services.agregateur.base_url');
        $this->webhookSecret = config('services.agregateur.webhook_secret');
    }

    public function initierPaiement(array $data): array
    {
        try {
            $response = Http::withHeaders([
                'Authorization' => 'Bearer ' . $this->apiKey,
                'Content-Type' => 'application/json',
            ])->post($this->baseUrl . '/payment/initiate', [
                'amount' => $data['montant'],
                'phone_number' => $data['telephone'],
                'channel' => $data['canal'],
                'transaction_id' => $data['reference_interne'],
                'currency' => 'XAF',
            ]);

            if ($response->successful()) {
                return [
                    'success' => true,
                    'transaction_id' => $response->json('data.transaction_id'),
                    'reference_externe' => $response->json('data.payment_token'),
                    'message' => $response->json('message'),
                ];
            }

            throw AgregateurException::make();

        } catch (\Exception $e) {
            throw AgregateurException::make();
        }
    }

    public function verifierPaiement(string $referenceExterne): array
    {
        try {
            $response = Http::withHeaders([
                'Authorization' => 'Bearer ' . $this->apiKey,
            ])->get($this->baseUrl . '/payment/status/' . $referenceExterne);

            return [
                'success' => $response->successful(),
                'statut' => $response->json('data.status'),
                'message' => $response->json('message'),
            ];
        } catch (\Exception $e) {
            throw AgregateurException::make();
        }
    }

    public function verifierSignatureWebhook(string $payload, string $signature): bool
    {
        $expectedSignature = hash_hmac('sha256', $payload, $this->webhookSecret);
        return hash_equals($expectedSignature, $signature);
    }
}
