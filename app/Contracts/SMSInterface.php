<?php

namespace App\Contracts;

interface SMSInterface
{
    public function envoyer(string $telephone, string $message): bool;
}
