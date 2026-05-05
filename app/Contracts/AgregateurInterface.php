<?php

namespace App\Contracts;

interface AgregateurInterface
{
    public function initierPaiement(array $data): array;

    public function verifierPaiement(string $referenceExterne): array;

    public function verifierSignatureWebhook(string $payload, string $signature): bool;
}
