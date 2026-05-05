<?php

namespace App\Contracts;

interface PDFInterface
{
    public function generer(string $vue, array $donnees): string;
}
