<?php

namespace App\Adapters;

use App\Contracts\PDFInterface;
use Barryvdh\DomPDF\Facade\Pdf;
use Illuminate\Support\Facades\Storage;

class PDFAdapter implements PDFInterface
{
    public function generer(string $vue, array $donnees): string
    {
        $pdf = Pdf::loadView($vue, $donnees);

        $filename = 'recu_' . time() . '_' . uniqid() . '.pdf';
        $path = 'recus/' . $filename;

        Storage::put($path, $pdf->output());

        return Storage::path($path);
    }
}
