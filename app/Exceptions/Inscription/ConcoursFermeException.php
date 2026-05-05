<?php

namespace App\Exceptions\Inscription;

use RuntimeException;
use Illuminate\Http\JsonResponse;

class ConcoursFermeException extends RuntimeException
{
    public function __construct(string $message = "Ce concours n'accepte plus d'inscriptions.")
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
            'error_code' => 'CONCOURS_FERME'
        ], 422);
    }
}
