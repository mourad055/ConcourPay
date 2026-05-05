<?php

namespace App\Exceptions\Paiement;

use RuntimeException;
use Illuminate\Http\JsonResponse;

class WebhookSignatureException extends RuntimeException
{
    public function __construct(string $message = "Signature du webhook invalide.")
    {
        parent::__construct($message);
    }

    public static function make(): static
    {
        return new static();
    }

    public function render(): JsonResponse
    {
        return response()->json([
            'success' => false,
            'message' => $this->getMessage(),
            'error_code' => 'WEBHOOK_SIGNATURE_INVALIDE'
        ], 401);
    }
}
