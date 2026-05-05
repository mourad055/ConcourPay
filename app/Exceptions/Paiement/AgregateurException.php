<?php

namespace App\Exceptions\Paiement;

use RuntimeException;
use Illuminate\Http\JsonResponse;

class AgregateurException extends RuntimeException
{
    public function __construct(string $message = "Erreur de communication avec le service de paiement.")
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
            'error_code' => 'AGREGATEUR_ERROR'
        ], 502);
    }
}
