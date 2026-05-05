<?php

namespace App\Exceptions\Paiement;

use RuntimeException;
use Illuminate\Http\JsonResponse;

class PaiementImpossibleException extends RuntimeException
{
    public function __construct(string $message = "Le paiement ne peut pas être initié pour cette inscription.")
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
            'error_code' => 'PAIEMENT_IMPOSSIBLE'
        ], 422);
    }
}
