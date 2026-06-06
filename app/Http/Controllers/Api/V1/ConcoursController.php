<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\Concours;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;

class ConcoursController extends Controller
{
    public function index(): JsonResponse
    {
        $concours = Concours::all();
        return response()->json([
            'data' => $concours,
            'message' => 'Liste des concours récupérée avec succès'
        ]);
    }

    public function show(Concours $concours): JsonResponse
    {
        return response()->json([
            'data' => $concours,
            'message' => 'Détails du concours récupérés avec succès'
        ]);
    }
}
