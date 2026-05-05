<?php

use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\ConcoursController;
use App\Http\Controllers\Api\V1\InscriptionController;
use App\Http\Controllers\Api\V1\PaiementController;
use App\Http\Controllers\Api\V1\RecuController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {

    Route::prefix('auth')->group(function () {
        Route::post('register', [AuthController::class, 'register']);
        Route::post('login', [AuthController::class, 'login']);
        Route::post('logout', [AuthController::class, 'logout'])
            ->middleware('auth:sanctum');
    });

    Route::get('concours', [ConcoursController::class, 'index']);
    Route::get('concours/{concours}', [ConcoursController::class, 'show']);
    Route::get('paiements/moyens', [PaiementController::class, 'moyens']);
    Route::post('paiements/webhook', [PaiementController::class, 'webhook']);

    Route::middleware('auth:sanctum')->group(function () {
        Route::post('inscriptions', [InscriptionController::class, 'store']);
        Route::get('inscriptions/{inscription}', [InscriptionController::class, 'show']);
        Route::get('inscriptions/{inscription}/statut', [InscriptionController::class, 'statut']);
        Route::post('paiements/initier', [PaiementController::class, 'initier']);
        Route::get('paiements/{paiement}/statut', [PaiementController::class, 'statut']);
        Route::get('recus/{inscription}', [RecuController::class, 'show']);
    });
});
