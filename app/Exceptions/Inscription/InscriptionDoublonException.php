<?php

namespace App\Exceptions\Inscription;

use RuntimeException;
use Illuminate\Http\JsonResponse;

class InscriptionDoublonException extends RuntimeException
{
    public function __construct(string $message = "Vous êtes déjà inscrit à ce concours.")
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
            'error_code' => 'INSCRIPTION_DOUBLON'
        ], 409);
    }
}
